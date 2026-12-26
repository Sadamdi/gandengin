import type { ClaimCheckRequest, Program, Script } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { RateLimit } from '../../lib/rateLimit';
import { checkClaims } from '../agent/checkClaims';
import { draftCaption } from '../agent/draftCaption';
import type { Persona } from '../agent/persona';
import type { ProgramService } from '../programs/programs.service';
import type { ScriptRepository } from './scripts.repository';

const CHECK_TIMEOUT_MS = 60_000;

export class ScriptService {
  private readonly checks = new RateLimit(40, 60 * 60 * 1000, 'Terlalu sering memeriksa. Coba lagi nanti.');

  constructor(
    private readonly scripts: ScriptRepository,
    private readonly programs: ProgramService,
    private readonly ai: Ai,
    private readonly persona: Pick<Persona, 'check_claims' | 'draft_caption'>,
  ) {}

  async check(userId: string, id: string, signal?: AbortSignal): Promise<Script> {
    this.countCheck(userId);
    const script = await this.scripts.get(userId, id);
    const program = await this.programs.getFor(userId, script.programId);
    const findings = await checkClaims(
      { ai: this.ai, persona: this.persona.check_claims },
      { scenes: script.scenes, program },
      signal ?? AbortSignal.timeout(CHECK_TIMEOUT_MS),
    );
    return this.scripts.saveFindings(script, findings);
  }

  async caption(userId: string, id: string): Promise<Script> {
    this.countCheck(userId);
    const script = await this.scripts.get(userId, id);
    const program = await this.programs.getFor(userId, script.programId);
    const signal = AbortSignal.timeout(CHECK_TIMEOUT_MS);
    const draft = await draftCaption(
      { ai: this.ai, persona: this.persona.draft_caption },
      { script, program },
      signal,
    );
    const findings = await this.findRisks(`${draft.text} ${draft.hashtags.join(' ')}`, program, signal);
    return this.scripts.saveCaption(script, { ...draft, findings });
  }

  /** Teks dan hasilnya tidak disimpan. */
  async checkText(userId: string, { text, programId }: ClaimCheckRequest): Promise<Script['findings']> {
    this.countCheck(userId);
    const program = programId ? await this.programs.getFor(userId, programId) : null;
    return this.findRisks(text, program, AbortSignal.timeout(CHECK_TIMEOUT_MS));
  }

  /** Teks bebas dibaca seperti satu adegan. */
  private findRisks(text: string, program: Program | null, signal: AbortSignal) {
    return checkClaims(
      { ai: this.ai, persona: this.persona.check_claims },
      { scenes: [{ id: 'teks', role: 'hook', visual: '', narration: text }], program },
      signal,
    );
  }

  private countCheck(userId: string) {
    this.checks.check(userId);
    this.checks.count(userId);
  }
}
