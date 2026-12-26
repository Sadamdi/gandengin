import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import type { Express } from 'express';
import request from 'supertest';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { loadEnv } from '../src/config/env';
import { endpoints } from '../src/contract/endpoints';
import { buildOpenApi } from '../src/contract/openapi';
import { contractCall, createTestApp, testEnv, type ContractCall } from './helpers';

const seen = new Set<string>();
let app: Express;

beforeEach(() => {
  vi.useFakeTimers({ toFake: ['Date'] });
  app = createTestApp(testEnv({ MOCK_API: 'true' }));
  return () => vi.useRealTimers();
});

const call: ContractCall = (method, path, params) => contractCall(app, seen, 'token-tiruan', method, path, params);

function fails(method: 'get' | 'post' | 'patch', url: string, body?: object) {
  const req = request(app)[method](`/api/v1${url}`).set('Authorization', 'Bearer token-tiruan');
  return body ? req.send(body) : req;
}

async function finishRun(body: object): Promise<{ status: string; result: Record<string, string> }> {
  const run: { id: string; status: string } = await call('post', '/runs', { body });
  expect(run.status).toBe('running');
  vi.advanceTimersByTime(10_000);
  return call('get', '/runs/{id}', { id: run.id });
}

async function newProposal(): Promise<{ id: string; version: number }> {
  const { result } = await finishRun({
    kind: 'draft_proposal',
    programId: 'contoh-dapur-nusa',
    creatorProfile: 'Kreator dapur fiktif',
  });
  return call('get', '/proposals/{id}', { id: result.proposalId });
}

