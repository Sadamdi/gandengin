import { createHash } from 'node:crypto';
import type { Pool } from 'pg';
import type { Approval, DecisionRequest } from '../../contract/schemas';
import { transaction } from '../../db/transaction';
import { AppError } from '../../lib/errors';
import { newId } from '../../lib/ids';
import { lockProposal } from '../proposals/proposals.repository';
import type { ConnectionRepository } from '../connections/connections.repository';

type Preview = Approval['preview'];
interface Row {
  id: string;
  proposalId: string;
  status: Approval['status'];
  contentHash: string;
  preview: Preview;
  impact: string;
  createdAt: Date;
  decidedAt: Date | null;
  deliveryStatus: Approval['execution']['status'] | null;
  deliveryMode: Approval['execution']['mode'] | null;
  deliveryMessage: string | null;
}

const select = `select approvals.id, approvals.proposal_id as "proposalId", approvals.status,
    approvals.content_hash as "contentHash", approvals.preview, approvals.impact,
    approvals.created_at as "createdAt", approvals.decided_at as "decidedAt",
    deliveries.status as "deliveryStatus", deliveries.mode as "deliveryMode",
    deliveries.message as "deliveryMessage"
  from approvals
  join proposals on proposals.id = approvals.proposal_id
  left join deliveries on deliveries.approval_id = approvals.id`;

const toApproval = (row: Row): Approval => ({
  id: row.id,
  action: 'send_email',
  proposalId: row.proposalId,
  status: row.status,
  contentHash: row.contentHash,
  preview: row.preview,
  impact: row.impact,
  execution: {
    status: row.deliveryStatus ?? 'not_started',
    mode: row.deliveryMode ?? 'demo',
    message: row.deliveryMessage,
  },
  createdAt: row.createdAt.toISOString(),
  decidedAt: row.decidedAt?.toISOString() ?? null,
});

const hashPreview = ({ from, to, subject, body }: Preview) =>
  createHash('sha256').update(JSON.stringify([from, to, subject, body])).digest('hex');

export class ApprovalRepository {
  constructor(
    private readonly pool: Pool,
    private readonly emailFrom: string,
    private readonly connections?: ConnectionRepository,
  ) {}

  async list(userId: string, status?: Approval['status']): Promise<Approval[]> {
    const { rows } = await this.pool.query<Row>(
      `${select} where proposals.user_id = $1 and ($2::text is null or approvals.status = $2)
       order by approvals.created_at desc limit 100`,
      [userId, status ?? null],
    );
    return rows.map(toApproval);
  }

  async get(userId: string, id: string): Promise<Approval> {
    const { rows } = await this.pool.query<Row>(
      `${select} where approvals.id = $1 and proposals.user_id = $2`,
      [id, userId],
    );
    if (!rows[0]) throw new AppError('NOT_FOUND', 'Persetujuan tidak ditemukan.');
    return toApproval(rows[0]);
  }

  async submit(userId: string, proposalId: string): Promise<Approval> {
    const id = newId('apv');
    const connection = this.connections ? await this.connections.get(userId) : null;
    await transaction(this.pool, async (client) => {
      const proposal = await lockProposal(client, userId, proposalId);
      if (proposal.status === 'sent') throw new AppError('CONFLICT', 'Proposal sudah terkirim.');
      if (proposal.status === 'awaiting_approval') {
        throw new AppError('CONFLICT', 'Proposal masih menunggu persetujuan.');
      }
      if (!proposal.recipientEmail) {
        throw new AppError('VALIDATION', 'Isi email penerima dulu.', [
          { path: 'recipientEmail', message: 'Wajib diisi' },
        ]);
      }
      const preview: Preview = {
        from: connection?.mode === 'live' && connection.accountEmail
          ? connection.accountEmail
          : this.emailFrom,
        to: proposal.recipientEmail,
        subject: proposal.subject,
        body: proposal.body,
      };
      if ([preview.from, preview.to, preview.subject].some((value) => /[\r\n]/.test(value))) {
        throw new AppError('VALIDATION', 'Header email tidak boleh berisi baris baru.');
      }
      await client.query(
        `insert into approvals (id, proposal_id, content_hash, preview, impact)
         values ($1, $2, $3, $4, $5)`,
        [
          id,
          proposalId,
          hashPreview(preview),
          preview,
          `Mode demo: pengiriman ke ${preview.to} hanya disimulasikan, tidak ada email yang keluar.`,
        ],
      );
      await client.query(`update proposals set status = 'awaiting_approval' where id = $1`, [
        proposalId,
      ]);
    });
    return this.get(userId, id);
  }

  /** Keputusan dan pengiriman dicatat bersamaan, jadi satu persetujuan tidak bisa mengirim dua kali. */
  async decide(
    userId: string,
    id: string,
    { decision, contentHash, reason }: DecisionRequest,
  ): Promise<Approval> {
    const { proposalId } = await this.get(userId, id);
    await transaction(this.pool, async (client) => {
      // Urutan kunci sama dengan saat proposal diubah, supaya keduanya tidak saling menunggu.
      const proposal = await lockProposal(client, userId, proposalId);
      const { rows } = await client.query<{ status: string; hash: string; preview: Preview }>(
        `select status, content_hash as hash, preview from approvals where id = $1 for update`,
        [id],
      );
      const approval = rows[0]!;
      if (approval.status !== 'pending') {
        throw new AppError('CONFLICT', 'Persetujuan ini sudah tidak berlaku.');
      }
      const same =
        approval.preview.to === proposal.recipientEmail &&
        approval.preview.subject === proposal.subject &&
        approval.preview.body === proposal.body;
      if (approval.hash !== contentHash || hashPreview(approval.preview) !== contentHash || !same) {
        throw new AppError('CONFLICT', 'Isi yang disetujui berbeda dari isi terbaru.');
      }
      const approved = decision === 'approve';
      await client.query(
        `update approvals set status = $2, reason = $3, decided_at = now() where id = $1`,
        [id, approved ? 'approved' : 'rejected', reason ?? null],
      );
      await client.query(`update proposals set status = $2, updated_at = now() where id = $1`, [
        proposalId,
        approved ? 'sent' : 'rejected',
      ]);
    });
    if (decision === 'approve') {
      const preview = (await this.get(userId, id)).preview;
      let delivery: {
        mode: 'demo' | 'live';
        status: 'succeeded' | 'failed';
        message: string;
      } = {
        mode: 'demo',
        status: 'succeeded',
        message: 'Simulasi: tidak ada email yang dikirim.',
      };
      try {
        if (this.connections) delivery = await this.connections.sendEmail(userId, preview);
      } catch (error) {
        delivery = {
          mode: 'live',
          status: 'failed',
          message: error instanceof Error ? error.message : 'Pengiriman Gmail gagal.',
        };
      }
      await this.pool.query(
        `insert into deliveries (id, approval_id, mode, status, message)
         values ($1, $2, $3, $4, $5)`,
        [newId('dlv'), id, delivery.mode, delivery.status, delivery.message],
      );
      if (delivery.status === 'failed') {
        await this.pool.query(`update proposals set status = 'failed', updated_at = now() where id = $1`, [
          proposalId,
        ]);
      }
    }
    return this.get(userId, id);
  }
}
