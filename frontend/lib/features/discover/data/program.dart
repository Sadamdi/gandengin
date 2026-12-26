import '../../../core/json.dart';
import '../../../core/widgets/art.dart';

/// Bentuknya mengikuti `programSchema` di backend/src/contract/schemas.ts.
class Program {
  const Program({
    required this.id,
    required this.isSample,
    required this.isOwn,
    required this.name,
    required this.category,
    required this.summary,
    required this.commissionLabel,
    required this.percent,
    required this.cookieDays,
    required this.verified,
    required this.restrictions,
    required this.signupUrl,
  });

  factory Program.fromJson(Json json) => Program(
    id: json['id']! as String,
    isSample: json['isSample']! as bool,
    isOwn: json['source'] == 'own',
    name: json['name']! as String,
    category: json['category']! as String,
    summary: json['summary']! as String,
    commissionLabel: (json['commission']! as Json)['label']! as String,
    percent: ((json['commission']! as Json)['percent'] as num?)?.toDouble(),
    cookieDays: json['cookieDays'] as int?,
    verified: json['verified']! as bool,
    restrictions: (json['restrictions']! as List<Object?>).cast<String>(),
    signupUrl: json['signupUrl'] as String?,
  );

  final String id;
  final bool isSample;

  /// Ditambahkan pengguna sendiri dan hanya terlihat olehnya.
  final bool isOwn;
  final String name;
  final String category;
  final String summary;
  final String commissionLabel;

  /// Null kalau komisinya bukan persen atau tidak dicantumkan.
  final double? percent;
  final int? cookieDays;
  final bool verified;
  final List<String> restrictions;
  final String? signupUrl;

  Art get art => Art.forProduct(category, '$name $summary');

  String get cookieLabel =>
      cookieDays == null ? 'Cookie tidak tercatat' : 'Cookie $cookieDays hari';

  String get restrictionLabel => restrictions.isEmpty
      ? 'Syarat tidak tercatat'
      : '${restrictions.length} aturan';
}
