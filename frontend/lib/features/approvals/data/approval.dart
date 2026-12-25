import '../../../core/json.dart';

enum ApprovalStatus { pending, approved, rejected, superseded }

/// Bentuknya mengikuti `approvalSchema` di backend/src/contract/schemas.ts.
class Approval {
  const Approval({
    required this.id,
    required this.proposalId,
    required this.status,
    required this.contentHash,
    required this.from,
    required this.to,
    required this.subject,
    required this.body,
    required this.impact,
    required this.isDemo,
    required this.isDelivered,
    required this.createdAt,
    required this.decidedAt,
  });

  factory Approval.fromJson(Json json) {
    final preview = json['preview']! as Json;
    final execution = json['execution']! as Json;
    return Approval(
      id: json['id']! as String,
      proposalId: json['proposalId']! as String,
      status: ApprovalStatus.values.byName(json['status']! as String),
      contentHash: json['contentHash']! as String,
      from: preview['from']! as String,
      to: preview['to']! as String,
      subject: preview['subject']! as String,
      body: preview['body']! as String,
      impact: json['impact']! as String,
      isDemo: execution['mode'] == 'demo',
      isDelivered: execution['status'] == 'succeeded',
      createdAt: readTime(json['createdAt']),
      decidedAt: json['decidedAt'] == null ? null : readTime(json['decidedAt']),
    );
  }

  final String id;
  final String proposalId;
  final ApprovalStatus status;

  /// Sidik jari isi yang dilihat pengguna. Server menolak kalau isinya berubah.
  final String contentHash;
  final String from;
  final String to;
  final String subject;
  final String body;
  final String impact;
  final bool isDemo;
  final bool isDelivered;
  final DateTime createdAt;
  final DateTime? decidedAt;

  bool get isPending => status == ApprovalStatus.pending;
}
