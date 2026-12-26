import type { ClaimCheckRequest, Script } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { RateLimit } from '../../lib/rateLimit';
import { checkClaims } from '../agent/checkClaims';
import type { ProgramService } from '../programs/programs.service';
import type { ScriptRepository } from './scripts.repository';

const CHECK_TIMEOUT_MS = 60_000;

export class ScriptService {
  private readonly checks = new RateLimit(40, 60 * 60 * 1000, 'Terlalu sering memeriksa. Coba lagi nanti.');

  constructor(
    private readonly scripts: ScriptRepository,
    private readonly programs: ProgramService,
    private readonly ai: Ai,
    private readonly persona: string,
  ) {}

  async check(userId: string, id: string, signal?: AbortSignal): Promise<Script> {
    this.countCheck(userId);
    const script = await this.scripts.get(userId, id);
    const program = await this.programs.getFor(userId, script.programId);
    const findings = await checkClaims(
      { ai: this.ai, persona: this.persona },
      { scenes: script.scenes, program },
      signal ?? AbortSignal.timeout(CHECK_TIMEOUT_MS),
    );
    return this.scripts.saveFindings(script, findings);
  }

  /** Caption bebas dibaca seperti satu adegan. Teks dan hasilnya tidak disimpan. */
  async checkText(userId: string, { text, programId }: ClaimCheckRequest): Promise<Script['findings']> {
    this.countCheck(userId);
    const program = programId ? await this.programs.getFor(userId, programId) : null;
    return checkClaims(
      { ai: this.ai, persona: this.persona },
      { scenes: [{ id: 'teks', role: 'hook', visual: '', narration: text }], program },
      AbortSignal.timeout(CHECK_TIMEOUT_MS),
    );
  }

  private countCheck(userId: string) {
    this.checks.check(userId);
    this.checks.count(userId);
  }
}
