import type { Program } from '../../contract/schemas';

type SampleInput = Pick<Program, 'id' | 'name' | 'category' | 'summary' | 'cookieDays' | 'restrictions'> & {
  percent: number | null;
};

function sample({ percent, ...rest }: SampleInput): Program {
  return {
    ...rest,
    source: 'sample',
    isSample: true,
    commission: {
      type: 'one-time',
      label: percent === null ? 'Tidak dicantumkan' : `${percent}%`,
      percent,
    },
    verified: false,
    signupUrl: null,
  };
}

/** Semua brand, komisi, dan syarat di sini fiktif. */
export const samplePrograms: Program[] = [
  sample({
    id: 'contoh-dapur-nusa',
    name: 'Dapur Nusa (contoh)',
    category: 'Peralatan dapur',
    summary: 'Wajan dan panci untuk memasak di dapur kecil.',
    percent: 12,
    cookieDays: 7,
    restrictions: ['Dilarang menjanjikan gratis ongkir', 'Harga harus sesuai halaman produk'],
  }),
  sample({
    id: 'contoh-saji-cepat',
    name: 'Saji Cepat (contoh)',
    category: 'Peralatan dapur',
    summary: 'Alat potong dan wadah bekal untuk masak hemat.',
    percent: 8,
    cookieDays: 14,
    restrictions: ['Wajib menandai konten berbayar'],
  }),
  sample({
    id: 'contoh-kulit-teduh',
    name: 'Kulit Teduh (contoh)',
    category: 'Perawatan kulit',
    summary: 'Skincare harian: pelembap dan tabir surya.',
    percent: 15,
    cookieDays: 7,
    restrictions: ['Dilarang membuat klaim menyembuhkan', 'Dilarang memakai foto sebelum dan sesudah'],
  }),
  sample({
    id: 'contoh-langkah-ringan',
    name: 'Langkah Ringan (contoh)',
    category: 'Olahraga',
    summary: 'Sepatu lari dan perlengkapan latihan.',
    percent: null,
    cookieDays: null,
    restrictions: [],
  }),
];
