import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/state_view.dart';
import 'data/script.dart';
import 'data/script_repository.dart';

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
            builder: (context, scripts, query) => RefreshIndicator(
              onRefresh: query.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  const _CaptionInvite(),
                  const SizedBox(height: 28),
                  if (scripts.isEmpty)
                    StateView(
                      art: Art.studio,
                      title: 'Belum ada naskah',
                      message: 'Pilih satu produk, lalu agent menulis naskahnya. Kalimat berisiko ditandai sebelum kamu merekam.',
                      action: FilledButton(
                        onPressed: () => context.go('/cari'),
                        child: const Text('Pilih produk'),
                      ),
                    )
                  else ...[
                    _Agenda(ScriptRepository.planned(scripts)),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Naskah video',
                            style: context.text.titleLarge,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => context.go('/cari'),
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: const Text('Buat'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                  for (final (index, script) in scripts.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Appear(
                        key: ValueKey(script.id),
                        index: index,
                        child: _ScriptCard(script),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Konten yang belum tayang, urut waktu.
class _Agenda extends StatelessWidget {
  const _Agenda(this.scripts);

  final List<Script> scripts;

  @override
  Widget build(BuildContext context) {
    if (scripts.isEmpty) return const SizedBox.shrink();
    final c = context.colors, text = context.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Jadwal tayang', style: text.titleLarge),
          const SizedBox(height: 4),
          for (final script in scripts)
            InkWell(
              onTap: () => context.push('/naskah/${script.id}'),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    ProductStage(script.art, size: 48, radius: 12),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatSchedule(script.publishAt!),
                            style: text.titleMedium,
                          ),
                          Text(
                            script.isLate
                                ? 'Lewat jadwal, ${script.programName}'
                                : script.programName,
                            style: text.bodyMedium!.copyWith(
                              color: script.isLate ? c.danger : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Jalan pintas untuk teks yang tidak punya naskah.
class _CaptionInvite extends StatelessWidget {
  const _CaptionInvite();

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    child: Pressable(
      onTap: () => context.push('/cek-caption'),
      color: context.colors.stage,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Cek caption', style: context.text.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    'Tempel teksnya, lihat kalimat mana yang berisiko.',
                    style: context.text.bodyMedium!.copyWith(
                      color: context.colors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const ArtImage(Art.caption, width: 118, height: 118),
          ],
        ),
      ),
    ),
  );
}

/// Kartu naskah dengan sampul tegak, seperti video pendek di profil.
class _ScriptCard extends StatelessWidget {
  const _ScriptCard(this.script);

  final Script script;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    child: Pressable(
      onTap: () => context.push('/naskah/${script.id}'),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            _Cover(script),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(script.programName, style: context.text.titleLarge),
                  Text(
                    '${script.scenes.length} adegan',
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  SceneStrip(script.scenes),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CheckTag(script),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    ),
  );
}

class _Cover extends StatelessWidget {
  const _Cover(this.script);

  final Script script;

  @override
  Widget build(BuildContext context) => Container(
    width: 84,
    height: 132,
    decoration: BoxDecoration(
      color: context.colors.stage,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        ArtImage(script.art, width: 76),
        Positioned(
          left: 6,
          bottom: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xCC10241C),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${script.durationSeconds} dtk',
              semanticsLabel: '${script.durationSeconds} detik',
              textScaler: TextScaler.noScaling,
              style: context.text.labelSmall!.copyWith(
                color: const Color(0xFFFFF6E9),
              ),
            ),
          ),
        ),
      ],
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
