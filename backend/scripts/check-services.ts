import { randomUUID } from 'node:crypto';
import { loadEnv } from '../src/config/env';
import { createPool } from '../src/db/pool';
import { AiClient } from '../src/lib/ai';
import { Storage } from '../src/lib/storage';

const env = loadEnv();

const checks = {
  async database() {
    if (!env.DATABASE_URL) throw new Error('DATABASE_URL kosong.');
    const pool = createPool(env.DATABASE_URL);
    try {
      const { rows } = await pool.query('select count(*)::int as total from users');
      return `${rows[0].total} pengguna`;
    } finally {
      await pool.end();
    }
  },
  async penyimpanan() {
    const storage = new Storage(env);
    const key = `cek-${randomUUID()}.txt`;
    await storage.put(key, new TextEncoder().encode(key), 'text/plain');
    try {
      const saved = new TextDecoder().decode(await storage.get(key));
      if (saved !== key) throw new Error('Isi berkas berubah.');
    } finally {
      await storage.delete(key);
    }
    return 'simpan, baca, dan hapus berhasil';
  },
  async ai() {
    const reply = await new AiClient(env).chat({
      messages: [{ role: 'user', content: 'Panggil tool cek dengan nilai "siap".' }],
      tools: [
        {
          type: 'function',
          function: {
            name: 'cek',
            description: 'Mencatat hasil pemeriksaan',
            parameters: { type: 'object', properties: { nilai: { type: 'string' } } },
          },
        },
      ],
    });
    const call = reply.tool_calls?.[0]?.function;
    if (call?.name !== 'cek') throw new Error('Model tidak memanggil tool.');
    return `tool dipanggil dengan ${call.arguments}`;
  },
};

const results = await Promise.all(
  Object.entries(checks).map(async ([name, check]) => {
    try {
      console.info(`OK    ${name}: ${await check()}`);
      return true;
    } catch (error) {
      console.error(`GAGAL ${name}: ${error instanceof Error ? error.message : 'tidak diketahui'}`);
      return false;
    }
  }),
);
if (results.includes(false)) process.exitCode = 1;
