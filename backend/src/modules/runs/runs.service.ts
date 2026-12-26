import type { Logger } from 'pino';
import type { Run, RunRequest, RunResult, User } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { AppError } from '../../lib/errors';
import { draftProposal } from '../agent/draftProposal';
import { draftScript } from '../agent/draftScript';
import { findPrograms } from '../agent/findPrograms';
import type { Persona } from '../agent/persona';
import type { StepRunner, TaskContext } from '../agent/task';
import type { ProgramRepository } from '../programs/programs.repository';
import type { ProgramService } from '../programs/programs.service';
import type { ProposalRepository } from '../proposals/proposals.repository';
import type { ScriptRepository } from '../scripts/scripts.repository';
import type { ScriptService } from '../scripts/scripts.service';
import type { RunRepository } from './runs.repository';
import { runTitle } from './runTitle';

const RUN_TIMEOUT_MS = 2 * 60 * 1000;

interface Dependencies {
  runs: RunRepository;
  programSource: ProgramRepository;
  programs: ProgramService;
  proposals: ProposalRepository;
  scripts: ScriptRepository;
  scriptService: ScriptService;
  ai: Ai;
  persona: Persona;
  logger: Logger;
}

export class RunService {
  constructor(private readonly deps: Dependencies) {}

  /** Tugas dikerjakan di belakang. Aplikasi melihat kemajuannya lewat GET /runs/{id}. */
  async start(user: User, input: RunRequest): Promise<Run> {
    const id = await this.deps.runs.create(user.id, await this.describe(user, input), input);
    void this.execute(user, id, input);
    return this.deps.runs.get(user.id, id);
  }

  private async describe(user: User, input: RunRequest): Promise<string> {
    if (input.kind === 'find_programs') return runTitle(input);
    return runTitle(input, (await this.deps.programs.getFor(user.id, input.programId)).name);
  }

  private async execute(user: User, id: string, input: RunRequest): Promise<void> {
    const { runs, logger } = this.deps;
    const signal = AbortSignal.timeout(RUN_TIMEOUT_MS);
    try {
      const result = await this.perform(user, input, { step: this.recorder(id, signal), signal });
      await runs.succeed(id, result);
    } catch (error) {
      const known = error instanceof AppError;
      if (!known) logger.error({ err: error, runId: id }, 'Tugas agent gagal');
      const message = known ? error.message : 'Tugas gagal karena kesalahan server. Coba ulangi.';
      await runs.fail(id, message).catch((err: unknown) => {
        logger.error({ err, runId: id }, 'Status tugas tidak bisa disimpan');
      });
    }
  }

  private recorder(runId: string, signal: AbortSignal): StepRunner {
    let last = 0;
    return async (title, tool, work) => {
      if (signal.aborted) throw new AppError('INTERNAL', 'Tugas melewati batas waktu. Coba ulangi.');
      const position = ++last;
      await this.deps.runs.startStep(runId, position, title, tool);
      try {
        const { value, summary } = await work();
        await this.deps.runs.endStep(runId, position, 'succeeded', summary);
        return value;
      } catch (error) {
        await this.deps.runs.endStep(runId, position, 'failed', null);
        throw error;
      }
    };
  }

  private async perform(user: User, input: RunRequest, context: TaskContext): Promise<RunResult> {
    const { ai, persona, programSource, programs, proposals, scripts, scriptService } = this.deps;
    const { step, signal } = context;
    if (input.kind === 'find_programs') {
      const { niche, notes } = input;
      return findPrograms(
        { ai, programs: programSource, persona: persona.find_programs },
        { niche, ...(notes && { notes }) },
        context,
      );
    }

    const program = await step('Membaca detail program', 'get_program', async () => {
      const value = await programs.getFor(user.id, input.programId);
      return { value, summary: value.name };
    });
    const base = { programId: program.id, programName: program.name };

    if (input.kind === 'draft_proposal') {
      const proposalId = await step('Menyusun proposal', null, async () => {
        const draft = await draftProposal(
          { ai, persona: persona.draft_proposal },
          { program, creatorName: user.name, creatorProfile: input.creatorProfile },
          signal,
        );
        return {
          value: await proposals.create(user.id, { ...base, ...draft }),
          summary: 'Draf tersimpan. Isi email penerima sebelum diajukan',
        };
      });
      return { kind: 'draft_proposal', proposalId };
    }

    const { durationSeconds } = input;
    const scriptId = await step('Menyusun naskah', null, async () => {
      const scenes = await draftScript(
        { ai, persona: persona.draft_script },
        { program, durationSeconds },
        signal,
      );
      return {
        value: await scripts.create(user.id, {
          ...base,
          programCategory: program.category,
          durationSeconds,
          scenes,
        }),
        summary: `${scenes.length} adegan`,
      };
    });
    // Naskah tetap berguna walau pemeriksaan gagal. Statusnya "belum diperiksa" di aplikasi.
    await step('Memeriksa klaim berisiko', 'check_claims', async () => {
      const { findings } = await scriptService.check(user.id, scriptId, signal);
      return {
        value: null,
        summary: findings.length ? `${findings.length} kalimat perlu dilihat` : 'Tidak ada temuan',
      };
    }).catch((error: unknown) => {
      if (!(error instanceof AppError)) throw error;
    });
    return { kind: 'draft_script', scriptId };
  }
}
