import { z } from 'zod';
import type { Env } from '../config/env';
import { AppError } from './errors';

const toolCallSchema = z.looseObject({
  id: z.string(),
  function: z.looseObject({ name: z.string(), arguments: z.string() }),
});
// Kolom tambahan dipertahankan karena sebagian model memintanya dikirim balik di putaran berikutnya.
const messageSchema = z.looseObject({
  content: z.string().nullish(),
  tool_calls: z.array(toolCallSchema).nullish(),
});
const replySchema = z.object({ choices: z.array(z.object({ message: messageSchema })).min(1) });

export type AiReply = z.infer<typeof messageSchema>;
export interface AiTool {
  name: string;
  description: string;
  parameters: object;
}
export interface AiRequest {
  messages: object[];
  tools: AiTool[];
  signal?: AbortSignal;
}
/** Bentuk yang dipakai agent, supaya model bisa diganti saat tes. */
export interface Ai {
  chat(request: AiRequest): Promise<AiReply>;
}

type AiSettings = Pick<Env, 'AI_BASE_URL' | 'AI_API_KEYS' | 'AI_MODELS'>;

/** Bisa dicoba lagi dengan kunci lain: kunci ditolak, kuota habis, atau layanan sibuk. */
const RETRYABLE = new Set([401, 403, 408, 429, 500, 502, 503, 504]);
const KEYS_PER_MODEL = 2;
const CALL_TIMEOUT_MS = 30_000;

/**
 * Memanggil model lewat endpoint chat completions. Model dicoba sesuai urutan di AI_MODELS,
 * masing-masing dengan dua kunci bergantian. Alamat, kunci, dan nama model hanya ada di env.
 */
export class AiClient implements Ai {
  private turn = 0;

  constructor(private readonly settings: AiSettings) {
    const { AI_BASE_URL, AI_API_KEYS, AI_MODELS } = settings;
    if (!AI_BASE_URL || !AI_API_KEYS.length || !AI_MODELS.length) {
      throw new Error('AI_BASE_URL, AI_API_KEYS, dan AI_MODELS harus diisi.');
    }
  }

  async chat({ messages, tools, signal }: AiRequest): Promise<AiReply> {
    const { AI_BASE_URL, AI_API_KEYS, AI_MODELS } = this.settings;
    const attempts = Math.min(KEYS_PER_MODEL, AI_API_KEYS.length);
    const body = {
      messages,
      tools: tools.map((tool) => ({ type: 'function', function: tool })),
      tool_choice: 'required',
    };
    for (const model of AI_MODELS) {
      for (let i = 0; i < attempts; i++) {
        if (signal?.aborted) throw new AppError('INTERNAL', 'Tugas melewati batas waktu.');
        const key = AI_API_KEYS[this.turn++ % AI_API_KEYS.length];
        const timeout = AbortSignal.timeout(CALL_TIMEOUT_MS);
        const res = await fetch(`${AI_BASE_URL}/chat/completions`, {
          method: 'POST',
          headers: { authorization: `Bearer ${key}`, 'content-type': 'application/json' },
          body: JSON.stringify({ model, ...body }),
          signal: signal ? AbortSignal.any([signal, timeout]) : timeout,
        }).catch(() => null);
        if (res?.ok) {
          const reply = replySchema.safeParse(await res.json().catch(() => null));
          if (reply.success) return reply.data.choices[0]!.message;
        } else if (res && !RETRYABLE.has(res.status)) {
          break;
        }
      }
    }
    throw new AppError('INTERNAL', 'Layanan AI sedang tidak bisa dipakai. Coba lagi nanti.');
  }
}
