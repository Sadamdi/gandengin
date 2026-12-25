const NUMBER = /\d+(?:[.,]\d+)*/g;
/** Jumlah yang ditulis dengan huruf tidak bisa dicocokkan dengan data, jadi selalu ditolak. */
const SPELLED =
  /\b(?:(?:dua|tiga|empat|lima|enam|tujuh|delapan|sembilan) (?:belas|puluh|ratus|ribu|juta|miliar)|sepuluh|sebelas|seratus|seribu|sejuta|puluhan|ratusan|ribuan|jutaan)\b/gi;

function normalize(text: string): string {
  // 1.500 dan 1,500 berarti seribu lima ratus. 12,5 dan 12.5 berarti dua belas setengah.
  const plain = /^\d{1,3}([.,]\d{3})+$/.test(text)
    ? text.replace(/[.,]/g, '')
    : text.replaceAll(',', '.');
  return String(Number(plain));
}

const numbersIn = (text: string) => [...text.matchAll(NUMBER)].map(([match]) => match);

/** Angka di tulisan model yang tidak ada di sumbernya. */
export function inventedNumbers(text: string, sources: unknown[]): string[] {
  const known = new Set(numbersIn(JSON.stringify(sources)).map(normalize));
  return [
    ...numbersIn(text).filter((number) => !known.has(normalize(number))),
    ...[...text.matchAll(SPELLED)].map(([match]) => match),
  ];
}
