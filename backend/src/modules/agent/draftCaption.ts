import { z } from 'zod';
import type { Program, Script } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { matchPatterns } from './claimRules';
import { converse, defineTool, ToolRejection } from './conversation';
import { programFacts } from './programFacts';
import { rejectUnfinished } from './textRules';

const ATTEMPTS = 4;

const draftSchema = z.object({
  text: z.string().trim().min(20).max(300).regex(/^[^#]*$/, 'Tagar ditulis di hashtags.'),
  hashtags: z
    .array(z.string().regex(/^#[\p{L}\p{N}_]{2,40}$/u, 'Tagar diawali # tanpa spasi.'))
    .min(3)
    .max(6),
});
export type CaptionDraft = z.infer<typeof draftSchema>;

export async function draftCaption(
  { ai, persona }: { ai: Ai; persona: string },
  { script, program }: { script: Script; program: Program },
  signal: AbortSignal,
): Promise<CaptionDraft> {
  const facts = programFacts(program);
  const scenes = script.scenes.map(({ role, narration }) => ({ role, narration }));
  const save = defineTool(
    'save_caption',
    'Menyimpan caption dan tagar untuk video ini.',
    draftSchema,
    async ({ text, hashtags }) => {
      rejectUnfinished([text, ...hashtags].join(' '), [facts, scenes]);
      // Tagar dibaca sebagai kata biasa, supaya #terbaik tidak lolos.
      const words = hashtags.map((tag) => tag.slice(1).replaceAll('_', ' ')).join('. ');
      const [risky] = matchPatterns([{ id: 'caption', narration: text, visual: words }]);
      if (risky) throw new ToolRejection(`Jangan memakai "${risky.quote}". ${risky.rule.meaning}`);
      const unique = new Map(hashtags.map((tag) => [tag.toLowerCase(), tag]));
      return { done: { text, hashtags: [...unique.values()] } };
    },
  );
  return (await converse(ai, {
    system: persona,
    task: { program: facts, scenes },
    tools: [save],
    signal,
    maxTurns: ATTEMPTS,
  })) as CaptionDraft;
}
