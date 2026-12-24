/// Bentuknya mengikuti `programSchema` di backend/src/contract/schemas.ts.
class Program {
  const Program({
    required this.id,
    required this.isSample,
    required this.name,
    required this.category,
    required this.summary,
    required this.commissionLabel,
    required this.cookieDays,
    required this.verified,
    required this.restrictions,
    required this.signupUrl,
  });

  factory Program.fromJson(Map<String, Object?> json) => Program(
    id: json['id']! as String,
    isSample: json['isSample']! as bool,
    name: json['name']! as String,
    category: json['category']! as String,
    summary: json['summary']! as String,
    commissionLabel:
        (json['commission']! as Map<String, Object?>)['label']! as String,
    cookieDays: json['cookieDays'] as int?,
    verified: json['verified']! as bool,
    restrictions: (json['restrictions']! as List<Object?>).cast<String>(),
    signupUrl: json['signupUrl'] as String?,
  );

  final String id;
  final bool isSample;
  final String name;
  final String category;
  final String summary;
  final String commissionLabel;
  final int? cookieDays;
  final bool verified;
  final List<String> restrictions;
  final String? signupUrl;
}
