import '../../../core/json.dart';

enum VideoStatus { queued, running, succeeded, cancelled, failed }

class Video {
  const Video({
    required this.id,
    required this.scriptId,
    required this.status,
    required this.progress,
    required this.signedUrl,
    required this.errorMessage,
    required this.createdAt,
    required this.finishedAt,
  });

  factory Video.fromJson(Json json) => Video(
    id: json['id']! as String,
    scriptId: json['scriptId']! as String,
    status: VideoStatus.values.byName(json['status']! as String),
    progress: json['progress']! as int,
    signedUrl: json['signedUrl'] as String?,
    errorMessage: json['errorMessage'] as String?,
    createdAt: readTime(json['createdAt']),
    finishedAt: json['finishedAt'] == null
        ? null
        : readTime(json['finishedAt']),
  );

  final String id;
  final String scriptId;
  final VideoStatus status;
  final int progress;
  final String? signedUrl;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime? finishedAt;

  bool get isFinished => switch (status) {
    VideoStatus.succeeded ||
    VideoStatus.cancelled ||
    VideoStatus.failed => true,
    VideoStatus.queued || VideoStatus.running => false,
  };
}
