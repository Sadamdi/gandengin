import type { Pool } from 'pg';
import type { OwnProgramRequest, Program } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import { newId } from '../../lib/ids';

const PREFIX = 'own';
const MAX_PROGRAMS = 100;
const columns = `id, name, category, summary, commission_percent::float8 as "commissionPercent",
  restrictions, product_url as "productUrl"`;

const missing = () => new AppError('NOT_FOUND', 'Produk tidak ditemukan.');
const values = (input: OwnProgramRequest) => [
  input.name,
  input.category,
  input.summary,
  input.commissionPercent,
  JSON.stringify(input.restrictions),
  input.productUrl,
];

export function ownProgram(id: string, input: OwnProgramRequest): Program {
  const { commissionPercent: percent, productUrl, ...rest } = input;
  return {
    ...rest,
    id,
    source: 'own',
    isSample: false,
    commission: {
      type: 'one-time',
      label: percent === null ? 'Tidak dicantumkan' : `${String(percent).replace('.', ',')}%`,
      percent,
    },
    cookieDays: null,
    verified: false,
    signupUrl: productUrl,
  };
}

/** Produk yang ditulis pengguna. Hanya pemiliknya yang bisa melihat. */
export class OwnProgramRepository {
  constructor(private readonly pool: Pool) {}

  owns = (id: string) => id.startsWith(`${PREFIX}_`);

  async list(userId: string): Promise<Program[]> {
    const { rows } = await this.pool.query<OwnProgramRequest & { id: string }>(
      `select ${columns} from own_programs where user_id = $1 and hidden_at is null order by created_at desc`,
      [userId],
    );
    return rows.map(({ id, ...row }) => ownProgram(id, row));
  }

  /** Yang disembunyikan tetap bisa dibaca, karena naskah lamanya masih butuh aturannya. */
  async get(userId: string, id: string): Promise<Program> {
    const { rows } = await this.pool.query<OwnProgramRequest & { id: string }>(
      `select ${columns} from own_programs where id = $1 and user_id = $2`,
      [id, userId],
    );
    if (!rows[0]) throw missing();
    const { id: _, ...row } = rows[0];
    return ownProgram(id, row);
  }

  async create(userId: string, input: OwnProgramRequest): Promise<Program> {
    const id = newId(PREFIX);
    const { rowCount } = await this.pool.query(
      `insert into own_programs
         (id, user_id, name, category, summary, commission_percent, restrictions, product_url)
       select $1, $2, $3, $4, $5, $6, $7, $8
       where (select count(*) from own_programs where user_id = $2 and hidden_at is null) < ${MAX_PROGRAMS}`,
      [id, userId, ...values(input)],
    );
    if (!rowCount) throw new AppError('CONFLICT', 'Produkmu sudah penuh. Hapus yang tidak dipakai dulu.');
    return ownProgram(id, input);
  }

  async update(userId: string, id: string, input: OwnProgramRequest): Promise<Program> {
    const { rowCount } = await this.pool.query(
      `update own_programs set name = $3, category = $4, summary = $5, commission_percent = $6,
         restrictions = $7, product_url = $8
       where id = $1 and user_id = $2 and hidden_at is null`,
      [id, userId, ...values(input)],
    );
    if (!rowCount) throw missing();
    return ownProgram(id, input);
  }

  async hide(userId: string, id: string): Promise<void> {
    const { rowCount } = await this.pool.query(
      'update own_programs set hidden_at = now() where id = $1 and user_id = $2 and hidden_at is null',
      [id, userId],
    );
    if (!rowCount) throw missing();
  }
}
