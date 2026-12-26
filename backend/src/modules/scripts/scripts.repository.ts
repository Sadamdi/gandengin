import type { Pool } from 'pg';
import type { ScheduleRequest, Script, ScriptUpdate } from '../../contract/schemas';
import { AppError } from '../../lib/errors';
import { newId } from '../../lib/ids';

const columns = `id, program_id as "programId", program_name as "programName",
  program_category as "programCategory", duration_seconds as "durationSeconds", scenes, findings, checked_at as "checkedAt",
  caption, publish_at as "publishAt", published_at as "publishedAt", version,
  updated_at as "updatedAt"`;

type Times = 'checkedAt' | 'publishAt' | 'publishedAt';
type Row = Omit<Script, Times | 'updatedAt'> & Record<Times, Date | null> & { updatedAt: Date };
const toScript = (row: Row): Script => ({
  ...row,
  checkedAt: row.checkedAt?.toISOString() ?? null,
  publishAt: row.publishAt?.toISOString() ?? null,
  publishedAt: row.publishedAt?.toISOString() ?? null,
  updatedAt: row.updatedAt.toISOString(),
});
const stale = () => new AppError('CONFLICT', 'Data sudah berubah. Muat ulang lalu coba lagi.');

export class ScriptRepository {
  constructor(private readonly pool: Pool) {}

  async create(
    userId: string,
    draft: Pick<Script, 'programId' | 'programName' | 'programCategory' | 'durationSeconds' | 'scenes'>,
  ): Promise<string> {
    const id = newId('scr');
    await this.pool.query(
      `insert into scripts (id, user_id, program_id, program_name, program_category, duration_seconds, scenes)
       values ($1, $2, $3, $4, $5, $6, $7)`,
      [
        id,
        userId,
        draft.programId,
        draft.programName,
        draft.programCategory,
        draft.durationSeconds,
        JSON.stringify(draft.scenes),
      ],
    );
    return id;
  }

  async list(userId: string): Promise<Script[]> {
    const { rows } = await this.pool.query<Row>(
      `select ${columns} from scripts where user_id = $1 order by updated_at desc limit 100`,
      [userId],
    );
    return rows.map(toScript);
  }

  async get(userId: string, id: string): Promise<Script> {
    const { rows } = await this.pool.query<Row>(
      `select ${columns} from scripts where id = $1 and user_id = $2`,
      [id, userId],
    );
    if (!rows[0]) throw new AppError('NOT_FOUND', 'Naskah tidak ditemukan.');
    return toScript(rows[0]);
  }

  /** Hasil pemeriksaan dan caption lama dihapus karena naskahnya sudah berbeda. */
  async update(userId: string, id: string, { version, scenes }: ScriptUpdate): Promise<Script> {
    await this.get(userId, id);
    const { rows } = await this.pool.query<Row>(
      `update scripts set scenes = $4, findings = '[]', checked_at = null, caption = null, version = version + 1,
         updated_at = now()
       where id = $1 and user_id = $2 and version = $3 returning ${columns}`,
      [id, userId, version, JSON.stringify(scenes)],
    );
    if (!rows[0]) throw stale();
    return toScript(rows[0]);
  }

  /** Hanya disimpan kalau naskah belum berubah selama pemeriksaan. */
  async saveFindings(script: Script, findings: Script['findings']): Promise<Script> {
    const { rows } = await this.pool.query<Row>(
      `update scripts set findings = $3, checked_at = now() where id = $1 and version = $2
       returning ${columns}`,
      [script.id, script.version, JSON.stringify(findings)],
    );
    if (!rows[0]) throw stale();
    return toScript(rows[0]);
  }

  /** Hanya disimpan kalau naskah belum berubah selama caption ditulis. */
  async saveCaption(script: Script, caption: NonNullable<Script['caption']>): Promise<Script> {
    const { rows } = await this.pool.query<Row>(
      `update scripts set caption = $3 where id = $1 and version = $2 returning ${columns}`,
      [script.id, script.version, JSON.stringify(caption)],
    );
    if (!rows[0]) throw stale();
    return toScript(rows[0]);
  }

  async schedule(userId: string, id: string, { publishAt, published }: ScheduleRequest): Promise<Script> {
    const { rows } = await this.pool.query<Row>(
      `update scripts set publish_at = $3,
         published_at = case when $4 then coalesce(published_at, now()) end
       where id = $1 and user_id = $2 returning ${columns}`,
      [id, userId, publishAt, published],
    );
    if (!rows[0]) throw new AppError('NOT_FOUND', 'Naskah tidak ditemukan.');
    return toScript(rows[0]);
  }
}
