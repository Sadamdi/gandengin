import { z } from 'zod';
import type { Program, RunResult } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import type { ProgramRepository } from '../programs/programs.repository';
import { converse, defineTool, ToolRejection } from './conversation';
import { inventedNumbers } from './grounding';
import { programFacts } from './programFacts';
import type { TaskContext } from './task';

const MAX_LISTED = 12;

export async function findPrograms(
  { ai, programs, persona }: { ai: Ai; programs: ProgramRepository; persona: string },
  input: { niche: string; notes?: string },
  { step, signal }: TaskContext,
): Promise<RunResult> {
  const opened = new Map<string, Program>();
  let searched = false;

  const search = defineTool(
    'search_programs',
    'Mencari program afiliasi dengan satu atau dua kata kunci.',
    z.object({ query: z.string().trim().min(2).max(60) }),
    async ({ query }) => {
      const found = await step(`Mencari "${query}"`, 'search_programs', async () => {
        const value = await programs.search({ q: query });
        return { value, summary: value.length ? `${value.length} program ditemukan` : 'Tidak ada hasil' };
      });
      searched = true;
      return {
        reply: found.slice(0, MAX_LISTED).map(({ id, name, category, summary, commission }) => ({
          id,
          name,
          category,
          summary,
          commission: commission.label,
        })),
      };
    },
  );

  const open = defineTool(
    'get_program',
    'Membuka detail satu program, termasuk syaratnya. Wajib sebelum program dipilih.',
    z.object({ id: z.string().min(1).max(80) }),
    async ({ id }) => {
      const program = await step('Membuka detail program', 'get_program', async () => {
        const value = await programs.findById(id);
        return { value, summary: value?.name ?? 'Program tidak ditemukan' };
      }).catch(() => {
        // Satu program yang gagal dibuka tidak menghentikan pencarian.
        throw new ToolRejection('Detail program ini sedang tidak bisa dibuka. Pilih yang lain.');
      });
      if (!program) throw new ToolRejection('Program tidak ditemukan. Pakai id dari hasil pencarian.');
      opened.set(id, program);
      return { reply: programFacts(program) };
    },
  );

  const submit = defineTool(
    'submit_recommendations',
    'Mengirim pilihan akhir, terbaik lebih dulu. Daftar kosong kalau tidak ada yang cocok.',
    z.object({
      recommendations: z
        .array(z.object({ programId: z.string(), reason: z.string().trim().min(10).max(500) }))
        .max(3),
    }),
    async ({ recommendations }) => {
      if (!searched) throw new ToolRejection('Cari program dulu.');
      const ids = recommendations.map(({ programId }) => programId);
      if (new Set(ids).size !== ids.length) throw new ToolRejection('Program tidak boleh berulang.');
      const picked = recommendations.map(({ programId, reason }) => {
        const program = opened.get(programId);
        if (!program) throw new ToolRejection(`Buka detail ${programId} dulu.`);
        const invented = inventedNumbers(reason, [program, input]);
        if (invented.length) {
          throw new ToolRejection(`Angka ini tidak ada di data: ${invented.join(', ')}.`);
        }
        return { program, reason };
      });
      return { done: picked };
    },
  );

  const recommendations = (await converse(ai, {
    system: persona,
    task: input,
    tools: [search, open, submit],
    signal,
  })) as { program: Program; reason: string }[];
  await step('Memeriksa pilihan', null, async () => ({
    value: null,
    summary: recommendations.length ? `${recommendations.length} program dipilih` : 'Belum ada yang cocok',
  }));
  return { kind: 'find_programs', recommendations };
}
