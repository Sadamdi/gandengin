import { z } from 'zod';
import type { Program } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { converse, defineTool, ToolRejection } from './conversation';
import { programFacts } from './programFacts';
import { realNewlines, rejectUnfinished } from './textRules';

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
      if (draft.subject === draft.subject.toUpperCase()) {
        throw new ToolRejection('Subjek jangan huruf besar semua.');
      }
      rejectUnfinished(text, [input]);
      return { done: { ...draft, body: realNewlines(draft.body) } };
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
