/// Data contoh untuk rekaman. Brand dan angkanya fiktif, sama dengan program
/// contoh di server, dan namanya diberi tanda "(contoh)" di layar.
Map<String, Object?> _program(
  String id,
  String name,
  String category,
  String summary,
  int percent,
  int cookieDays,
  List<String> restrictions,
) => {
  'id': id,
  'source': 'sample',
  'isSample': true,
  'name': '$name (contoh)',
  'category': category,
  'summary': summary,
  'commission': {'type': 'one-time', 'label': '$percent%', 'percent': percent},
  'cookieDays': cookieDays,
  'verified': false,
  'restrictions': restrictions,
  'signupUrl': null,
};

final dapur = _program(
  'contoh-dapur-nusa',
  'Dapur Nusa',
  'Peralatan dapur',
  'Wajan dan panci untuk memasak di dapur kecil.',
  12,
  7,
  ['Dilarang menjanjikan gratis ongkir', 'Harga harus sesuai halaman produk'],
);
final saji = _program(
  'contoh-saji-cepat',
  'Saji Cepat',
  'Peralatan dapur',
  'Alat potong dan wadah bekal untuk masak hemat.',
  8,
  14,
  ['Wajib menandai konten berbayar'],
);

const user = {
  'id': 'usr_1',
  'name': 'Rani',
  'email': 'rani@example.com',
  'expiresAt': '2027-01-02T03:00:00.000Z',
};

/// Langkah pencarian. Ada [selesai] langkah yang sudah beres.
Map<String, Object?> cari(int selesai) {
  const langkah = [
    ('Mencari "alat masak"', 'search_programs', '2 program ditemukan'),
    ('Membuka detail program', 'get_program', 'Dapur Nusa (contoh)'),
    ('Membuka detail program', 'get_program', 'Saji Cepat (contoh)'),
    ('Memeriksa pilihan', null, 'Komisi dan aturan sudah dibandingkan'),
  ];
  final beres = selesai >= langkah.length;
  return {
    'id': 'run_1',
    'title': 'Mencari alat masak kos',
    'kind': 'find_programs',
    'status': beres ? 'succeeded' : 'running',
    'steps': [
      for (final (i, (title, tool, summary)) in langkah.indexed)
        if (i <= selesai)
          {
            'id': 'step_$i',
            'title': title,
            'tool': tool,
            'status': i < selesai ? 'succeeded' : 'running',
            'summary': i < selesai ? summary : null,
          },
    ],
    'result': beres
        ? {
            'kind': 'find_programs',
            'recommendations': [
              {
                'program': dapur,
                'reason': 'Wajan dan panci cocok untuk penonton anak kos, dan komisinya paling tinggi.',
              },
              {
                'program': saji,
                'reason': 'Masa cookie 14 hari, pas untuk konten bekal.',
              },
            ],
          }
        : null,
    'errorMessage': null,
    'createdAt': '2026-12-26T03:00:00.000Z',
    'finishedAt': beres ? '2026-12-26T03:00:11.000Z' : null,
  };
}

Map<String, Object?> persetujuan(String status) => {
  'id': 'apv_1',
  'action': 'send_email',
  'proposalId': 'prp_1',
  'status': status,
  'contentHash': 'a' * 64,
  'preview': {
    'from': 'demo@example.com',
    'to': 'kolab@example.com',
    'subject': 'Penawaran kerja sama afiliasi Dapur Nusa',
    'body': 'Halo tim Dapur Nusa,\n\nAku Rani, seorang kreator yang membuat video resep murah untuk anak kos.\n\nAku melihat wajan dan panci dari program ini sangat cocok dibagikan kepada penontonku yang sering memasak di dapur kecil.\n\nJika tim Dapur Nusa tertarik, silakan membalas email ini.\n\nSalam,\nRani',
  },
  'impact': 'Mode simulasi',
  'execution': {
    'status': status == 'approved' ? 'succeeded' : 'not_started',
    'mode': 'demo',
    'message': null,
  },
  'createdAt': '2026-12-26T03:00:00.000Z',
  'decidedAt': status == 'pending' ? null : '2026-12-26T03:01:00.000Z',
};

const kalimatBaru = 'Wajan ini kupakai tiap hari buat masak di kos.';

