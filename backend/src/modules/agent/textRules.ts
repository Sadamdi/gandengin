import { ToolRejection } from './conversation';
import { inventedNumbers } from './grounding';

/** Sebagian model mengirim baris baru sebagai dua huruf, garis miring dan n. */
export const realNewlines = (text: string) => text.replace(/\\r?\\n|\\n/g, '\n');

/** Syarat yang sama untuk semua tulisan model yang akan disalin atau dikirim pengguna. */
export function rejectUnfinished(text: string, sources: unknown[]) {
  if (/\[[^\]\n]*\]|\{[^}\n]*\}/.test(text)) {
    throw new ToolRejection('Jangan memakai bagian kosong dalam kurung.');
  }
  const odd = /\p{L}*\p{Ll}\p{Lu}{2,}\p{Ll}\p{L}*/u.exec(text)?.[0];
  if (odd && !JSON.stringify(sources).includes(odd)) {
    throw new ToolRejection(`Huruf besar di tengah kata salah: ${odd}.`);
  }
  const invented = inventedNumbers(text, sources);
  if (invented.length) {
    throw new ToolRejection(`Angka ini tidak ada di data: ${invented.join(', ')}.`);
  }
}
