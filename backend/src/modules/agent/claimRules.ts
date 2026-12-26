import type { Program, Script } from '../../contract/schemas';

type Risk = Script['findings'][number]['risk'];

export interface ClaimRule {
  id: string;
  /** Penjelasan untuk model dan alasan bawaan untuk pengguna. */
  meaning: string;
  title: string;
  url: string | null;
  /** Dipakai kalau model tidak memberi saran, atau sarannya sendiri berisiko. */
  suggestion: string;
}

interface PatternRule extends ClaimRule {
  /** Kosong berarti hanya dinilai model. */
  pattern?: RegExp;
  risk: Risk;
}

const consumerLaw = 'https://peraturan.bpk.go.id/Details/45288/uu-no-8-tahun-1999';

const rules: PatternRule[] = [
  {
    id: 'janji',
    title: 'UU 8/1999 Pasal 9 ayat (1) huruf k',
    url: consumerLaw,
    meaning: 'Kalimat ini menjanjikan hasil yang belum pasti.',
    suggestion: 'Ceritakan cara pakainya tanpa menjanjikan hasil.',
    risk: 'high',
    pattern: /\b(?:di)?jamin(?:an)?\b|\bpasti (?:berhasil|untung|cocok|laku|ampuh|sembuh|puas)\b|\b100 ?(?:%|persen) (?:ampuh|berhasil|cocok|efektif)\b/gi,
  },
  {
    id: 'berlebihan',
    title: 'UU 8/1999 Pasal 9 ayat (1) huruf j',
    url: consumerLaw,
    meaning: 'Kata ini berlebihan kalau tidak disertai keterangan lengkap.',
    suggestion: 'Hapus kata ini, atau sebutkan keterangan lengkapnya.',
    risk: 'medium',
    pattern: /\btanpa (?:efek samping|risiko|resiko)\b|\b(?:sangat|paling|100%) aman\b|\btidak berbahaya\b/gi,
  },
  {
    id: 'harga',
    title: 'UU 8/1999 Pasal 10 huruf a dan d',
    url: consumerLaw,
    meaning: 'Harga, diskon, atau ongkir harus benar saat konten ditonton.',
    suggestion: 'Ajak penonton mengecek harga dan ongkir di halaman produk.',
    risk: 'medium',
    pattern: /\b(?:gratis|bebas) ongkir\b|\b(?:termurah|paling murah)\b|\b(?:diskon|promo) (?:besar|gila)[- ]?(?:besaran|gilaan)?\b/gi,
  },
  {
    id: 'kegunaan',
    title: 'UU 8/1999 Pasal 10 huruf b',
    url: consumerLaw,
    meaning: 'Kegunaan produk tidak boleh menyesatkan.',
    suggestion: 'Sebutkan kegunaan yang tertulis di halaman produk.',
    risk: 'medium',
  },
  {
    id: 'khasiat',
    title: 'Peraturan BPOM 18/2024 Pasal 2',
    url: 'https://peraturan.go.id/files/peraturan-bpom-no-18-tahun-2024.pdf',
    meaning: 'Kosmetik tidak boleh digambarkan seolah-olah obat.',
    suggestion: 'Ganti dengan manfaat perawatan yang tertulis di kemasan.',
    risk: 'high',
    pattern: /\b(?:menyembuhkan|mengobati|menghilangkan (?:jerawat|flek|penyakit)|obat (?:jerawat|flek))\b/gi,
  },
  {
    id: 'merendahkan',
    title: 'UU 8/1999 Pasal 9 ayat (1) huruf i',
    url: consumerLaw,
    meaning: 'Kalimat ini merendahkan produk lain.',
    suggestion: 'Bahas kelebihan produk ini saja.',
    risk: 'medium',
  },
  {
    id: 'superlatif',
    title: 'Etika Pariwara Indonesia: kata superlatif perlu bukti',
    url: null,
    meaning: 'Kata superlatif butuh bukti yang bisa ditunjukkan.',
    suggestion: 'Ganti dengan fakta yang bisa kamu tunjukkan di video.',
    risk: 'medium',
    pattern: /\b(?:nomor|no\.?) ?(?:1|satu)\b|\b(?:terbaik|terampuh|terhebat|nomer satu|paling (?:bagus|ampuh|hebat|laris))\b/gi,
  },
];

/** Aturan umum ditambah larangan dari pemilik program. */
export function rulesFor(program: Program | null): ClaimRule[] {
  return [
    ...rules.map(({ id, meaning, title, url, suggestion }) => ({ id, meaning, title, url, suggestion })),
    ...(program?.restrictions ?? []).map((text, index) => ({
      id: `program_${index + 1}`,
      meaning: text,
      title: `Syarat ${program!.name}: ${text}`,
      url: program!.signupUrl,
      suggestion: 'Hapus bagian ini, atau tulis ulang supaya sesuai syaratnya.',
    })),
  ];
}

const unproven =
  /\b(?:favorit|populer|digemari|disukai|berkualitas|tahan lama|awet|terpercaya)\b|\bbanyak (?:yang )?(?:orang|pengguna|dipilih|dipakai|memilih|memakai)\b/i;

/** Saran tidak boleh mengganti satu klaim dengan klaim lain yang juga belum terbukti. */
export const addsClaim = (text: string) =>
  unproven.test(text) || rules.some(({ pattern }) => pattern && text.search(pattern) >= 0);

export function matchPatterns(scenes: { id: string; narration: string; visual: string }[]) {
  return scenes.flatMap((scene) =>
    rules.flatMap((rule) =>
      [scene.narration, scene.visual].flatMap((text) =>
        [...(rule.pattern ? text.matchAll(rule.pattern) : [])].map(([quote]) => ({ scene, rule, quote })),
      ),
    ),
  );
}
