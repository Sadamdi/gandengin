import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../theme/app_colors.dart';
import 'art.dart';
import 'mascot.dart';

/// Keadaan kosong, gagal, atau selesai: maskot, sebab, dan satu langkah berikutnya.
class StateView extends StatelessWidget {
  const StateView({
    required this.title,
    this.mood = Mood.ready,
    this.art,
    required this.message,
    this.action,
    this.mascotSize = 160,
    super.key,
  });

  factory StateView.error(Object error, VoidCallback onRetry) {
    final offline =
        error is ApiException && {'NETWORK', 'TIMEOUT'}.contains(error.code);
    return StateView(
      mood: Mood.confused,
      art: offline ? Art.putus : null,
      title: offline ? 'Server tidak terjangkau' : 'Gagal memuat',
      message: offline
          ? 'Agent bekerja di server, jadi perlu internet. Yang sudah tersimpan tetap aman.'
          : ApiException.describe(error),
      action: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Coba lagi'),
      ),
    );
  }

  final Mood mood;

  /// Menggantikan maskot.
  final Art? art;
  final String title;
  final String message;
  final Widget? action;
  final double mascotSize;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (art case final art?)
              ArtImage(art, height: mascotSize * 1.25)
            else
              Mascot(mood: mood, size: mascotSize, playful: true),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge!.copyWith(
                color: context.colors.muted,
              ),
            ),
            if (action case final action?) ...[
              const SizedBox(height: 20),
              action,
            ],
          ],
        ),
      ),
    ),
  );
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: SizedBox.square(
        dimension: 36,
        child: CircularProgressIndicator(
          strokeWidth: 5,
          semanticsLabel: 'Memuat',
        ),
      ),
    ),
  );
}
