/// Data fiktif dengan bentuk yang sama seperti jawaban server.
const user = {
  'id': 'usr_1',
  'name': 'Rani',
  'email': 'rani@example.com',
  'expiresAt': null,
};

const program = {
  'id': 'contoh-dapur',
  'source': 'sample',
  'isSample': true,
  'name': 'Dapur Nusa',
  'category': 'Peralatan dapur',
  'summary': 'Wajan untuk dapur kecil.',
  'commission': {'type': 'one-time', 'label': '12%', 'percent': 12},
  'cookieDays': null,
  'verified': false,
  'restrictions': <String>[],
  'signupUrl': null,
};

const ownProgram = {
  'id': 'own_1',
  'source': 'own',
  'isSample': false,
  'name': 'Sepatu lari ringan',
  'category': 'Olahraga',
  'summary': '',
  'commission': {'type': 'one-time', 'label': '7,5%', 'percent': 7.5},
  'cookieDays': null,
  'verified': false,
  'restrictions': ['Dilarang pamer hasil', 'Harga sesuai halaman'],
  'signupUrl': 'https://toko.example/sepatu',
};

const commissions = <Object>[
  {
    'id': 'kms_1',
    'programName': 'Wajan Dapur Nusa',
    'amount': 1250000,
    'deducted': 6250,
    'status': 'paid',
    'earnedOn': '2026-12-20',
    'note': '',
    'updatedAt': '2026-12-26T03:00:00.000Z',
  },
  {
    'id': 'kms_2',
    'programName': 'Sepatu lari',
    'amount': 300000,
    'deducted': 0,
    'status': 'held',
    'earnedOn': '2026-11-12',
    'note': 'Ditahan karena retur',
    'updatedAt': '2026-12-26T03:00:00.000Z',
  },
];

Map<String, Object?> run({
  String kind = 'find_programs',
  String status = 'succeeded',
  Object? result,
}) => {
  'id': 'run_1',
  'title': 'Mencari alat masak kos',
  'kind': kind,
  'status': status,
  'steps': [
    {
      'id': 'step_1',
      'title': 'Mencari program',
      'tool': 'search_programs',
      'status': status == 'running' ? 'running' : 'succeeded',
      'summary': null,
    },
  ],
  'result': result,
  'errorMessage': null,
  'createdAt': '2026-12-26T03:00:00.000Z',
  'finishedAt': status == 'running' ? null : '2026-12-26T03:00:11.000Z',
};

const recommendations = {
  'kind': 'find_programs',
  'recommendations': [
    {'program': program, 'reason': 'Cocok untuk dapur kecil.'},
  ],
};

Map<String, Object?> proposal({
  String status = 'draft',
  String? recipient,
  int version = 1,
}) => {
  'id': 'prp_1',
  'programId': 'contoh-dapur',
  'programName': 'Dapur Nusa',
  'recipientEmail': recipient,
  'subject': 'Tawaran ulasan',
  'body': 'Halo tim Dapur Nusa.',
  'status': status,
  'version': version,
  'updatedAt': '2026-12-26T03:00:00.000Z',
};

const contentHash =
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

Map<String, Object?> approval([String status = 'pending']) => {
  'id': 'apv_1',
  'action': 'send_email',
  'proposalId': 'prp_1',
  'status': status,
  'contentHash': contentHash,
  'preview': {
    'from': 'demo@example.com',
    'to': 'brand@example.com',
    'subject': 'Tawaran ulasan',
    'body': 'Halo tim Dapur Nusa.',
  },
  'impact': 'Mode demo',
  'execution': {
    'status': status == 'approved' ? 'succeeded' : 'not_started',
    'mode': 'demo',
    'message': null,
  },
  'createdAt': '2026-12-26T03:00:00.000Z',
  'decidedAt': status == 'pending' ? null : '2026-12-26T03:01:00.000Z',
};

Map<String, Object?> script({bool checked = true, int version = 1}) => {
  'id': 'scr_1',
  'programId': 'contoh-dapur',
  'programName': 'Dapur Nusa',
  'programCategory': 'Peralatan dapur',
  'durationSeconds': 30,
  'scenes': [
    {
      'id': 'scene_1',
      'role': 'hook',
      'visual': 'Wajan di kompor',
      'narration': 'Dijamin tidak lengket.',
    },
  ],
  'findings': [
    if (checked)
      {
        'id': 'fnd_1',
        'sceneId': 'scene_1',
        'quote': 'Dijamin',
        'risk': 'high',
        'reason': 'Menjanjikan hasil.',
        'suggestion': 'Tulis pengalamanmu.',
        'rule': {'title': 'Klaim berlebihan', 'url': null},
      },
  ],
  'checkedAt': checked ? '2026-12-26T03:00:00.000Z' : null,
  'version': version,
  'updatedAt': '2026-12-26T03:00:00.000Z',
};

const caption = {
  'text': 'Dapur kecil tetap enak dipakai masak.',
  'hashtags': ['#dapurkecil', '#anakkos', '#masak'],
  'findings': <Object>[],
};

/// Naskah yang captionnya sudah ada dan jadwalnya sudah lewat.
final plannedScript = {
  ...script(),
  'caption': caption,
  'publishAt': '2026-01-02T12:00:00.000Z',
  'publishedAt': null,
};

final appealed = {
  ...commissions.last as Map<String, Object?>,
  'appeal': {
    'body': 'Halo tim, saya meminta komisi ini ditinjau ulang.',
    'evidence': ['Berkas video mentah'],
    'weakness': 'Alasan retur belum dijawab.',
    'createdAt': '2026-12-27T03:00:00.000Z',
  },
};
