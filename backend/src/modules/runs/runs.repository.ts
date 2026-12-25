import type { Pool } from 'pg';
import type { Run, RunRequest, RunResult } from '../../contract/schemas';
import { transaction } from '../../db/transaction';
import { AppError } from '../../lib/errors';
import { newId } from '../../lib/ids';

const MAX_RUNNING = 2;

type Row = Omit<Run, 'createdAt' | 'finishedAt'> & { createdAt: Date; finishedAt: Date | null };
const toRun = (row: Row): Run => ({
  ...row,
  createdAt: row.createdAt.toISOString(),
  finishedAt: row.finishedAt?.toISOString() ?? null,
});

const select = `select id, kind, status, result, error_message as "errorMessage",
    created_at as "createdAt", finished_at as "finishedAt",
    coalesce((
      select json_agg(json_build_object('id', step.id, 'title', step.title, 'tool', step.tool,
        'status', step.status, 'summary', step.summary) order by step.position)
      from run_steps step where step.run_id = runs.id
    ), '[]') as steps
  from runs`;

export class RunRepository {
  constructor(
    private readonly pool: Pool,
    private readonly perDay: number,
  ) {}

  /** Batas dihitung sambil mengunci pengguna, supaya permintaan bersamaan tidak lolos. */
  async create(userId: string, input: RunRequest): Promise<string> {
    const id = newId('run');
    await transaction(this.pool, async (client) => {
      await client.query('select id from users where id = $1 for update', [userId]);
      const { rows } = await client.query<{ running: number; today: number }>(
        `select count(*) filter (where status = 'running')::int as running, count(*)::int as today
         from runs where user_id = $1 and created_at > now() - interval '1 day'`,
        [userId],
      );
      if (rows[0]!.running >= MAX_RUNNING) {
        throw new AppError('RATE_LIMITED', 'Masih ada tugas yang berjalan. Tunggu sampai selesai.');
      }
      if (rows[0]!.today >= this.perDay) {
        throw new AppError('RATE_LIMITED', 'Batas tugas hari ini sudah habis. Coba lagi besok.');
      }
      await client.query(
        `insert into runs (id, user_id, kind, status, input) values ($1, $2, $3, 'running', $4)`,
        [id, userId, input.kind, input],
      );
    });
    return id;
  }

  async list(userId: string): Promise<Run[]> {
    const { rows } = await this.pool.query<Row>(
      `${select} where user_id = $1 order by created_at desc limit 50`,
      [userId],
    );
    return rows.map(toRun);
  }

  async get(userId: string, id: string): Promise<Run> {
    const { rows } = await this.pool.query<Row>(`${select} where id = $1 and user_id = $2`, [
      id,
      userId,
    ]);
    if (!rows[0]) throw new AppError('NOT_FOUND', 'Tugas agent tidak ditemukan.');
    return toRun(rows[0]);
  }

  async startStep(runId: string, position: number, title: string, tool: string | null) {
    await this.pool.query(
      `insert into run_steps (run_id, position, id, title, tool, status)
       values ($1, $2, $3, $4, $5, 'running')`,
      [runId, position, `step_${position}`, title, tool],
    );
  }

  async endStep(
    runId: string,
    position: number,
    status: 'succeeded' | 'failed',
    summary: string | null,
  ) {
    await this.pool.query(
      'update run_steps set status = $3, summary = $4 where run_id = $1 and position = $2',
      [runId, position, status, summary],
    );
  }

  async succeed(runId: string, result: RunResult) {
    await this.pool.query(
      `update runs set status = 'succeeded', result = $2, finished_at = now()
       where id = $1 and status = 'running'`,
      [runId, result],
    );
  }

  async fail(runId: string, message: string) {
    await this.pool.query(
      `update runs set status = 'failed', error_message = $2, finished_at = now()
       where id = $1 and status = 'running'`,
      [runId, message],
    );
  }

  /** Tugas berjalan di memori server, jadi yang tertinggal saat server mati tidak akan selesai. */
  async failInterrupted() {
    await this.pool.query(
      `update run_steps set status = 'failed' where status = 'running'
         and run_id in (select id from runs where status = 'running')`,
    );
    await this.pool.query(
      `update runs set status = 'failed', finished_at = now(),
         error_message = 'Server dinyalakan ulang saat tugas berjalan. Silakan ulangi.'
       where status = 'running'`,
    );
  }
}
