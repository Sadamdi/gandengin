import type { Pool } from 'pg';
import type { Logger } from 'pino';
import { z } from 'zod';

const EVERY_MS = 20_000;
const statusSchema = z.object({ hostname: z.string().regex(/^[a-z0-9.-]+$/) });

/**
 * Alamat terowongan berubah tiap dinyalakan ulang. Server membaca alamat terbaru dari
 * terowongan di mesin yang sama, lalu menyimpannya supaya gerbang publik bisa menemukannya.
 */
export function publishAddress(statusUrl: string, pool: Pool, logger: Logger): () => void {
  let published = '';
  let busy = false;

  async function sync() {
    if (busy) return;
    busy = true;
    try {
      const res = await fetch(statusUrl, { signal: AbortSignal.timeout(5000) });
      const url = `https://${statusSchema.parse(await res.json()).hostname}`;
      if (url === published) return;
      await pool.query(
        `insert into service_addresses (name, url) values ('api', $1)
         on conflict (name) do update set url = excluded.url, updated_at = now()`,
        [url],
      );
      published = url;
      logger.info('Alamat publik diperbarui');
    } catch {
      logger.warn('Alamat publik belum bisa diperbarui');
    } finally {
      busy = false;
    }
  }

  void sync();
  const timer = setInterval(() => void sync(), EVERY_MS);
  return () => clearInterval(timer);
}
