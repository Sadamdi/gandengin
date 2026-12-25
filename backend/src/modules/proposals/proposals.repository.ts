import type { Pool, PoolClient } from 'pg';
import type { Proposal, ProposalUpdate } from '../../contract/schemas';
import { transaction } from '../../db/transaction';
import { AppError } from '../../lib/errors';
import { newId } from '../../lib/ids';

export const proposalColumns = `id, program_id as "programId", program_name as "programName",
  recipient_email as "recipientEmail", subject, body, status, version, updated_at as "updatedAt"`;

type Row = Omit<Proposal, 'updatedAt'> & { updatedAt: Date };
export const toProposal = (row: Row): Proposal => ({ ...row, updatedAt: row.updatedAt.toISOString() });

/** Mengunci proposal milik pengguna sampai transaksi selesai. */
export async function lockProposal(client: PoolClient, userId: string, id: string) {
  const { rows } = await client.query<Row>(
    `select ${proposalColumns} from proposals where id = $1 and user_id = $2 for update`,
    [id, userId],
  );
  if (!rows[0]) throw new AppError('NOT_FOUND', 'Proposal tidak ditemukan.');
  return toProposal(rows[0]);
}

export class ProposalRepository {
  constructor(private readonly pool: Pool) {}

  async create(
    userId: string,
    draft: Pick<Proposal, 'programId' | 'programName' | 'subject' | 'body'>,
  ): Promise<string> {
    const id = newId('prp');
    await this.pool.query(
      `insert into proposals (id, user_id, program_id, program_name, subject, body)
       values ($1, $2, $3, $4, $5, $6)`,
      [id, userId, draft.programId, draft.programName, draft.subject, draft.body],
    );
    return id;
  }

  async list(userId: string): Promise<Proposal[]> {
    const { rows } = await this.pool.query<Row>(
      `select ${proposalColumns} from proposals where user_id = $1 order by updated_at desc limit 100`,
      [userId],
    );
    return rows.map(toProposal);
  }

  async get(userId: string, id: string): Promise<Proposal> {
    const { rows } = await this.pool.query<Row>(
      `select ${proposalColumns} from proposals where id = $1 and user_id = $2`,
      [id, userId],
    );
    if (!rows[0]) throw new AppError('NOT_FOUND', 'Proposal tidak ditemukan.');
    return toProposal(rows[0]);
  }

  /** Persetujuan yang menunggu ikut dibatalkan, karena isinya sudah bukan yang terbaru. */
  update(userId: string, id: string, { version, ...changes }: ProposalUpdate): Promise<Proposal> {
    return transaction(this.pool, async (client) => {
      const current = await lockProposal(client, userId, id);
      if (current.status === 'sent') throw new AppError('CONFLICT', 'Proposal sudah terkirim.');
      if (current.version !== version) {
        throw new AppError('CONFLICT', 'Data sudah berubah. Muat ulang lalu coba lagi.');
      }
      await client.query(
        `update approvals set status = 'superseded', decided_at = now()
         where proposal_id = $1 and status = 'pending'`,
        [id],
      );
      const next = { ...current, ...changes };
      const { rows } = await client.query<Row>(
        `update proposals set recipient_email = $2, subject = $3, body = $4, status = 'draft',
           version = version + 1, updated_at = now()
         where id = $1 returning ${proposalColumns}`,
        [id, next.recipientEmail, next.subject, next.body],
      );
      return toProposal(rows[0]!);
    });
  }
}
