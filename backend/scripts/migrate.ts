import { fileURLToPath } from 'node:url';
import { loadEnv } from '../src/config/env';
import { migrate } from '../src/db/migrate';
import { createPool } from '../src/db/pool';

const { DATABASE_URL } = loadEnv();
if (!DATABASE_URL) throw new Error('Isi DATABASE_URL dulu.');

const pool = createPool(DATABASE_URL);
const ran = await migrate(pool, fileURLToPath(new URL('../db/migrations', import.meta.url)));
await pool.end();
console.info(ran.length ? `Dijalankan: ${ran.join(', ')}` : 'Database sudah terbaru.');
