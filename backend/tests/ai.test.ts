import { afterEach, describe, expect, it, vi } from 'vitest';
import { AiClient } from '../src/lib/ai';

const settings = {
  AI_BASE_URL: 'https://api.example.com/v1',
  AI_API_KEYS: ['kunci-1', 'kunci-2', 'kunci-3'],
  AI_MODELS: ['model-utama', 'model-cadangan'],
};
const ask = { messages: [{ role: 'user', content: 'halo' }], tools: [] };
const reply = () => Response.json({ choices: [{ message: { content: 'hai' } }] });

function fakeApi(...answers: (() => Response)[]) {
  const calls: string[] = [];
  vi.stubGlobal('fetch', async (_url: string, init: RequestInit) => {
    const key = new Headers(init.headers).get('authorization')?.replace('Bearer ', '');
    calls.push(`${JSON.parse(init.body as string).model} ${key}`);
    return (answers.shift() ?? (() => new Response('', { status: 503 })))();
  });
  return calls;
}

afterEach(() => vi.unstubAllGlobals());

describe('AiClient', () => {
  it('pindah kunci lalu pindah model saat kuota habis', async () => {
    const full = () => new Response('', { status: 429 });
    const calls = fakeApi(full, full, reply);
    expect((await new AiClient(settings).chat(ask)).content).toBe('hai');
    expect(calls).toEqual(['model-utama kunci-1', 'model-utama kunci-2', 'model-cadangan kunci-3']);
  });

  it('tidak mengulang permintaan yang memang salah dengan kunci lain', async () => {
    const calls = fakeApi(() => new Response('', { status: 400 }), reply);
    await new AiClient(settings).chat(ask);
    expect(calls).toEqual(['model-utama kunci-1', 'model-cadangan kunci-2']);
  });

  it('memberi pesan umum saat semua gagal', async () => {
    const calls = fakeApi();
    await expect(new AiClient(settings).chat(ask)).rejects.toThrow('Layanan AI sedang tidak bisa');
    expect(calls).toHaveLength(4);
  });
});
