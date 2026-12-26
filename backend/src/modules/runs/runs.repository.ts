import type { Pool } from 'pg';
import type { Run, RunRequest, RunResult, User } from '../../contract/schemas';
import type { Env } from '../../config/env';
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

const select = `select id, title, kind, status, result, error_message as "errorMessage",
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
    private readonly limits: Pick<
      Env,
      'RUNS_PER_DAY' | 'GUEST_RUNS_PER_DAY' | 'TOTAL_RUNS_PER_DAY'
    >,
  ) {}

  /** Batas dihitung sambil mengunci pengguna, supaya permintaan bersamaan tidak lolos. */
  async create(userId: string, title: string, input: RunRequest): Promise<string> {
    const id = newId('run');
    await transaction(this.pool, async (client) => {
      const owner = await client.query<{ guest: boolean }>(
        'select expires_at is not null as guest from users where id = $1 for update',
        [userId],
      );
      const { GUEST_RUNS_PER_DAY, RUNS_PER_DAY, TOTAL_RUNS_PER_DAY } = this.limits;
      const perDay = owner.rows[0]?.guest ? GUEST_RUNS_PER_DAY : RUNS_PER_DAY;
      const { rows } = await client.query<{ running: number; today: number; total: number }>(
        `select count(*) filter (where user_id = $1 and status = 'running')::int as running,
           count(*) filter (where user_id = $1)::int as today, count(*)::int as total
         from runs where created_at > now() - interval '1 day'`,
        [userId],
      );
      if (rows[0]!.running >= MAX_RUNNING) {
        throw new AppError('RATE_LIMITED', 'Masih ada tugas yang berjalan. Tunggu sampai selesai.');
      }
      if (rows[0]!.total >= TOTAL_RUNS_PER_DAY) {
        throw new AppError('RATE_LIMITED', 'Agent sedang sangat ramai hari ini. Coba lagi besok.');
      }
      if (rows[0]!.today >= perDay) {
        throw new AppError('RATE_LIMITED', 'Batas tugas hari ini sudah habis. Coba lagi besok.');
      }
      await client.query(
        `insert into runs (id, user_id, kind, title, status, input)
         values ($1, $2, $3, $4, 'running', $5)`,
        [id, userId, input.kind, title, input],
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

  async claimNext(): Promise<{ id: string; userId: string; input: RunRequest } | null> {
    const { rows } = await this.pool.query<{ id: string; userId: string; input: RunRequest }>(
      `with next as (
         select id from runs
         where status = 'running' and attempts < 3
           and (locked_at is null or locked_at < now() - interval '10 minutes')
         order by created_at
         for update skip locked limit 1
       )
       update runs set locked_at = now(), attempts = attempts + 1
       where id = (select id from next)
       returning id, user_id as "userId", input`,
    );
    if (!rows[0]) return null;
    await this.pool.query('delete from run_steps where run_id = $1', [rows[0].id]);
    return rows[0];
  }

  async owner(userId: string): Promise<User | null> {
    const { rows } = await this.pool.query<User>(
      `select id, name, email, expires_at as "expiresAt" from users where id = $1`,
      [userId],
    );
    return rows[0] ?? null;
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
      `update runs set status = 'succeeded', result = $2, locked_at = null, finished_at = now()
       where id = $1 and status = 'running'`,
      [runId, result],
    );
  }

  async fail(runId: string, message: string) {
    await this.pool.query(
      `update runs set status = 'failed', error_message = $2, locked_at = null, finished_at = now()
       where id = $1 and status = 'running'`,
      [runId, message],
    );
  }

}
