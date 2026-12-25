import { z } from 'zod';
import { loadEnv } from '../src/config/env';
import { createPool } from '../src/db/pool';
import { hashPassword } from '../src/lib/password';

const { DATABASE_URL } = loadEnv();
if (!DATABASE_URL) throw new Error('Isi DATABASE_URL dulu.');

const demo = z
  .object({ DEMO_EMAIL: z.email().toLowerCase(), DEMO_PASSWORD: z.string().min(8) })
  .safeParse(process.env);
if (!demo.success) throw new Error('Isi DEMO_EMAIL dan DEMO_PASSWORD (minimal 8 karakter) dulu.');

const pool = createPool(DATABASE_URL);
await pool.query(
  `insert into users (id, email, name, password_hash) values ('usr_demo', $1, 'Pengguna Demo', $2)
   on conflict (id) do update set email = excluded.email, password_hash = excluded.password_hash`,
  [demo.data.DEMO_EMAIL, await hashPassword(demo.data.DEMO_PASSWORD)],
);
await pool.end();
console.info('Akun demo siap.');
