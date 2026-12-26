import type { Express } from 'express';
import request from 'supertest';
import { expect } from 'vitest';
import { createApp, type Services } from '../src/app';
import { loadEnv, type Env } from '../src/config/env';
import { endpoints } from '../src/contract/endpoints';
import type { Program } from '../src/contract/schemas';
import type { Ai, AiRequest } from '../src/lib/ai';
import { createLogger } from '../src/lib/logger';

export const testEnv = (extra: Record<string, string> = {}): Env =>
  loadEnv({ NODE_ENV: 'test', LOG_LEVEL: 'silent', ...extra });

export const createTestApp = (env: Env, services: Omit<Services, 'logger'> = {}) =>
  createApp(env, { logger: createLogger(env), ...services });

interface Params {
  id?: string;
  query?: object;
  body?: object;
}
export type ContractCall = (method: string, path: string, params?: Params) => Promise<never>;

/** Memanggil endpoint lalu memastikan status dan isi jawabannya sesuai kontrak. */
export async function contractCall(
  app: Express,
  seen: Set<string>,
  token: string,
  method: string,
  path: string,
  { id = '', query = {}, body }: Params = {},
): Promise<never> {
  const endpoint = endpoints.find((e) => e.method === method && e.path === path);
  if (!endpoint) throw new Error(`${method} ${path} tidak ada di kontrak`);
  let req = request(app)[endpoint.method](`/api/v1${path.replace('{id}', id)}`).query(query);
  if (endpoint.auth) req = req.set('Authorization', `Bearer ${token}`);
  const res = body ? await req.send(body) : await req;
  expect(res.status, `${method} ${path}: ${res.text}`).toBe(endpoint.status);
  seen.add(`${method} ${path}`);
  return endpoint.data.parse(res.body.data) as never;
}

type Call = [tool: string, args: object];

/** Model palsu yang memanggil tool sesuai urutan. Jawaban untuk model dicatat di `received`. */
export function scriptedAi(...turns: Call[][]): Ai & { received: string[] } {
  const received: string[] = [];
  let next = 0;
  return {
    received,
    async chat({ messages }: AiRequest) {
      const last = messages.at(-1) as { role: string; content: string };
      if (last.role === 'tool') received.push(last.content);
      const calls = turns[next++];
      if (!calls) throw new Error('Model palsu kehabisan jawaban.');
      return {
        content: null,
        tool_calls: calls.map(([name, args], index) => ({
          id: `call_${next}_${index}`,
          function: { name, arguments: JSON.stringify(args) },
        })),
      };
    },
  };
}

export const testPersona = {
  find_programs: 'uji',
  draft_proposal: 'uji',
  draft_script: 'uji',
  check_claims: 'uji',
  draft_caption: 'uji',
  draft_appeal: 'uji',
};

export const testProgram: Program = {
  id: 'dapur',
  source: 'sample',
  isSample: true,
  name: 'Dapur',
  category: 'Dapur',
  summary: 'Wajan',
  commission: { type: 'one-time', label: '12%', percent: 12 },
  cookieDays: 7,
  verified: false,
  restrictions: ['Dilarang menyebut merek lain'],
  signupUrl: null,
};
