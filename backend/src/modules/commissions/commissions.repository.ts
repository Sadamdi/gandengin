import type { Pool } from 'pg';
import type { Commission, CommissionRequest } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import { newId } from '../../lib/ids';

const MAX_ENTRIES = 1000;

// Tanggal diambil sebagai teks supaya tidak bergeser karena zona waktu server.
const columns = `id, program_name as "programName", amount::float8 as amount, deducted::float8 as deducted,
  status, to_char(earned_on, 'YYYY-MM-DD') as "earnedOn", note, appeal, updated_at as "updatedAt"`;

type Row = Omit<Commission, 'updatedAt'> & { updatedAt: Date };
const toCommission = (row: Row): Commission => ({ ...row, updatedAt: row.updatedAt.toISOString() });
const missing = () => new AppError('NOT_FOUND', 'Catatan komisi tidak ditemukan.');
const values = (input: CommissionRequest) => [
  input.programName,
  input.amount,
  input.deducted,
  input.status,
  input.earnedOn,
  input.note,
];

export class CommissionRepository {
  constructor(private readonly pool: Pool) {}

  async list(userId: string): Promise<Commission[]> {
    const { rows } = await this.pool.query<Row>(
      `select ${columns} from commissions where user_id = $1 order by earned_on desc, updated_at desc`,
      [userId],
    );
    return rows.map(toCommission);
  }

  async get(userId: string, id: string): Promise<Commission> {
    const { rows } = await this.pool.query<Row>(
      `select ${columns} from commissions where id = $1 and user_id = $2`,
      [id, userId],
    );
    if (!rows[0]) throw missing();
    return toCommission(rows[0]);
  }

  async saveAppeal(userId: string, id: string, appeal: Commission['appeal']): Promise<Commission> {
    const { rows } = await this.pool.query<Row>(
      `update commissions set appeal = $3 where id = $1 and user_id = $2 returning ${columns}`,
      [id, userId, JSON.stringify(appeal)],
    );
    if (!rows[0]) throw missing();
    return toCommission(rows[0]);
  }

  async create(userId: string, input: CommissionRequest): Promise<Commission> {
    const { rows } = await this.pool.query<Row>(
      `insert into commissions (id, user_id, program_name, amount, deducted, status, earned_on, note)
       select $1, $2, $3, $4, $5, $6, $7, $8
       where (select count(*) from commissions where user_id = $2) < ${MAX_ENTRIES}
       returning ${columns}`,
      [newId('kms'), userId, ...values(input)],
    );
    if (!rows[0]) throw new AppError('CONFLICT', 'Catatan komisi sudah penuh. Hapus yang lama dulu.');
    return toCommission(rows[0]);
  }

  async update(userId: string, id: string, input: CommissionRequest): Promise<Commission> {
    const { rows } = await this.pool.query<Row>(
      `update commissions set program_name = $3, amount = $4, deducted = $5, status = $6,
         earned_on = $7, note = $8, updated_at = now()
       where id = $1 and user_id = $2 returning ${columns}`,
      [id, userId, ...values(input)],
    );
    if (!rows[0]) throw missing();
    return toCommission(rows[0]);
  }

  async remove(userId: string, id: string): Promise<void> {
    const { rowCount } = await this.pool.query('delete from commissions where id = $1 and user_id = $2', [
      id,
      userId,
    ]);
    if (!rowCount) throw missing();
  }
}
