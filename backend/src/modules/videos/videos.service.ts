import { spawn, type ChildProcess } from 'node:child_process';
import { mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import type { Env } from '../../config/env';
import type { Script } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import { Storage } from '../../lib/storage';
import type { Logger } from 'pino';
import type { ScriptRepository } from '../scripts/scripts.repository';
import { video, type VideoRepository, type VideoRow } from './videos.repository';

const font = process.platform === 'win32' ? 'C\\:/Windows/Fonts/arial.ttf' : '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';

export class VideoService {
  constructor(
    private readonly repository: VideoRepository,
    private readonly scripts: ScriptRepository,
    private readonly env: Env,
    private readonly storage?: Storage,
    private readonly logger?: Logger,
  ) {}

  private readonly active = new Map<string, ChildProcess>();
  private workerTimer?: ReturnType<typeof setInterval>;
  private processing = false;

  startWorker(): void {
    this.ensureWorker();
  }

  async start(userId: string, scriptId: string, idempotencyKey?: string): Promise<ReturnType<typeof video>> {
    if (idempotencyKey) {
      const existing = await this.repository.findByIdempotencyKey(userId, idempotencyKey);
      if (existing) return video(existing);
    }
    const script = await this.scripts.get(userId, scriptId);
    let row: VideoRow;
    try {
      row = await this.repository.create(userId, script.id, idempotencyKey);
    } catch (error) {
      if (idempotencyKey && typeof error === 'object' && error !== null && 'code' in error && error.code === '23505') {
        const existing = await this.repository.findByIdempotencyKey(userId, idempotencyKey);
        if (existing) return video(existing);
      }
      throw error;
    }
    this.ensureWorker();
    return video(row);
  }

  async get(userId: string, id: string) {
    return video(await this.repository.get(userId, id));
  }

  async cancel(userId: string, id: string) {
    const row = await this.repository.cancel(userId, id);
    this.active.get(id)?.kill('SIGTERM');
    return video(row);
  }

  private ensureWorker(): void {
    if (this.workerTimer) return;
    this.workerTimer = setInterval(() => void this.processNext().catch(() => undefined), 1_000);
    void this.processNext().catch(() => undefined);
  }

  private async processNext(): Promise<void> {
    if (this.processing) return;
    this.processing = true;
    let row: VideoRow | null = null;
    try {
      row = await this.repository.claimNext();
      if (!row) return;
      const script = await this.scripts.get(row.userId, row.scriptId);
      await this.render(row, script);
    } catch (error) {
      if (!row) {
        this.logger?.error({ err: error }, 'Video worker gagal mengambil tugas');
        return;
      }
      const message = error instanceof Error ? error.message.slice(0, 500) : 'Render video gagal.';
      if (row.attempts < 3 && !(await this.repository.isCancelled(row.id))) {
        await this.repository.retry(row.id, message).catch(() => undefined);
      } else {
        await this.repository.update(row.id, {
          status: 'failed', progress: 0, errorMessage: message, finished: true,
        }).catch(() => undefined);
      }
      this.logger?.error({ err: error, videoId: row.id, attempt: row.attempts }, 'Video render failed');
    } finally {
      this.processing = false;
    }
  }

  async signedUrl(userId: string, id: string) {
    if (!this.storage) throw new AppError('CONFLICT', 'Penyimpanan video belum dikonfigurasi.');
    const row = await this.repository.get(userId, id);
    if (row.status !== 'succeeded' || !row.storageKey) {
      throw new AppError('CONFLICT', 'Video belum siap diputar.');
    }
    const expiresAt = new Date(Date.now() + this.env.VIDEO_URL_TTL_SECONDS * 1000);
    return { url: await this.storage.signedUrl(row.storageKey, this.env.VIDEO_URL_TTL_SECONDS), expiresAt: expiresAt.toISOString() };
  }

  private async render(row: VideoRow, script: Script) {
    const folder = await mkdtemp(join(tmpdir(), 'gandengin-video-'));
    const textPath = join(folder, 'naskah.txt');
    const outputPath = join(folder, 'hasil.mp4');
    try {
      await this.repository.update(row.id, { status: 'running', progress: 5 });
      await writeFile(textPath, script.scenes.map((scene, index) => `${index + 1}. ${scene.narration}`).join('\n\n'), 'utf8');
      await this.runFfmpeg(row.id, textPath, outputPath, script.durationSeconds, (progress) => {
        void this.repository.update(row.id, { status: 'running', progress }).catch(() => undefined);
      });
      if (await this.repository.isCancelled(row.id)) return;
      if (!this.storage) throw new Error('Storage video belum dikonfigurasi.');
      const key = `videos/${row.id}.mp4`;
      await this.storage.put(key, new Uint8Array(await readFile(outputPath)), 'video/mp4');
      await this.repository.update(row.id, { status: 'succeeded', progress: 100, storageKey: key, finished: true });
    } catch (error) {
      if (await this.repository.isCancelled(row.id)) return;
      throw error;
    } finally {
      await rm(folder, { recursive: true, force: true });
    }
  }

  private runFfmpeg(jobId: string, textPath: string, outputPath: string, duration: number, onProgress: (value: number) => void): Promise<void> {
    return new Promise((resolve, reject) => {
      const process = spawn(this.env.FFMPEG_BIN, [
        '-y', '-f', 'lavfi', '-i', `color=c=0x12372a:s=720x1280:r=30:d=${duration}`,
        '-vf', `drawtext=fontfile=${font}:textfile=${textPath}:fontcolor=white:fontsize=38:line_spacing=12:x=(w-text_w)/2:y=(h-text_h)/2:box=1:boxcolor=black@0.25:boxborderw=24`,
        '-c:v', 'libx264', '-pix_fmt', 'yuv420p', outputPath,
      ]);
      this.active.set(jobId, process);
      process.stderr.on('data', (chunk: Buffer) => {
        const match = /time=(\d+):(\d+):(\d+\.\d+)/.exec(chunk.toString());
        if (match) {
          const elapsed = Number(match[1]) * 3600 + Number(match[2]) * 60 + Number(match[3]);
          onProgress(Math.min(95, Math.max(5, Math.round((elapsed / duration) * 90))));
        }
      });
      process.on('error', reject);
      process.on('close', (code) => {
        this.active.delete(jobId);
        if (code === 0) resolve();
        else reject(new Error(`FFmpeg keluar dengan kode ${code ?? 'tidak diketahui'}.`));
      });
    });
  }
}
