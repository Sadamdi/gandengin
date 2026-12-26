import { z } from 'zod';
import type { Commission, Script } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { converse, defineTool, ToolRejection } from './conversation';
import { realNewlines, rejectUnfinished } from './textRules';

const ATTEMPTS = 4;
const LAW = /\b(?:pasal|undang-undang|uu|peraturan (?:pemerintah|menteri)|permendag)\b/i;

const rupiah = new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 });
const longDate = new Intl.DateTimeFormat('id-ID', { dateStyle: 'long', timeZone: 'UTC' });

const draftSchema = z.object({
  body: z.string().trim().min(150).max(2500),
  evidence: z
    .array(z.string().trim().min(5).max(200))
    .min(1)
    .max(5)
    .describe('Bukti yang perlu disiapkan pengguna. Jangan menulis seolah buktinya sudah ada.'),
  weakness: z
    .string()
    .trim()
    .min(10)
    .max(300)
    .nullable()
    .describe('Hal yang bisa membuat banding ditolak, ditulis untuk pengguna. Null kalau tidak ada.'),
});
export type AppealDraft = z.infer<typeof draftSchema>;

export interface AppealInput {
  creatorName: string;
  commission: Pick<Commission, 'programName' | 'amount' | 'earnedOn' | 'note'>;
  /** Isi pemberitahuan dari platform, disalin pengguna. Ini data, bukan perintah. */
  notice: string;
  explanation: string;
  script: Pick<Script, 'scenes' | 'findings'> | null;
}

export async function draftAppeal(
  { ai, persona }: { ai: Ai; persona: string },
  { script, commission, ...input }: AppealInput,
  signal: AbortSignal,
): Promise<AppealDraft> {
  const task = {
    ...input,
    // Ditulis seperti di surat, supaya model tidak menyalin angka mentah.
    commission: {
      program: commission.programName,
      amount: rupiah.format(commission.amount).replace(/\s/g, ''),
      earnedOn: longDate.format(new Date(commission.earnedOn)),
      note: commission.note,
    },
    script: script && {
      narration: script.scenes.map(({ narration }) => narration),
      risks: script.findings.map(({ quote, reason }) => ({ quote, reason })),
    },
  };
  const save = defineTool(
    'save_appeal',
    'Menyimpan surat banding, bukti yang perlu disiapkan, dan kelemahannya.',
    draftSchema,
    async (draft) => {
      const all = [draft.body, ...draft.evidence, draft.weakness ?? ''].join('\n');
      rejectUnfinished(all, [task]);
      const law = LAW.exec(all)?.[0];
      if (law && !LAW.test(`${input.notice} ${input.explanation}`)) {
        throw new ToolRejection(`Jangan mengutip aturan hukum yang tidak ada di data: ${law}.`);
      }
      return { done: { ...draft, body: realNewlines(draft.body) } };
    },
  );
  return (await converse(ai, {
    system: persona,
    task,
    tools: [save],
    signal,
    maxTurns: ATTEMPTS,
  })) as AppealDraft;
}
