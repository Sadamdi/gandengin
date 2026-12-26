import { z } from 'zod';
import type { Program } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { converse, defineTool, ToolRejection } from './conversation';
import { inventedNumbers } from './grounding';
import { programFacts } from './programFacts';

const draftSchema = z.object({
  subject: z.string().trim().min(5).max(150).regex(/^[^\r\n]*$/),
  body: z.string().trim().min(200).max(4000),
});
export type ProposalDraft = z.infer<typeof draftSchema>;

const ATTEMPTS = 3;

export async function draftProposal(
  { ai, persona }: { ai: Ai; persona: string },
  input: { program: Program; creatorName: string; creatorProfile: string },
  signal: AbortSignal,
): Promise<ProposalDraft> {
  const save = defineTool(
    'save_proposal',
    'Menyimpan subjek dan isi email proposal.',
    draftSchema,
    async (draft) => {
      const text = `${draft.subject}\n${draft.body}`;
      if (/\[[^\]\n]*\]|\{[^}\n]*\}/.test(text)) {
        throw new ToolRejection('Jangan memakai bagian kosong dalam kurung.');
      }
      if (draft.subject === draft.subject.toUpperCase()) {
        throw new ToolRejection('Subjek jangan huruf besar semua.');
      }
      const odd = /\p{L}*\p{Ll}\p{Lu}{2,}\p{Ll}\p{L}*/u.exec(text)?.[0];
      if (odd && !JSON.stringify(input).includes(odd)) {
        throw new ToolRejection(`Huruf besar di tengah kata salah: ${odd}.`);
      }
      const invented = inventedNumbers(text, [input]);
      if (invented.length) {
        throw new ToolRejection(`Angka ini tidak ada di data: ${invented.join(', ')}.`);
      }
      return { done: draft };
    },
  );
  return (await converse(ai, {
    system: persona,
    task: { ...input, program: programFacts(input.program) },
    tools: [save],
    signal,
    maxTurns: ATTEMPTS,
  })) as ProposalDraft;
}
