import { z } from 'zod';
import { sceneSchema, type Program } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { converse, defineTool, ToolRejection } from './conversation';
import { inventedNumbers } from './grounding';
import { programFacts } from './programFacts';

export type Scene = z.infer<typeof sceneSchema>;

const WORDS_PER_SECOND = 2.5;
const ATTEMPTS = 3;

const draftSchema = z.object({
  scenes: z
    .array(
      z.object({
        role: sceneSchema.shape.role,
        visual: z.string().trim().min(5).max(300),
        narration: z.string().trim().min(5).max(500),
      }),
    )
    .min(3)
    .max(8),
});

export async function draftScript(
  { ai, persona }: { ai: Ai; persona: string },
  { program, durationSeconds }: { program: Program; durationSeconds: number },
  signal: AbortSignal,
): Promise<Scene[]> {
  const maxWords = Math.floor(durationSeconds * WORDS_PER_SECOND);
  const save = defineTool(
    'save_script',
    'Menyimpan naskah video, adegan pertama lebih dulu.',
    draftSchema,
    async ({ scenes }) => {
      if (scenes[0]!.role !== 'hook' || scenes.at(-1)!.role !== 'cta') {
        throw new ToolRejection('Adegan pertama harus hook dan adegan terakhir harus cta.');
      }
      const words = scenes.flatMap(({ narration }) => narration.split(/\s+/)).length;
      if (words > maxWords) {
        throw new ToolRejection(`Narasi ${words} kata, paling banyak ${maxWords} kata.`);
      }
      const invented = inventedNumbers(scenes.map(({ narration }) => narration).join(' '), [program]);
      if (invented.length) {
        throw new ToolRejection(`Angka ini tidak ada di data: ${invented.join(', ')}.`);
      }
      return { done: scenes.map((scene, index) => ({ id: `scn_${index + 1}`, ...scene })) };
    },
  );
  return (await converse(ai, {
    system: persona,
    task: { program: programFacts(program), durationSeconds, maxWords },
    tools: [save],
    signal,
    maxTurns: ATTEMPTS,
  })) as Scene[];
}
