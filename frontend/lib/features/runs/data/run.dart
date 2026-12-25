import '../../../core/json.dart';
import '../../discover/data/program.dart';

enum RunKind { findPrograms, draftProposal, draftScript }

enum RunStatus { running, succeeded, failed }

class RunStep {
  const RunStep({
    required this.title,
    required this.tool,
    required this.status,
    required this.summary,
  });

  factory RunStep.fromJson(Json json) => RunStep(
    title: json['title']! as String,
    tool: json['tool'] as String?,
    status: json['status']! as String,
    summary: json['summary'] as String?,
  );

  final String title;
  final String? tool;

  /// pending, running, succeeded, atau failed.
  final String status;
  final String? summary;
}

class Recommendation {
  const Recommendation(this.program, this.reason);

  final Program program;
  final String reason;
}

/// Bentuknya mengikuti `runSchema` di backend/src/contract/schemas.ts.
class Run {
  const Run({
    required this.id,
    required this.title,
    required this.kind,
    required this.status,
    required this.steps,
    required this.recommendations,
    required this.documentId,
    required this.errorMessage,
    required this.createdAt,
    required this.finishedAt,
  });

  factory Run.fromJson(Json json) {
    final result = json['result'] as Json?;
    final found = result?['recommendations'] as List<Object?>? ?? const [];
    return Run(
      id: json['id']! as String,
      title: json['title']! as String,
      kind: switch (json['kind']) {
        'find_programs' => RunKind.findPrograms,
        'draft_proposal' => RunKind.draftProposal,
        _ => RunKind.draftScript,
      },
      status: RunStatus.values.byName(json['status']! as String),
      steps: [
        for (final step in json['steps']! as List<Object?>)
          RunStep.fromJson(step! as Json),
      ],
      recommendations: [
        for (final item in found.cast<Json>())
          Recommendation(
            Program.fromJson(item['program']! as Json),
            item['reason']! as String,
          ),
      ],
      documentId: (result?['proposalId'] ?? result?['scriptId']) as String?,
      errorMessage: json['errorMessage'] as String?,
      createdAt: readTime(json['createdAt']),
      finishedAt: json['finishedAt'] == null
          ? null
          : readTime(json['finishedAt']),
    );
  }

  final String id;
  final String title;
  final RunKind kind;
  final RunStatus status;
  final List<RunStep> steps;
  final List<Recommendation> recommendations;

  /// Id proposal atau naskah yang dihasilkan.
  final String? documentId;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime? finishedAt;

  bool get isRunning => status == RunStatus.running;

  /// Alamat hasil di aplikasi, atau halaman tugasnya sendiri.
  String get path => switch (kind) {
    RunKind.draftProposal when documentId != null => '/proposal/$documentId',
    RunKind.draftScript when documentId != null => '/naskah/$documentId',
    _ => '/tugas/$id',
  };

  String get outcome {
    if (isRunning) return 'Sedang dikerjakan';
    if (status == RunStatus.failed) return 'Berhenti sebelum selesai';
    if (kind == RunKind.findPrograms) {
      return recommendations.isEmpty
          ? 'Tidak ada yang cocok'
          : '${recommendations.length} program cocok';
    }
    final seconds = finishedAt!.difference(createdAt).inSeconds;
    return '${steps.length} langkah, ${seconds < 1 ? 1 : seconds} detik';
  }
}
