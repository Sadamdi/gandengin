import { z } from 'zod';
import type { Env } from '../config/env';
import { AppError } from './errors';

const replySchema = z.object({
  choices: z
    .array(
      z.object({
        message: z.object({
          content: z.string().nullish(),
          tool_calls: z
            .array(
              z.object({
                id: z.string(),
                type: z.literal('function'),
                function: z.object({ name: z.string(), arguments: z.string() }),
              }),
            )
            .nullish(),
        }),
      }),
    )
    .min(1),
});

export type AiMessage = z.infer<typeof replySchema>['choices'][number]['message'];
type AiSettings = Pick<Env, 'AI_BASE_URL' | 'AI_API_KEYS' | 'AI_MODELS'>;

/** Bisa dicoba lagi dengan kunci lain: kunci ditolak, kuota habis, atau layanan sibuk. */
const RETRYABLE = new Set([401, 403, 408, 429, 500, 502, 503, 504]);
const KEYS_PER_MODEL = 2;

/**
 * Memanggil model lewat endpoint chat completions. Model dicoba sesuai urutan di AI_MODELS,
 * masing-masing dengan dua kunci bergantian. Alamat, kunci, dan nama model hanya ada di env.
 */
export class AiClient {
  private turn = 0;

  constructor(private readonly settings: AiSettings) {}

  async chat(body: { messages: object[]; tools?: object[] }): Promise<AiMessage> {
    const { AI_BASE_URL, AI_API_KEYS, AI_MODELS } = this.settings;
    if (!AI_BASE_URL || !AI_API_KEYS.length || !AI_MODELS.length) {
      throw new Error('AI_BASE_URL, AI_API_KEYS, dan AI_MODELS harus diisi.');
    }
    const attempts = Math.min(KEYS_PER_MODEL, AI_API_KEYS.length);
    for (const model of AI_MODELS) {
      for (let i = 0; i < attempts; i++) {
        const key = AI_API_KEYS[this.turn++ % AI_API_KEYS.length];
        const res = await fetch(`${AI_BASE_URL}/chat/completions`, {
          method: 'POST',
          headers: { authorization: `Bearer ${key}`, 'content-type': 'application/json' },
          body: JSON.stringify({ model, ...body }),
          signal: AbortSignal.timeout(30_000),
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