Map<String, Object?> naskah({
  required bool diperiksa,
  bool dibetulkan = false,
}) => {
  'id': 'scr_1',
  'programId': 'contoh-dapur-nusa',
  'programName': 'Dapur Nusa (contoh)',
  'programCategory': 'Peralatan dapur',
  'durationSeconds': 30,
  'scenes': [
    {
      'id': 'scene_1',
      'role': 'hook',
      'visual': 'Wajan di atas kompor kos.',
      'narration': dibetulkan
          ? kalimatBaru
          : 'Wajan ini dijamin awet selamanya, beli sekarang.',
    },
    {
      'id': 'scene_2',
      'role': 'reveal',
      'visual': 'Tunjukkan wajan dari dekat.',
      'narration':
          'Kenalin Dapur Nusa, wajan dan panci buat dapur kecil anak kos.',
    },
    {
      'id': 'scene_3',
      'role': 'proof',
      'visual': 'Masak telur sampai matang.',
      'narration': 'Aku pakai buat sarapan, dan cucinya cukup dibilas.',
    },
    {
      'id': 'scene_4',
      'role': 'cta',
      'visual': 'Tunjuk tautan di profil.',
      'narration': 'Kalau mau lihat harganya, tautannya ada di profilku.',
    },
  ],
  'findings': [
    if (diperiksa)
      {
        'id': 'fnd_1',
        'sceneId': 'scene_1',
        'quote': 'dijamin awet selamanya',
        'risk': 'high',
        'reason': 'Menjanjikan hasil yang tidak bisa dibuktikan.',
        'suggestion': 'Ceritakan pengalamanmu memakainya.',
        'rule': {'title': 'Klaim berlebihan', 'url': null},
      },
  ],
  'checkedAt': diperiksa ? '2026-12-26T03:00:00.000Z' : null,
  'version': 1,
  'updatedAt': '2026-12-26T03:00:00.000Z',
};

final kulit = _program(
  'contoh-kulit-teduh',
  'Kulit Teduh',
  'Perawatan kulit',
  'Skincare harian: pelembap dan tabir surya.',
  15,
  7,
  [
    'Dilarang membuat klaim menyembuhkan',
    'Dilarang memakai foto sebelum dan sesudah',
  ],
);

final semuaProgram = [
  dapur,
  saji,
  kulit,
  _program(
    'contoh-rasa-nenek',
    'Rasa Nenek',
    'Makanan',
    'Sambal botol dan keripik rumahan.',
    10,
    7,
    ['Tampilkan kemasan aslinya'],
  ),
  _program(
    'contoh-lemari-lina',
    'Lemari Lina',
    'Fesyen',
    'Topi dan tas kanvas untuk dipakai harian.',
    14,
    7,
    ['Dilarang memakai foto dari toko lain'],
  ),
];

/// Produk yang ditambahkan pengguna sendiri.
const sepatu = {
  'id': 'own_1',
  'source': 'own',
  'isSample': false,
  'name': 'Dumbel rumahan 3 kg',
  'category': 'Olahraga',
  'summary': '',
  'commission': {'type': 'one-time', 'label': '7,5%', 'percent': 7.5},
  'cookieDays': null,
  'verified': false,
  'restrictions': ['Harga harus sesuai halaman produk'],
  'signupUrl': 'https://example.com/dumbel',
};

Map<String, Object?> _komisi(
  int id,
  String nama,
  int jumlah,
  int potongan,
  String status,
  String tanggal,
) => {
  'id': 'kms_$id',
  'programName': nama,
  'amount': jumlah,
  'deducted': potongan,
  'status': status,
  'earnedOn': tanggal,
  'note': '',
  'updatedAt': '2026-12-26T03:00:00.000Z',
};

final komisi = <Object>[
  _komisi(1, 'Wajan Dapur Nusa', 640000, 3200, 'waiting', '2026-12-22'),
  _komisi(2, 'Serum Kulit Teduh', 1250000, 6250, 'paid', '2026-12-09'),
  _komisi(3, 'Dumbel rumahan 3 kg', 300000, 0, 'held', '2026-11-27'),
  _komisi(4, 'Sambal Rasa Nenek', 820000, 0, 'paid', '2026-11-11'),
  _komisi(5, 'Tas kanvas Lemari Lina', 560000, 0, 'paid', '2026-10-18'),
];

/// Naskah yang captionnya sudah ada dan tayangnya sudah direncanakan.
final terjadwal = {
  ...naskah(diperiksa: true),
  'caption': {
    'text': 'Dapur kos sempit bukan alasan jajan terus. Ini caraku menata alat masak supaya tetap enak dipakai.',
    'hashtags': ['#dapurkecil', '#anakkos', '#masakdikos'],
    'findings': <Object>[],
  },
  'publishAt': '2027-01-02T12:00:00.000Z',
  'publishedAt': null,
};

/// Dua komisi yang ditahan: suratnya sudah ada, dan yang belum dibuat.
final ditahan = <Object>[
  {
    ..._komisi(0, 'Wajan Dapur Nusa', 350000, 0, 'held', '2026-12-18'),
    'id': 'kms_banding',
    'appeal': {
      'body': 'Kepada Tim Peninjau Program Afiliasi,\n\nSehubungan dengan penahanan komisi sebesar Rp350.000 tanggal 18 Desember 2026, saya mengajukan peninjauan ulang.\n\nPemberitahuan menyebut konten terindikasi tidak asli. Video tersebut saya rekam sendiri di dapur kos saya, dan berkas mentahnya masih tersimpan.\n\nSaya bersedia melampirkan bukti kalau diperlukan.\n\nHormat saya,\nRani',
      'evidence': [
        'Berkas video mentah di HP',
        'Tangkapan layar pemberitahuan',
      ],
      'weakness': 'Kamu belum menyebut kapan videonya direkam.',
      'createdAt': '2026-12-27T03:00:00.000Z',
    },
  },
  {
    ..._komisi(0, 'Serum Kulit Teduh', 210000, 0, 'held', '2026-12-15'),
    'id': 'kms_ditahan',
  },
];
