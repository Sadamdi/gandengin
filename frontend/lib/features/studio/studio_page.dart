import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/state_view.dart';
import 'data/script.dart';

class StudioPage extends StatelessWidget {
  const StudioPage({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text('Studio', style: context.text.headlineMedium),
        ),
        Expanded(
          child: LiveQuery<List<Script>>(
            placeholder: Skeleton.cards(height: 112),
            load: (services) => services.scripts.list(),
            builder: (context, scripts, query) {
              if (scripts.isEmpty) {
                return StateView(
                  mood: Mood.ready,
                  title: 'Belum ada naskah',
                  message: 'Pilih satu program, lalu tekan Buat naskah video. Kalimat berisiko ditandai sebelum kamu merekam.',
                  action: FilledButton(
                    onPressed: () => context.go('/cari'),
                    child: const Text('Pilih program'),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: query.refresh,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: scripts.length + 2,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          'Naskah video pendek, diperiksa dulu sebelum kamu rekam.',
                          style: context.text.bodyMedium,
                        ),
                      );
                    }
                    if (index == scripts.length + 1) {
                      return OutlinedButton.icon(
                        onPressed: () => context.go('/cari'),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Pilih program untuk naskah baru'),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Appear(
                        index: index - 1,
                        child: _ScriptCard(scripts[index - 1]),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _ScriptCard extends StatelessWidget {
  const _ScriptCard(this.script);

  final Script script;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: () => context.push('/naskah/${script.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(script.programName, style: context.text.titleLarge),
            Text(
              '${script.durationSeconds} detik, ${script.scenes.length} adegan',
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: 12),
            SceneStrip(script.scenes),
            const SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: CheckTag(script)),
          ],
        ),
      ),
    ),
  );
}

/// Pita adegan. Panjang tiap potongan mengikuti panjang ucapannya.
class SceneStrip extends StatelessWidget {
  const SceneStrip(this.scenes, {super.key});

  final List<Scene> scenes;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      spacing: 3,
      children: [
        for (final scene in scenes)
          Expanded(
            flex: scene.narration.length.clamp(20, 400),
            child: Container(
              height: 10,
              decoration: BoxDecoration(
                color: context.colors.primary.withValues(
                  alpha: switch (scene.role) {
                    SceneRole.hook => 1,
                    SceneRole.reveal => 0.7,
                    SceneRole.proof => 0.5,
                    SceneRole.cta => 0.3,
                  },
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
      ],
    ),
  );
}

class CheckTag extends StatelessWidget {
  const CheckTag(this.script, {super.key});

  final Script script;

  @override
  Widget build(BuildContext context) {
    if (!script.isChecked) {
      return const Tag('Belum diperiksa', icon: Icons.refresh_rounded);
    }
    final count = script.findings.length;
    return count == 0
        ? const Tag(
            'Tidak ada temuan',
            icon: Icons.check_rounded,
            tone: TagTone.good,
          )
        : Tag(
            '$count temuan perlu dilihat',
            icon: Icons.warning_rounded,
            tone: TagTone.bad,
          );
  }
}
