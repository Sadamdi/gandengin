// Alamat publik yang tetap. Meneruskan /api/* ke server, yang alamat aslinya disimpan di database.
import { Pool } from 'pg';

const SKIP = new Set([
  'host', 'connection', 'keep-alive', 'transfer-encoding', 'upgrade', 'te', 'trailer',
  'content-length', 'accept-encoding', 'forwarded', 'x-forwarded-for', 'x-forwarded-host',
  'x-forwarded-proto', 'x-real-ip',
]);
const CACHE_MS = 60_000;

const pool = new Pool({ connectionString: process.env.DATABASE_URL, max: 1, idleTimeoutMillis: 5000 });
pool.on('error', () => undefined);
let cache = { url: '', at: 0 };

async function findServer(fresh) {
  if (!fresh && cache.url && Date.now() - cache.at < CACHE_MS) return cache.url;
  const { rows } = await pool.query("select url from service_addresses where name = 'api'");
  if (!rows[0]?.url.startsWith('https://')) throw new Error('Alamat server belum ada');
  cache = { url: rows[0].url, at: Date.now() };
  return cache.url;
}

export async function handler(request) {
  const url = new URL(request.url);
  const path = (url.searchParams.get('__path') ?? '').replace(/^\/+/, '');
  url.searchParams.delete('__path');
  const target = `/api/${path}${url.searchParams.size ? `?${url.searchParams}` : ''}`;

  const headers = new Headers();
  for (const [name, value] of request.headers) {
    if (!SKIP.has(name)) headers.set(name, value);
  }
  const client = request.headers.get('x-real-ip');
  if (client) headers.set('x-forwarded-for', client);
  const readOnly = ['GET', 'HEAD'].includes(request.method);
  const body = readOnly ? undefined : await request.arrayBuffer();
  let tried = '';

  for (const fresh of [false, true]) {
    try {
      const base = await findServer(fresh);
      // Permintaan tulis tidak dikirim dua kali ke server yang sama, supaya tidak tercatat ganda.
      if (!readOnly && base === tried) break;
      tried = base;
      const res = await fetch(base + target, { method: request.method, headers, body, redirect: 'manual' });
      // 502 dan 530 berarti alamat terowongan sudah lama. Cari alamat baru sekali lagi.
      if ((res.status === 502 || res.status === 530) && !fresh) continue;
      if (res.status === 530) break;
      const out = new Headers(res.headers);
      out.delete('content-encoding');
      out.delete('content-length');
      return new Response(res.body, { status: res.status, headers: out });
    } catch {
      // Dicoba sekali lagi dengan alamat baru.
    }
  }
  const error = { code: 'INTERNAL', message: 'Server sedang tidak bisa dihubungi. Coba lagi sebentar.' };
  return Response.json({ success: false, error }, { status: 502 });
}

export default { fetch: handler };
