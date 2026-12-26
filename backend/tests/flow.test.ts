import { randomUUID } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import type { Pool } from 'pg';
import request from 'supertest';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import type { Approval, Commission, Program, Proposal, Run, Script } from '../src/contract/schemas';
import { endpoints } from '../src/contract/endpoints';
import { migrate } from '../src/db/migrate';
import { createPool } from '../src/db/pool';
import type { Ai } from '../src/lib/ai';
import { hashPassword } from '../src/lib/password';
import { rulesFor } from '../src/modules/agent/claimRules';
import { samplePrograms } from '../src/modules/programs/programs.sample';
import { RunRepository } from '../src/modules/runs/runs.repository';
import { contractCall, createTestApp, scriptedAi, testEnv, testPersona, type ContractCall } from './helpers';

const url = process.env.TEST_DATABASE_URL;
const programId = 'contoh-dapur-nusa';
const sampleProgram = samplePrograms.find(({ id }) => id === programId)!;
const noFindings: [string, object] = [
  'report_findings',
  { review: rulesFor(sampleProgram).map(({ id }) => ({ ruleId: id, violated: false })), findings: [] },
];
const body = 'Halo tim Dapur Nusa, saya ingin mengajukan kerja sama konten dapur kecil. '.repeat(4);

// Dijalankan di CI, atau lokal kalau TEST_DATABASE_URL diisi.
describe.skipIf(!url)('alur asli dengan database', () => {
  const users = [`usr_${randomUUID()}`, `usr_${randomUUID()}`] as const;
  const seen = new Set<string>();
  let current: Ai;
  let pool: Pool;
  let app: ReturnType<typeof createTestApp>;
  let tokens: string[];
  const call: ContractCall = (method, path, params) =>
    contractCall(app, seen, tokens[0]!, method, path, params);

  beforeAll(async () => {
    pool = createPool(url!);
    await migrate(pool, fileURLToPath(new URL('../db/migrations', import.meta.url)));
    const hash = await hashPassword('sandi-uji');
    for (const id of users) {
      await pool.query(
        'insert into users (id, email, name, password_hash) values ($1, $2, $3, $4)',
        [id, `${id}@example.com`, 'Uji', hash],
      );
    }
    const ai: Ai = { chat: (req) => current.chat(req) };
    app = createTestApp(testEnv(), { pool, agent: { ai, persona: testPersona } });
    tokens = await Promise.all(
      users.map(async (id) => {
        const res = await request(app)
          .post('/api/v1/auth/login')
          .send({ email: `${id}@example.com`, password: 'sandi-uji' });
        return res.body.data.token as string;
      }),
    );
  }, 60_000);

  afterAll(async () => {
    await pool.query('delete from users where id = any($1)', [[...users]]);
    await pool.end();
  });

  async function runTask(ai: Ai, task: object): Promise<Run> {
    current = ai;
    const started: Run = await call('post', '/runs', { body: task });
    for (let i = 0; i < 100; i++) {
      const run: Run = await call('get', '/runs/{id}', { id: started.id });
      if (run.status !== 'running') return run;
      await new Promise((resolve) => setTimeout(resolve, 100));
    }
    throw new Error('Tugas tidak selesai.');
  }

  async function newProposal(): Promise<Proposal> {
    const run = await runTask(scriptedAi([['save_proposal', { subject: 'Tawaran kerja sama', body }]]), {
      kind: 'draft_proposal',
      programId,
      creatorProfile: 'Kreator dapur kecil',
    });
    if (run.result?.kind !== 'draft_proposal') throw new Error(JSON.stringify(run));
    return call('get', '/proposals/{id}', { id: run.result.proposalId });
  }
  const setRecipient = (proposal: Proposal): Promise<Proposal> =>
    call('patch', '/proposals/{id}', {
      id: proposal.id,
      body: { version: proposal.version, recipientEmail: 'brand@example.com' },
    });
  const decide = (approval: Approval, token = tokens[0]!, decision = 'approve') =>
    request(app)
      .post(`/api/v1/approvals/${approval.id}/decision`)
      .set('Authorization', `Bearer ${token}`)
      .send({ decision, contentHash: approval.contentHash });

  it('dari mencari program sampai naskah diperiksa', async () => {
    const found = await runTask(
      scriptedAi(
        [['search_programs', { query: 'dapur' }]],
        [['get_program', { id: programId }]],
        [['submit_recommendations', { recommendations: [{ programId, reason: 'Cocok untuk dapur kecil.' }] }]],
      ),
      { kind: 'find_programs', niche: 'dapur' },
    );
    expect(found.steps.map(({ tool, status }) => [tool, status])).toEqual([
      ['search_programs', 'succeeded'],
      ['get_program', 'succeeded'],
      [null, 'succeeded'],
    ]);

    const proposal = await setRecipient(await newProposal());
    const approval: Approval = await call('post', '/proposals/{id}/submit', { id: proposal.id });
    await call('get', '/approvals', { query: { status: 'pending' } });
    await call('get', '/approvals/{id}', { id: approval.id });
    const decided: Approval = await call('post', '/approvals/{id}/decision', {
      id: approval.id,
      body: { decision: 'approve', contentHash: approval.contentHash },
    });
    expect(decided.execution).toMatchObject({ mode: 'demo', status: 'succeeded' });
    const sent: Proposal = await call('get', '/proposals/{id}', { id: proposal.id });
    expect(sent.status).toBe('sent');

    const scenes = ['hook', 'reveal', 'cta'].map((role) => ({
      role,
      visual: 'Dapur kecil',
      narration: 'Dijamin rapi',
    }));
    const drafted = await runTask(
      scriptedAi([['save_script', { scenes }]], [noFindings]),
      { kind: 'draft_script', programId, durationSeconds: 30 },
    );
    if (drafted.result?.kind !== 'draft_script') throw new Error(JSON.stringify(drafted));
    const id = drafted.result.scriptId;
    const script: Script = await call('get', '/scripts/{id}', { id });
    expect(script.findings).toHaveLength(3);
    const edited: Script = await call('patch', '/scripts/{id}', {
      id,
      body: { version: 1, scenes: script.scenes.map((scene) => ({ ...scene, narration: 'Dapur rapi' })) },
    });
    expect(edited).toMatchObject({ checkedAt: null, findings: [], version: 2 });
    current = scriptedAi([noFindings]);
    const checked: Script = await call('post', '/scripts/{id}/check', { id });
    expect(checked.checkedAt).not.toBeNull();

    current = scriptedAi(
      [['save_caption', { text: 'Dapur kecil jadi enak dipakai.', hashtags: ['#dapur', '#kos', '#rapi'] }]],
      [noFindings],
    );
    const captioned: Script = await call('post', '/scripts/{id}/caption', { id });
    expect(captioned).toMatchObject({ version: 2, caption: { hashtags: ['#dapur', '#kos', '#rapi'], findings: [] } });
    const publishAt = '2027-01-02T12:00:00.000Z';
    const planned: Script = await call('patch', '/scripts/{id}/schedule', { id, body: { publishAt } });
    expect(planned).toMatchObject({ publishAt, publishedAt: null });
    const aired: Script = await call('patch', '/scripts/{id}/schedule', { id, body: { publishAt, published: true } });
    expect(aired.publishedAt).not.toBeNull();
    // Caption lama tidak cocok lagi setelah naskah diubah, tetapi jadwalnya tetap.
    const rewritten: Script = await call('patch', '/scripts/{id}', { id, body: { version: 2, scenes: script.scenes } });
    expect(rewritten).toMatchObject({ caption: null, publishAt });

    const product: Program = await call('post', '/my-programs', {
      body: { name: 'Sepatu etalaseku', category: 'Olahraga', commissionPercent: 7.5, restrictions: ['Dilarang pamer hasil'] },
    });
    await call('patch', '/my-programs/{id}', {
      id: product.id,
      body: { name: 'Sepatu lari', category: 'Olahraga', commissionPercent: null, restrictions: ['Dilarang pamer hasil'] },
    });
    const renamed: Program = await call('get', '/my-programs/{id}', { id: product.id });
    expect(renamed).toMatchObject({ name: 'Sepatu lari', source: 'own', commission: { percent: null } });
    // Aturan yang ditulis sendiri ikut dinilai, dan teks bebas tidak disimpan.
    current = scriptedAi([
      [
        'report_findings',
        {
          review: rulesFor(renamed).map(({ id: ruleId }) => ({ ruleId, violated: false })),
          findings: [],
        },
      ],
    ]);
    const caption: { findings: object[] } = await call('post', '/claims/check', {
      body: { text: 'Dijamin turun 5 kilo', programId: product.id },
    });
    expect(caption.findings).toHaveLength(1);
    await call('delete', '/my-programs/{id}', { id: product.id });
    expect((await call('get', '/my-programs') as { items: object[] }).items).toEqual([]);

    const entry = { programName: 'Dapur Nusa', amount: 120_000, status: 'waiting', earnedOn: '2026-12-31' };
    const commission: Commission = await call('post', '/commissions', { body: entry });
    expect(commission).toMatchObject({ ...entry, deducted: 0, note: '' });
    await call('patch', '/commissions/{id}', { id: commission.id, body: { ...entry, deducted: 600 } });
    await call('patch', '/commissions/{id}', { id: commission.id, body: { ...entry, status: 'held' } });
    const letter = 'Saya meminta komisi Rp120.000 ini ditinjau ulang karena videonya saya rekam sendiri. '.repeat(3);
    current = scriptedAi([['save_appeal', { body: letter, evidence: ['Berkas video mentah'], weakness: null }]]);
    const appealed: Commission = await call('post', '/commissions/{id}/appeal', {
      id: commission.id,
      body: { notice: 'Konten dianggap tidak asli.', explanation: 'Videonya kurekam sendiri.', scriptId: id },
    });
    expect(appealed.appeal).toMatchObject({ body: letter.trim(), evidence: ['Berkas video mentah'] });
    await call('delete', '/commissions/{id}', { id: commission.id });

    for (const path of ['/runs', '/proposals', '/scripts', '/commissions', '/connections']) await call('get', path);
    await call('delete', '/connections/email');
    const untested = endpoints
      .filter((e) => e.auth)
      .map((e) => `${e.method} ${e.path}`)
      .filter((name) => !seen.has(name));
    expect(untested).toEqual(['post /auth/logout', 'get /me', 'delete /me', 'post /connections/email/authorize']);
  }, 60_000);

  it('dua ketukan bersamaan hanya mengirim sekali', async () => {
    const proposal = await setRecipient(await newProposal());
    const approval: Approval = await call('post', '/proposals/{id}/submit', { id: proposal.id });
    const statuses = (await Promise.all([decide(approval), decide(approval), decide(approval)])).map(
      (res) => res.status,
    );
    expect(statuses.sort()).toEqual([200, 409, 409]);
    const { rows } = await pool.query('select id from deliveries where approval_id = $1', [approval.id]);
    expect(rows).toHaveLength(1);
  }, 30_000);

  it('perubahan isi membatalkan persetujuan lama', async () => {
    const proposal = await setRecipient(await newProposal());
    const old: Approval = await call('post', '/proposals/{id}/submit', { id: proposal.id });
    await call('patch', '/proposals/{id}', { id: proposal.id, body: { version: 2, subject: 'Judul baru' } });
    expect((await decide(old)).status).toBe(409);
    const fresh: Approval = await call('post', '/proposals/{id}/submit', { id: proposal.id });
    expect((await decide({ ...fresh, contentHash: old.contentHash })).status).toBe(409);
    expect((await decide(fresh, tokens[0], 'reject')).body.data.execution.status).toBe('not_started');
  }, 30_000);

  it('data pengguna lain tidak bisa dibuka atau disetujui', async () => {
    const proposal = await setRecipient(await newProposal());
    const approval: Approval = await call('post', '/proposals/{id}/submit', { id: proposal.id });
    const other = (path: string) =>
      request(app).get(`/api/v1${path}`).set('Authorization', `Bearer ${tokens[1]}`);
    expect((await other(`/proposals/${proposal.id}`)).status).toBe(404);
    expect((await other(`/approvals/${approval.id}`)).status).toBe(404);
    expect((await decide(approval, tokens[1])).status).toBe(404);
    expect((await other('/runs')).body.data.items).toEqual([]);

    const product: Program = await call('post', '/my-programs', {
      body: { name: 'Rahasia', category: 'Buku', commissionPercent: 5 },
    });
    const commission: Commission = await call('post', '/commissions', {
      body: { programName: 'Rahasia', amount: 1000, status: 'paid', earnedOn: '2026-12-01' },
    });
    expect((await other(`/my-programs/${product.id}`)).status).toBe(404);
    const steal = await request(app)
      .post('/api/v1/runs')
      .set('Authorization', `Bearer ${tokens[1]}`)
      .send({ kind: 'draft_script', programId: product.id, durationSeconds: 30 });
    expect(steal.status).toBe(404);
    const remove = await request(app)
      .delete(`/api/v1/commissions/${commission.id}`)
      .set('Authorization', `Bearer ${tokens[1]}`);
    expect(remove.status).toBe(404);
    const appeal = await request(app)
      .post(`/api/v1/commissions/${commission.id}/appeal`)
      .set('Authorization', `Bearer ${tokens[1]}`)
      .send({ notice: 'Konten dianggap tidak asli.', explanation: 'Videonya kurekam sendiri.' });
    expect(appeal.status).toBe(404);
    expect((await other('/commissions')).body.data.items).toEqual([]);
  }, 30_000);

  it('mencatat tugas yang gagal dan membatasi tugas', async () => {
    const failed = await runTask(scriptedAi(), { kind: 'find_programs', niche: 'dapur' });
    expect(failed).toMatchObject({ status: 'failed', result: null });
    expect(failed.errorMessage).toContain('Coba ulangi');

    const runs = new RunRepository(pool, testEnv({ RUNS_PER_DAY: '2' }));
    const attempts = await Promise.allSettled(
      [1, 2, 3].map(() => runs.create(users[1], 'Uji', { kind: 'find_programs', niche: 'dapur' })),
    );
    expect(attempts.filter(({ status }) => status === 'fulfilled')).toHaveLength(2);
  }, 30_000);
});
