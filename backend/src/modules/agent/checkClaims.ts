import { z } from 'zod';
import type { Program, Script } from '../../contract/schemas';
import type { Ai } from '../../lib/ai';
import { addsClaim, matchPatterns, rulesFor } from './claimRules';
import { converse, defineTool, ToolRejection } from './conversation';
import type { Scene } from './draftScript';

type Finding = Script['findings'][number];
const ATTEMPTS = 3;

/** Menggabungkan pola tetap dan pembacaan model. Melempar galat kalau model tidak bisa dipakai. */
export async function checkClaims(
  { ai, persona }: { ai: Ai; persona: string },
  { scenes, program }: { scenes: Scene[]; program: Program | null },
  signal: AbortSignal,
): Promise<Finding[]> {
  const rules = rulesFor(program);
  const byRule = new Map(rules.map((rule) => [rule.id, rule]));
  const byScene = new Map(scenes.map((scene) => [scene.id, scene]));

  const report = defineTool(
    'report_findings',
    'Melaporkan penilaian semua aturan dan kalimat yang melanggarnya. Findings kosong kalau tidak ada.',
    z.object({
      /** Memaksa model menilai setiap aturan, bukan berhenti di temuan pertama. */
      review: z.array(z.object({ ruleId: z.string(), violated: z.boolean() })),
      findings: z
        .array(
          z.object({
            sceneId: z.string(),
            quote: z.string().trim().min(3).max(300),
            ruleId: z.string(),
            risk: z.enum(['low', 'medium', 'high']),
            reason: z.string().trim().min(5).max(300),
            suggestion: z
              .string()
              .trim()
              .min(5)
              .max(300)
              .describe(
                'Cara mengubah kalimatnya. Pakai pengalaman pribadi kreator atau hal yang bisa ditunjukkan di video. Jangan menambah klaim baru soal mutu, daya tahan, popularitas, harga, atau hasil.',
              ),
          }),
        )
        .max(20),
    }),
    async ({ review, findings }) => {
      const verdicts = new Map(review.map(({ ruleId, violated }) => [ruleId, violated]));
      const skipped = rules.filter(({ id }) => !verdicts.has(id)).map(({ id }) => id);
      if (skipped.length) throw new ToolRejection(`Aturan belum dinilai: ${skipped.join(', ')}.`);
      const unexplained = rules
        .filter(({ id }) => verdicts.get(id) && !findings.some(({ ruleId }) => ruleId === id))
        .map(({ id }) => id);
      if (unexplained.length) {
        throw new ToolRejection(`Tulis kutipan untuk aturan yang dilanggar: ${unexplained.join(', ')}.`);
      }
      for (const { sceneId, quote, ruleId, reason, suggestion } of findings) {
        if (/\bprogram_\d/.test(`${reason} ${suggestion}`)) {
          throw new ToolRejection('Jangan menulis kode aturan di alasan atau saran.');
        }
        const scene = byScene.get(sceneId);
        if (!scene) throw new ToolRejection(`Adegan ${sceneId} tidak ada.`);
        if (!byRule.has(ruleId)) throw new ToolRejection(`Aturan ${ruleId} tidak ada.`);
        if (!scene.narration.includes(quote) && !scene.visual.includes(quote)) {
          throw new ToolRejection(`Kutipan "${quote}" tidak persis sama dengan naskah.`);
        }
      }
      return { done: findings };
    },
  );

  const fromModel = (await converse(ai, {
    system: persona,
    task: {
      texts: scenes.flatMap(({ id, narration, visual }) => [
        { sceneId: id, kind: 'narration', text: narration },
        ...(visual ? [{ sceneId: id, kind: 'visual', text: visual }] : []),
      ]),
      rules: rules.map(({ id, meaning }) => ({ id, meaning })),
    },
    tools: [report],
    signal,
    maxTurns: ATTEMPTS,
  })) as (Pick<Finding, 'sceneId' | 'quote' | 'risk' | 'reason' | 'suggestion'> & { ruleId: string })[];

  const merged = fromModel.map(({ ruleId, ...finding }) => {
    const { title, url, suggestion } = byRule.get(ruleId)!;
    return {
      ...finding,
      suggestion: addsClaim(finding.suggestion) ? suggestion : finding.suggestion,
      rule: { title, url },
    };
  });
  for (const { scene, rule, quote } of matchPatterns(scenes)) {
    // Kalimat yang sudah dijelaskan model tidak perlu muncul dua kali.
    const covered = merged.some(
      (finding) =>
        finding.sceneId === scene.id && finding.quote.toLowerCase().includes(quote.toLowerCase()),
    );
    if (covered) continue;
    merged.push({
      sceneId: scene.id,
      quote,
      risk: rule.risk,
      reason: rule.meaning,
      suggestion: rule.suggestion,
      rule: { title: rule.title, url: rule.url },
    });
  }
  return merged.map((finding, index) => ({ id: `fnd_${index + 1}`, ...finding }));
}
