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
  sample({
    id: 'contoh-rasa-nenek',
    name: 'Rasa Nenek (contoh)',
    category: 'Makanan',
    summary: 'Sambal botol dan keripik rumahan.',
    percent: 10,
    cookieDays: 7,
    restrictions: ['Dilarang menyebut produk sebagai obat', 'Tampilkan kemasan aslinya'],
  }),
  sample({
    id: 'contoh-lemari-lina',
    name: 'Lemari Lina (contoh)',
    category: 'Fesyen',
    summary: 'Topi dan tas kanvas untuk dipakai harian.',
    percent: 14,
    cookieDays: 7,
    restrictions: ['Dilarang memakai foto dari toko lain'],
  }),
  sample({
    id: 'contoh-suara-saku',
    name: 'Suara Saku (contoh)',
    category: 'Elektronik',
    summary: 'Headphone dan pengisi daya untuk perjalanan.',
    percent: 5,
    cookieDays: 3,
    restrictions: ['Garansi harus sesuai halaman produk', 'Dilarang membandingkan dengan merek lain'],
  }),
  sample({
    id: 'contoh-pojok-kamar',
    name: 'Pojok Kamar (contoh)',
    category: 'Rumah',
    summary: 'Lampu meja dan pot tanaman.',
    percent: 11,
    cookieDays: 14,
    restrictions: ['Wajib menandai konten berbayar'],
  }),
  sample({
    id: 'contoh-tumbuh-riang',
    name: 'Tumbuh Riang (contoh)',
    category: 'Ibu dan bayi',
    summary: 'Botol susu dan balok kayu.',
    percent: 9,
    cookieDays: 7,
    restrictions: ['Dilarang memberi saran medis', 'Wajah anak hanya boleh tampil seizin orang tuanya'],
  }),
  sample({
    id: 'contoh-halaman-baru',
    name: 'Halaman Baru (contoh)',
    category: 'Buku',
    summary: 'Buku catatan dan pensil untuk belajar.',
    percent: 7,
    cookieDays: 30,
    restrictions: ['Harga harus sesuai halaman produk'],
  }),
];
