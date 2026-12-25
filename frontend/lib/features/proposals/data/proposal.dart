import '../../../core/json.dart';

enum ProposalStatus {
  draft('Draf'),
  awaitingApproval('Menunggu izinmu'),
  sent('Sudah disetujui'),
  rejected('Ditolak'),
  failed('Gagal dikirim');

  const ProposalStatus(this.label);
  final String label;
}

/// Bentuknya mengikuti `proposalSchema` di backend/src/contract/schemas.ts.
class Proposal {
  const Proposal({
    required this.id,
    required this.programName,
    required this.recipientEmail,
    required this.subject,
    required this.body,
    required this.status,
    required this.version,
  });

  factory Proposal.fromJson(Json json) => Proposal(
    id: json['id']! as String,
    programName: json['programName']! as String,
    recipientEmail: json['recipientEmail'] as String?,
    subject: json['subject']! as String,
    body: json['body']! as String,
    status: switch (json['status']) {
      'awaiting_approval' => ProposalStatus.awaitingApproval,
      final String name => ProposalStatus.values.byName(name),
      _ => throw const FormatException('status'),
    },
    version: json['version']! as int,
  );

  final String id;
  final String programName;
  final String? recipientEmail;
  final String subject;
  final String body;
  final ProposalStatus status;
  final int version;
}
