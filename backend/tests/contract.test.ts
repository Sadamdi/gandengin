import { readFileSync } from 'node:fs';
import type { Express } from 'express';
import request from 'supertest';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { createApp } from '../src/app';
import { loadEnv } from '../src/config/env';
import { endpoints } from '../src/contract/endpoints';
import { buildOpenApi } from '../src/contract/openapi';

const seen = new Set<string>();
let app: Express;

beforeEach(() => {
  vi.useFakeTimers({ toFake: ['Date'] });
  app = createApp(loadEnv({ NODE_ENV: 'test', LOG_LEVEL: 'silent', MOCK_API: 'true' }));
  return () => vi.useRealTimers();
});

/** Memanggil endpoint lalu memastikan status dan isi jawabannya sesuai kontrak. */
async function call(method: string, path: string, params: { id?: string; query?: object; body?: object } = {}) {
  const endpoint = endpoints.find((e) => e.method === method && e.path === path);
  if (!endpoint) throw new Error(`${method} ${path} tidak ada di kontrak`);
  const url = `/api/v1${path.replace('{id}', params.id ?? '')}`;
  let req = request(app)[endpoint.method](url).query(params.query ?? {});
  if (endpoint.auth) req = req.set('Authorization', 'Bearer token-tiruan');
  const res = params.body ? await req.send(params.body) : await req;
  expect(res.status, `${method} ${path}: ${res.text}`).toBe(endpoint.status);
  seen.add(`${method} ${path}`);
  return endpoint.data.parse(res.body.data) as never;
}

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

    const found: { items: { id: string }[] } = await call('get', '/programs', { query: { q: 'dapur kecil' } });
    expect(found.items.map((program) => program.id)).toEqual(['contoh-dapur-nusa']);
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

    await call('get', '/connections');
    await call('post', '/connections/gmail/authorize');
    await call('delete', '/connections/gmail');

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
    const plain = createApp(loadEnv({ NODE_ENV: 'test', LOG_LEVEL: 'silent' }));
    expect((await request(plain).get('/api/v1/me')).status).toBe(404);
    expect(() => loadEnv({ NODE_ENV: 'production', MOCK_API: 'true' })).toThrow('MOCK_API');
  });
});