describe('kontrak API', () => {
  it('docs/openapi.json sama dengan kontrak (jalankan pnpm contract)', () => {
    const file = readFileSync(new URL('../../docs/openapi.json', import.meta.url), 'utf8');
    expect(JSON.parse(file)).toEqual(JSON.parse(JSON.stringify(buildOpenApi())));
  });

  it('alur utama dan semua endpoint menjawab sesuai kontrak', async () => {
    await call('get', '/health');
    await call('post', '/auth/login', { body: { email: 'demo@example.com', password: 'demo' } });
    await call('get', '/me');
    const password = randomUUID();
    const account = { name: 'Rani', email: 'Rani@example.com', password };
    await call('post', '/auth/register', { body: account });
    expect((await fails('post', '/auth/register', account)).status).toBe(409);
    const guest: { token: string } = await call('post', '/auth/guest', { body: {} });
    await contractCall(app, seen, guest.token, 'delete', '/me');

    const found: { items: { id: string }[] } = await call('get', '/programs', { query: { q: 'dapur kecil' } });
    expect(found.items.map((program) => program.id)).toEqual(['contoh-dapur-nusa']);
    // Kalimat bebas tetap menemukan yang paling dekat, dan kata sambung tidak dihitung.
    const loose: typeof found = await call('get', '/programs', { query: { q: 'alat masak untuk kos' } });
    expect(loose.items.map((program) => program.id)).toEqual(['contoh-dapur-nusa', 'contoh-saji-cepat']);
    const none: typeof found = await call('get', '/programs', { query: { q: 'untuk drone' } });
    expect(none.items).toEqual([]);
    await call('get', '/programs/{id}', { id: 'contoh-dapur-nusa' });

    const search = await finishRun({ kind: 'find_programs', niche: 'peralatan dapur' });
    expect(search.status).toBe('succeeded');
    await call('get', '/runs');

    const draft = await newProposal();
    await call('get', '/proposals');
    await call('patch', '/proposals/{id}', {
      id: draft.id,
      body: { version: 1, recipientEmail: 'brand@example.com' },
    });
    const approval: { id: string; contentHash: string } = await call('post', '/proposals/{id}/submit', { id: draft.id });
    await call('get', '/approvals', { query: { status: 'pending' } });
    await call('get', '/approvals/{id}', { id: approval.id });
    const decided: { execution: { mode: string; status: string } } = await call('post', '/approvals/{id}/decision', {
      id: approval.id,
      body: { decision: 'approve', contentHash: approval.contentHash },
    });
    expect(decided.execution).toMatchObject({ mode: 'demo', status: 'succeeded' });

    const { result } = await finishRun({
      kind: 'draft_script',
      programId: 'contoh-dapur-nusa',
      durationSeconds: 30,
    });
    const script: { scenes: object[]; findings: object[] } = await call('get', '/scripts/{id}', { id: result.scriptId });
    expect(script.findings).toHaveLength(1);
    await call('get', '/scripts');
    const edited: { checkedAt: string | null } = await call('patch', '/scripts/{id}', {
      id: result.scriptId,
      body: { version: 1, scenes: script.scenes.slice(0, 3) },
    });
    expect(edited.checkedAt).toBeNull();
    const checked: { findings: object[] } = await call('post', '/scripts/{id}/check', { id: result.scriptId });
    expect(checked.findings).toHaveLength(0);
    const captioned: { caption: object | null } = await call('post', '/scripts/{id}/caption', { id: result.scriptId });
    expect(captioned.caption).not.toBeNull();
    const publishAt = '2027-01-02T12:00:00.000Z';
    const planned: { publishAt: string; publishedAt: null } = await call('patch', '/scripts/{id}/schedule', {
      id: result.scriptId,
      body: { publishAt },
    });
    expect(planned).toMatchObject({ publishAt, publishedAt: null });
    expect((await fails('patch', `/scripts/${result.scriptId}/schedule`, { publishAt: 'besok' })).status).toBe(400);

    const product: { id: string; commission: { label: string } } = await call('post', '/my-programs', {
      body: { name: 'Sepatu etalaseku', category: 'Olahraga', commissionPercent: 7.5 },
    });
    expect(product.commission.label).toBe('7,5%');
    await call('get', '/my-programs');
    await call('get', '/my-programs/{id}', { id: product.id });
    await call('patch', '/my-programs/{id}', {
      id: product.id,
      body: { name: 'Sepatu lari', category: 'Olahraga', commissionPercent: null },
    });
    await finishRun({ kind: 'draft_script', programId: product.id, durationSeconds: 30 });
    await call('delete', '/my-programs/{id}', { id: product.id });
    expect((await fails('get', `/my-programs/${product.id}`)).status).toBe(404);

    const caption: { findings: object[] } = await call('post', '/claims/check', {
      body: { text: 'Beli sekarang, gratis ongkir!' },
    });
    expect(caption.findings).toHaveLength(1);

    const entry = { programName: 'Dapur Nusa', amount: 120_000, status: 'waiting', earnedOn: '2026-12-20' };
    const commission: { id: string } = await call('post', '/commissions', { body: entry });
    await call('patch', '/commissions/{id}', {
      id: commission.id,
      body: { ...entry, status: 'paid', deducted: 600 },
    });
    const ledger: { items: object[] } = await call('get', '/commissions');
    expect(ledger.items).toMatchObject([{ deducted: 600, status: 'paid' }]);
    expect((await fails('post', '/commissions', { ...entry, deducted: 120_001 })).status).toBe(400);
    const appeal = { notice: 'Konten dianggap tidak asli.', explanation: 'Videonya kurekam sendiri.' };
    expect((await fails('post', `/commissions/${commission.id}/appeal`, appeal)).status).toBe(409);
    await call('patch', '/commissions/{id}', { id: commission.id, body: { ...entry, status: 'held' } });
    await call('post', '/commissions/{id}/appeal', { id: commission.id, body: appeal });
    expect((await fails('post', `/commissions/${commission.id}/appeal`, { notice: 'x' })).status).toBe(400);
    await call('delete', '/commissions/{id}', { id: commission.id });

    await call('get', '/connections');
    await call('post', '/connections/email/authorize');
    await call('delete', '/connections/email');

    await call('post', '/auth/logout');
    expect((await fails('get', '/me')).status).toBe(401);
    expect([...seen].sort()).toEqual(endpoints.map((e) => `${e.method} ${e.path}`).sort());
  });

  it('persetujuan lama batal saat proposal diubah', async () => {
    const draft = await newProposal();
    await call('patch', '/proposals/{id}', { id: draft.id, body: { version: 1, recipientEmail: 'brand@example.com' } });
    const old: { id: string; contentHash: string } = await call('post', '/proposals/{id}/submit', { id: draft.id });
    await call('patch', '/proposals/{id}', { id: draft.id, body: { version: 2, subject: 'Judul baru' } });

    const res = await fails('post', `/approvals/${old.id}/decision`, { decision: 'approve', contentHash: old.contentHash });
    expect(res.status).toBe(409);
    const proposal: { status: string } = await call('get', '/proposals/{id}', { id: draft.id });
    expect(proposal.status).toBe('draft');
  });

  it('menolak sidik jari salah, keputusan ganda, dan versi basi', async () => {
    const draft = await newProposal();
    await call('patch', '/proposals/{id}', { id: draft.id, body: { version: 1, recipientEmail: 'brand@example.com' } });
    expect((await fails('patch', `/proposals/${draft.id}`, { version: 1, subject: 'Basi' })).status).toBe(409);

    const { id, contentHash }: { id: string; contentHash: string } = await call('post', '/proposals/{id}/submit', { id: draft.id });
    const wrong = await fails('post', `/approvals/${id}/decision`, { decision: 'approve', contentHash: '0'.repeat(64) });
    expect(wrong.status).toBe(409);
    await call('post', '/approvals/{id}/decision', { id, body: { decision: 'reject', contentHash } });
    expect((await fails('post', `/approvals/${id}/decision`, { decision: 'approve', contentHash })).status).toBe(409);
  });

  it('memberi galat yang benar untuk data yang salah', async () => {
    const draft = await newProposal();
    expect((await fails('post', `/proposals/${draft.id}/submit`)).status).toBe(400);
    expect((await fails('post', '/runs', { kind: 'lain' })).status).toBe(400);
    expect((await fails('get', '/approvals?status=lain')).status).toBe(400);
    expect((await fails('get', '/programs/tidak-ada')).status).toBe(404);
    expect((await request(app).get('/api/v1/me')).status).toBe(401);
  });

  it('server tiruan mati secara bawaan dan ditolak di production', async () => {
    const plain = createTestApp(testEnv());
    expect((await request(plain).get('/api/v1/me')).status).toBe(404);
    expect(() => loadEnv({ NODE_ENV: 'production', MOCK_API: 'true' })).toThrow('MOCK_API');
  });
});
