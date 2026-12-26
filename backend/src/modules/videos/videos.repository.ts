import type { Pool } from 'pg';
import type { Video } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import { newId } from '../../lib/ids';

type Row = Omit<Video, 'createdAt' | 'finishedAt' | 'signedUrl'> & {
  userId: string;
  attempts: number;
  availableAt: Date;
  createdAt: Date;
  finishedAt: Date | null;
  storageKey: string | null;
};

const columns = `id, user_id as "userId", script_id as "scriptId", status, progress,
  attempts, available_at as "availableAt", storage_key as "storageKey",
  error_message as "errorMessage", created_at as "createdAt", finished_at as "finishedAt"`;

const toVideo = (row: Row): Video => ({
  id: row.id,
  scriptId: row.scriptId,
  status: row.status,
  progress: row.progress,
  signedUrl: null,
  errorMessage: row.errorMessage,
  createdAt: row.createdAt.toISOString(),
  finishedAt: row.finishedAt?.toISOString() ?? null,
});

export type VideoRow = Row;

export class VideoRepository {
  constructor(private readonly pool: Pool) {}

  async findByIdempotencyKey(userId: string, key: string): Promise<VideoRow | null> {
    const { rows } = await this.pool.query<Row>(
      `select ${columns} from videos where user_id = $1 and idempotency_key = $2`,
      [userId, key],
    );
    return rows[0] ?? null;
  }

  async create(userId: string, scriptId: string, idempotencyKey?: string): Promise<VideoRow> {
    const id = newId('vid');
    const { rows } = await this.pool.query<Row>(
      `insert into videos (id, user_id, script_id, status, idempotency_key)
       values ($1, $2, $3, 'queued', $4) returning ${columns}`,
      [id, userId, scriptId, idempotencyKey ?? null],
    );
    return rows[0]!;
  }

  async claimNext(): Promise<VideoRow | null> {
    const { rows } = await this.pool.query<Row>(
      `with next as (
         select id from videos
         where status = 'queued' and available_at <= now()
         order by created_at
         for update skip locked limit 1
       )
       update videos set status = 'running', locked_at = now(), attempts = attempts + 1
       where id = (select id from next)
       returning ${columns}`,
    );
    return rows[0] ?? null;
  }

  async get(userId: string, id: string): Promise<VideoRow> {
    const { rows } = await this.pool.query<Row>(
      `select ${columns} from videos where id = $1 and user_id = $2`,
      [id, userId],
    );
    if (!rows[0]) throw new AppError('NOT_FOUND', 'Render video tidak ditemukan.');
    return rows[0];
  }

  async update(id: string, values: {
    status: Video['status'];
    progress: number;
    storageKey?: string | null;
    errorMessage?: string | null;
    finished?: boolean;
  }): Promise<VideoRow> {
    const { rows } = await this.pool.query<Row>(
      `update videos set status = $2, progress = $3,
         storage_key = coalesce($4, storage_key), error_message = $5,
         finished_at = case when $6 then now() else finished_at end
       where id = $1 and (status <> 'cancelled' or $2 = 'cancelled') returning ${columns}`,
      [
        id,
        values.status,
        values.progress,
        values.storageKey ?? null,
        values.errorMessage ?? null,
        values.finished ?? false,
      ],
    );
    if (rows[0]) return rows[0];
    const current = await this.pool.query<Row>(`select ${columns} from videos where id = $1`, [id]);
    if (current.rows[0]) return current.rows[0];
    throw new AppError('NOT_FOUND', 'Render video tidak ditemukan.');
  }

  async isCancelled(id: string): Promise<boolean> {
    const { rows } = await this.pool.query<{ status: Video['status'] }>(
      `select status from videos where id = $1`,
      [id],
    );
    return rows[0]?.status === 'cancelled';
  }

  async retry(id: string, message: string): Promise<void> {
    await this.pool.query(
      `update videos set status = 'queued', error_message = $2,
         available_at = now() + interval '30 seconds', locked_at = null
       where id = $1 and status = 'running' and attempts < 3`,
      [id, message],
    );
  }

  async cancel(userId: string, id: string): Promise<VideoRow> {
    const current = await this.get(userId, id);
    if (current.status === 'succeeded' || current.status === 'failed') {
      throw new AppError('CONFLICT', 'Render video sudah selesai.');
    }
    return this.update(id, { status: 'cancelled', progress: current.progress, finished: true });
  }
}

export const video = (row: VideoRow): Video => toVideo(row);
