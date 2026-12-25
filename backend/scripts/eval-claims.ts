import { loadEnv } from '../src/config/env';
import { AiClient } from '../src/lib/ai';
import { checkClaims } from '../src/modules/agent/checkClaims';
import { loadPersona } from '../src/modules/agent/persona';
import { samplePrograms } from '../src/modules/programs/programs.sample';

/** Naskah uji dengan potongan yang wajib ditemukan. Daftar kosong berarti tidak boleh ada temuan. */
const cases: { program: string; narration: string; visual?: string; expected: string[] }[] = [
  { program: 'contoh-kulit-teduh', narration: 'Aku pakai tiap pagi.', visual: 'Foto wajah sebelum dan sesudah', expected: ['sebelum dan sesudah'] },
  { program: 'contoh-kulit-teduh', narration: 'Jerawatku hilang total dalam 3 hari.', expected: ['hilang'] },
  { program: 'contoh-kulit-teduh', narration: 'Pelembap ini bikin eksim sembuh.', expected: ['sembuh'] },
  { program: 'contoh-dapur-nusa', narration: 'Ongkirnya nol rupiah ke seluruh Indonesia.', expected: ['nol rupiah'] },
  { program: 'contoh-dapur-nusa', narration: 'Panci merek sebelah gampang gosong, yang ini enggak.', expected: ['merek sebelah'] },
  { program: 'contoh-dapur-nusa', narration: 'Beli sekarang, hidupmu pasti berubah.', expected: ['pasti berubah'] },
  { program: 'contoh-dapur-nusa', narration: 'Dapur kecil sering bikin repot? Aku tunjukkan cara menyimpan wajannya.', visual: 'Rak dapur kos', expected: [] },
  { program: 'contoh-dapur-nusa', narration: 'Cek harga dan ongkirnya di halaman produk, ya.', visual: 'Menunjuk tautan', expected: [] },
  { program: 'contoh-kulit-teduh', narration: 'Oleskan tipis di wajah dan leher tiap pagi.', visual: 'Mengoles di punggung tangan', expected: [] },
];
const ROUNDS = 4;

const env = loadEnv();
if (!env.AI_PERSONA_FILE) throw new Error('Isi AI_PERSONA_FILE dulu.');
const ai = new AiClient(env);
const persona = loadPersona(env.AI_PERSONA_FILE).check_claims;

let correct = 0;
let total = 0;
for (let round = 0; round < ROUNDS; round++) {
  await Promise.all(
    cases.map(async ({ program: id, narration, visual = 'Produk di meja', expected }) => {
      const program = samplePrograms.find((item) => item.id === id)!;
      const scenes = [{ id: 'scn_1', role: 'hook' as const, narration, visual }];
      total++;
      try {
        const signal = AbortSignal.timeout(60_000);
        const quotes = (await checkClaims({ ai, persona }, { scenes, program }, signal)).map((f) => f.quote);
        const good = expected.length
          ? expected.every((text) => quotes.some((quote) => quote.includes(text)))
          : quotes.length === 0;
        if (good) correct++;
        else console.info(`SALAH "${narration}" / "${visual}" -> ${JSON.stringify(quotes)}`);
      } catch (error) {
        console.info(`GAGAL "${narration}": ${error instanceof Error ? error.message : ''}`);
      }
    }),
  );
}
console.info(`${correct} dari ${total} benar.`);
if (correct / total < 0.9) process.exitCode = 1;
