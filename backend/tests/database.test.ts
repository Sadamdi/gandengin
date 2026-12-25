import { randomUUID } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import type { Pool } from 'pg';
import request from 'supertest';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { createApp } from '../src/app';
import { loadEnv } from '../src/config/env';
import { migrate } from '../src/db/migrate';
import { createPool } from '../src/db/pool';
import { hashPassword } from '../src/lib/password';

const url = process.env.TEST_DATABASE_URL;

// Dijalankan di CI, atau lokal kalau TEST_DATABASE_URL diisi.
describe.skipIf(!url)('database', () => {
  const id = `usr_${randomUUID()}`;
  const email = `${id}@example.com`;
  const folder = fileURLToPath(new URL('../db/migrations', import.meta.url));
  let pool: Pool;
  let app: ReturnType<typeof createApp>;

  beforeAll(async () => {
    pool = createPool(url!);
    await migrate(pool, folder);
    await pool.query('insert into users (id, email, name, password_hash) values ($1, $2, $3, $4)', [
      id,
      email,
      'Uji',
      await hashPassword('sandi-uji'),
    ]);
    app = createApp(loadEnv({ NODE_ENV: 'test', LOG_LEVEL: 'silent' }), pool);
  }, 60_000);

  afterAll(async () => {
    await pool.query('delete from users where id = $1', [id]);
    await pool.end();
  });

  const login = (password: string) =>
    request(app).post('/api/v1/auth/login').send({ email: email.toUpperCase(), password });

  it('migrasi aman diulang', async () => {
    expect(await migrate(pool, folder)).toEqual([]);
  });

  it('masuk, memakai sesi, dan menolak sesi kedaluwarsa', async () => {
    expect((await login('salah')).status).toBe(401);
    const { body } = await login('sandi-uji');
    const me = () =>
      request(app).get('/api/v1/me').set('Authorization', `Bearer ${body.data.token}`);
    expect((await me()).body.data).toEqual({ id, email, name: 'Uji' });

    const stored = await pool.query('select token_hash from sessions where user_id = $1', [id]);
    expect(stored.rows[0].token_hash).not.toBe(body.data.token);

    await pool.query('update sessions set expires_at = now() where user_id = $1', [id]);
    expect((await me()).status).toBe(401);
  });

  it('membatasi percobaan masuk yang salah', async () => {
    for (let i = 0; i < 10; i++) await login('salah');
    expect((await login('sandi-uji')).status).toBe(429);
  });

  it('menolak dua persetujuan menunggu dan dua pengiriman', async () => {
    const proposal = `prp_${id}`;
    await pool.query(
      `insert into proposals (id, user_id, program_id, program_name, subject, body)
       values ($1, $2, 'p', 'P', 's', 'b')`,
      [proposal, id],
    );
    const approve = (key: string) =>
      pool.query(
        `insert into approvals (id, proposal_id, content_hash, preview, impact)
         values ($1, $2, 'h', '{}', 'i')`,
        [key, proposal],
      );
    await approve(`${id}_a`);
    await expect(approve(`${id}_b`)).rejects.toThrow('approvals_one_pending');

    const deliver = (key: string) =>
      pool.query(
        `insert into deliveries (id, approval_id, mode, status) values ($1, $2, 'demo', 'succeeded')`,
        [key, `${id}_a`],
      );
    await deliver(`${id}_1`);
    await expect(deliver(`${id}_2`)).rejects.toThrow('deliveries_approval_id_key');
  });
});
