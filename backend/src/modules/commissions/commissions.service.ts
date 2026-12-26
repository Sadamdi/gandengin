import type { AppealRequest, Commission, User } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { AppError } from '../../lib/errors';
import { RateLimit } from '../../lib/rateLimit';
import { draftAppeal } from '../agent/draftAppeal';
import type { ScriptRepository } from '../scripts/scripts.repository';
import type { CommissionRepository } from './commissions.repository';

const TIMEOUT_MS = 60_000;

export class CommissionService {
  private readonly appeals = new RateLimit(15, 60 * 60 * 1000, 'Terlalu sering membuat surat. Coba lagi nanti.');

  constructor(
    private readonly commissions: CommissionRepository,
    private readonly scripts: Pick<ScriptRepository, 'get'>,
    private readonly ai: Ai,
    private readonly persona: string,
  ) {}

  /** Surat hanya disimpan untuk disalin pengguna. Server tidak mengirimnya ke mana pun. */
  async appeal(user: User, id: string, { scriptId, ...input }: AppealRequest): Promise<Commission> {
    const commission = await this.commissions.get(user.id, id);
    if (commission.status !== 'held') {
      throw new AppError('CONFLICT', 'Surat banding hanya untuk komisi yang ditahan.');
    }
    const script = scriptId ? await this.scripts.get(user.id, scriptId) : null;
    this.appeals.check(user.id);
    this.appeals.count(user.id);
    const { programName, amount, earnedOn, note } = commission;
    const draft = await draftAppeal(
      { ai: this.ai, persona: this.persona },
      { creatorName: user.name, commission: { programName, amount, earnedOn, note }, ...input, script },
      AbortSignal.timeout(TIMEOUT_MS),
    );
    return this.commissions.saveAppeal(user.id, id, { ...draft, createdAt: new Date().toISOString() });
  }
}
