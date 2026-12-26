import '../../../core/json.dart';
import '../../../core/widgets/art.dart';

enum SceneRole {
  hook('Pembuka'),
  reveal('Produk'),
  proof('Bukti'),
  cta('Ajakan');

  const SceneRole(this.label);
  final String label;
}

class Scene {
  const Scene({
    required this.id,
    required this.role,
    required this.visual,
    required this.narration,
  });

  factory Scene.fromJson(Json json) => Scene(
    id: json['id']! as String,
    role: SceneRole.values.byName(json['role']! as String),
    visual: json['visual']! as String,
    narration: json['narration']! as String,
  );

  final String id;
  final SceneRole role;
  final String visual;
  final String narration;

  Scene copyWith({String? visual, String? narration}) => Scene(
    id: id,
    role: role,
    visual: visual ?? this.visual,
    narration: narration ?? this.narration,
  );

  Json toJson() => {
    'id': id,
    'role': role.name,
    'visual': visual,
    'narration': narration,
  };
}

class Finding {
  const Finding({
    required this.sceneId,
    required this.quote,
    required this.risk,
    required this.reason,
    required this.suggestion,
    required this.ruleTitle,
    required this.ruleUrl,
  });

  factory Finding.fromJson(Json json) {
    final rule = json['rule']! as Json;
    return Finding(
      sceneId: json['sceneId']! as String,
      quote: json['quote']! as String,
      risk: json['risk']! as String,
      reason: json['reason']! as String,
      suggestion: json['suggestion']! as String,
      ruleTitle: rule['title']! as String,
      ruleUrl: rule['url'] as String?,
    );
  }

  final String sceneId;
  final String quote;

  /// low, medium, atau high.
  final String risk;
  final String reason;
  final String suggestion;
  final String ruleTitle;
  final String? ruleUrl;

  String get riskLabel => switch (risk) {
    'high' => 'Risiko tinggi',
    'medium' => 'Risiko sedang',
    _ => 'Risiko rendah',
  };
}

class Caption {
  const Caption({
    required this.text,
    required this.hashtags,
    required this.findings,
  });

  factory Caption.fromJson(Json json) => Caption(
    text: json['text']! as String,
    hashtags: (json['hashtags']! as List<Object?>).cast<String>(),
    findings: [
      for (final finding in json['findings']! as List<Object?>)
        Finding.fromJson(finding! as Json),
    ],
  );

  final String text;
  final List<String> hashtags;
  final List<Finding> findings;

  String get plainText => '$text\n\n${hashtags.join(' ')}';
}

/// Bentuknya mengikuti `scriptSchema` di backend/src/contract/schemas.ts.
class Script {
  const Script({
    required this.id,
    required this.programName,
    required this.programCategory,
    required this.durationSeconds,
    required this.scenes,
    required this.findings,
    required this.isChecked,
    required this.version,
    this.caption,
    this.publishAt,
    this.publishedAt,
  });

  factory Script.fromJson(Json json) => Script(
    id: json['id']! as String,
    programName: json['programName']! as String,
    programCategory: json['programCategory'] as String? ?? '',
    durationSeconds: json['durationSeconds']! as int,
    scenes: [
      for (final scene in json['scenes']! as List<Object?>)
        Scene.fromJson(scene! as Json),
    ],
    findings: [
      for (final finding in json['findings']! as List<Object?>)
        Finding.fromJson(finding! as Json),
    ],
    isChecked: json['checkedAt'] != null,
    version: json['version']! as int,
    caption: switch (json['caption']) {
      final Json caption => Caption.fromJson(caption),
      _ => null,
    },
    publishAt: _time(json['publishAt']),
    publishedAt: _time(json['publishedAt']),
  );

  final String id;
  final String programName;
  final String programCategory;
  final int durationSeconds;
  final List<Scene> scenes;
  final List<Finding> findings;

  /// Salah berarti naskah berubah sejak pemeriksaan terakhir.
  final bool isChecked;
  final int version;

  /// Null kalau belum dibuat, atau naskahnya sudah berubah.
  final Caption? caption;
  final DateTime? publishAt;
  final DateTime? publishedAt;

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.parse(value).toLocal() : null;

  bool get isPlanned => publishAt != null && publishedAt == null;
  bool get isLate => isPlanned && publishAt!.isBefore(DateTime.now());

  Art get art => Art.forProduct(programCategory, programName);

  /// Perkiraan detik mulai dan selesai satu adegan, dari panjang ucapannya.
  String timing(Scene scene) {
    int words(Scene scene) =>
        scene.narration.trim().split(RegExp(r'\s+')).length;
    final total = scenes.fold(0, (sum, item) => sum + words(item));
    final before = scenes
        .takeWhile((item) => item.id != scene.id)
        .fold(0, (sum, item) => sum + words(item));
    int second(int count) => (durationSeconds * count / total).round();
    return 'Detik ${second(before)} sampai ${second(before + words(scene))}';
  }

  /// Teks untuk ditempel ke aplikasi lain.
  String get plainText => [
    for (final (index, scene) in scenes.indexed)
      '${index + 1}. ${scene.role.label}\n'
          'Gambar: ${scene.visual}\n'
          'Ucapan: ${scene.narration}',
  ].join('\n\n');
}
