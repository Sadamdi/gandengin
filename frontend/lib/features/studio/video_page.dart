import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/app_scope.dart';
import '../../core/launch.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/state_view.dart';
import 'data/video.dart';

class VideoPage extends StatefulWidget {
  const VideoPage({required this.id, super.key});

  final String id;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  Timer? _timer;
  Video? _video;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final video = await AppScope.of(context).videos.get(widget.id);
      if (!mounted) return;
      setState(() {
        _video = video;
        _error = null;
      });
      if (!video.isFinished) _timer = Timer(const Duration(seconds: 2), _load);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  Future<void> _cancel() async {
    try {
      await AppScope.of(context).videos.cancel(widget.id);
      await _load();
    } on Exception catch (error) {
      if (mounted) showMessage(context, ApiException.describe(error));
    }
  }

  Future<void> _open() async {
    try {
      final uri = await AppScope.of(context).videos.signedUrl(widget.id);
      if (!mounted) return;
      await openLink(context, uri, 'Video tidak bisa dibuka.');
    } on Exception catch (error) {
      if (mounted) showMessage(context, ApiException.describe(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final video = _video;
    return Scaffold(
      appBar: AppBar(title: const Text('Render video')),
      body: error != null
          ? StateView.error(error, () {
              setState(() => _error = null);
              _load();
            })
          : video == null
          ? const Center(child: CircularProgressIndicator())
          : _content(context, video),
    );
  }

  Widget _content(BuildContext context, Video video) {
    final message = switch (video.status) {
      VideoStatus.queued => 'Menunggu worker video.',
      VideoStatus.running => 'Worker sedang membuat video.',
      VideoStatus.succeeded => 'Video siap diputar.',
      VideoStatus.cancelled => 'Render dibatalkan.',
      VideoStatus.failed => video.errorMessage ?? 'Render video gagal.',
    };
    return ListView(
      padding: pagePadding(context),
      children: [
        Icon(
          video.status == VideoStatus.succeeded
              ? Icons.movie_creation_rounded
              : Icons.movie_rounded,
          size: 92,
          color: context.colors.primary,
        ),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 16),
        if (!video.isFinished) ...[
          LinearProgressIndicator(value: video.progress / 100),
          const SizedBox(height: 8),
          Text('${video.progress}%', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: _cancel,
            child: const Text('Batalkan render'),
          ),
        ],
        if (video.status == VideoStatus.succeeded)
          BusyButton(
            label: 'Buka video',
            icon: Icons.open_in_new_rounded,
            onPressed: _open,
          ),
      ],
    );
  }
}
