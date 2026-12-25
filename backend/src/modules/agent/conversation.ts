import type { ZodType, z } from 'zod';
import { z as zod } from 'zod';
import { AppError } from '../../lib/errors';
import type { Ai, AiTool } from '../../lib/ai';

const MAX_TURNS = 8;
const MAX_CALLS = 12;

/** Pesan untuk model supaya memperbaiki panggilannya. Tidak pernah ditampilkan ke pengguna. */
export class ToolRejection extends Error {}

export interface AgentTool {
  definition: AiTool;
  /** Mengembalikan `done` kalau tugas selesai, atau `reply` untuk diteruskan ke model. */
  run(args: unknown): Promise<{ done: unknown } | { reply: unknown }>;
}

export function defineTool<S extends ZodType>(
  name: string,
  description: string,
  schema: S,
  run: (args: z.output<S>) => Promise<{ done: unknown } | { reply: unknown }>,
): AgentTool {
  const { $schema: _dropped, ...parameters } = zod.toJSONSchema(schema, { io: 'input' });
  return {
    definition: { name, description, parameters },
    async run(args) {
      const parsed = schema.safeParse(args);
      if (!parsed.success) {
        throw new ToolRejection(
          parsed.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`).join('; '),
        );
      }
      return run(parsed.data);
    },
  };
}

/**
 * Menjalankan percakapan sampai satu tool menyatakan selesai. Model hanya bisa memakai tool
 * yang diberikan, dan jumlah putaran serta panggilannya dibatasi.
 */
export async function converse(
  ai: Ai,
  options: { system: string; task: object; tools: AgentTool[]; signal: AbortSignal; maxTurns?: number },
): Promise<unknown> {
  const { system, task, tools, signal, maxTurns = MAX_TURNS } = options;
  const byName = new Map(tools.map((tool) => [tool.definition.name, tool]));
  const messages: object[] = [
    { role: 'system', content: system },
    { role: 'user', content: JSON.stringify(task) },
  ];
  let calls = 0;

  for (let turn = 0; turn < maxTurns; turn++) {
    const reply = await ai.chat({ messages, tools: tools.map((tool) => tool.definition), signal });
    messages.push({ ...reply, role: 'assistant' });
    if (!reply.tool_calls?.length) {
      messages.push({ role: 'user', content: 'Gunakan salah satu tool yang tersedia.' });
      continue;
    }
    for (const call of reply.tool_calls) {
      const answer = (content: unknown) =>
        messages.push({ role: 'tool', tool_call_id: call.id, content: JSON.stringify(content) });
      const tool = byName.get(call.function.name);
      if (!tool || ++calls > MAX_CALLS) {
        answer({ error: tool ? 'Batas panggilan tercapai. Kirim hasil akhir.' : 'Tool tidak ada.' });
        continue;
      }
      try {
        const outcome = await tool.run(parseArguments(call.function.arguments));
        if ('done' in outcome) return outcome.done;
        answer(outcome.reply);
      } catch (error) {
        if (!(error instanceof ToolRejection)) throw error;
        answer({ error: error.message });
      }
    }
  }
  throw new AppError('INTERNAL', 'Asisten belum menemukan hasil yang layak. Coba ulangi.');
}

function parseArguments(text: string): unknown {
  try {
    return JSON.parse(text);
  } catch {
    throw new ToolRejection('Argumen bukan JSON yang benar.');
  }
}
