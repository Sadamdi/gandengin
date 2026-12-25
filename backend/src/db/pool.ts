import { Pool } from 'pg';

export function createPool(connectionString: string): Pool {
  const pool = new Pool({ connectionString, max: 5, connectionTimeoutMillis: 15_000 });
  // Database yang tertidur menutup koneksi menganggur. Tanpa ini, server ikut berhenti.
  pool.on('error', () => undefined);
  return pool;
}
