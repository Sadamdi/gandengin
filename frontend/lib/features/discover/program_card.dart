import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/pressable.dart';
import 'data/program.dart';

void openProgram(BuildContext context, Program program) =>
    context.push('/program/${Uri.encodeComponent(program.id)}', extra: program);

/// Tag gambar produk yang ikut berpindah ke halaman detailnya.
Object programHero(Program program) => 'gambar-${program.id}';

/// Satu baris program: barangnya, namanya, lalu komisinya.
class ProgramCard extends StatelessWidget {
  const ProgramCard(this.program, {this.reason, super.key});

  final Program program;

  /// Alasan agent memilih program ini.
  final String? reason;

  /// Layar sempit atau huruf besar: komisinya pindah ke bawah.
  static bool _crowded(BuildContext context) =>
      MediaQuery.sizeOf(context).width /
          MediaQuery.textScalerOf(context).scale(1) <
      310;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    child: Pressable(
      onTap: () => openProgram(context, program),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ProductStage(
                  program.art,
                  size: 88,
                  heroTag: programHero(program),
                ),
                const SizedBox(width: 14),
                Expanded(child: _Name(program)),
                if (!_crowded(context)) ...[
                  const SizedBox(width: 10),
                  _Commission(program),
                  const SizedBox(width: 6),
                ],
              ],
            ),
            if (_crowded(context))
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
                child: Text(
                  'Komisi ${program.commissionLabel}',
                  style: context.text.titleMedium!.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
            if (reason case final reason?)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
                child: _Reason(reason),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Pilihan pertama agent, dibuat besar supaya langsung terlihat.
class TopProgramCard extends StatelessWidget {
  const TopProgramCard(this.program, {required this.reason, super.key});

  final Program program;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      button: true,
      child: Pressable(
        onTap: () => openProgram(context, program),
        radius: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 176,
              color: c.stage,
              padding: const EdgeInsets.fromLTRB(16, 12, 0, 0),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Hero(
                      tag: programHero(program),
                      child: ArtImage(program.art, height: 164),
                    ),
                  ),
                  const Align(
                    alignment: Alignment.topLeft,
                    child: Tag(
                      'Pilihan utama',
                      icon: Icons.check_rounded,
                      tone: TagTone.solid,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: _Name(program)),
                      const SizedBox(width: 10),
                      _Commission(program, large: true),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _Reason(reason),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name(this.program);

  final Program program;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(program.name, style: context.text.titleLarge),
      const SizedBox(height: 2),
      Text(program.category, style: context.text.bodyMedium),
      Text(program.restrictionLabel, style: context.text.bodySmall),
      if (program.isSample && !program.name.contains('contoh')) ...[
        const SizedBox(height: 6),
        const Tag('Contoh'),
      ],
    ],
  );
}

class _Commission extends StatelessWidget {
  const _Commission(this.program, {this.large = false});

  final Program program;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final label = program.commissionLabel;
    final hasNumber = label.contains(RegExp(r'\d'));
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 104),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            label,
            textAlign: TextAlign.end,
            style: hasNumber
                ? context.text.titleLarge!.copyWith(
                    color: context.colors.primary,
                    fontSize: switch (label.length) {
                      > 6 => 17,
                      _ when large => 34,
                      _ => 26,
                    },
                    height: 1.15,
                  )
                : context.text.titleSmall,
          ),
          Text('komisi', style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _Reason extends StatelessWidget {
  const _Reason(this.reason);

  final String reason;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: 'Alasan agent: ', style: context.text.titleSmall),
        TextSpan(text: reason),
      ],
    ),
    style: context.text.bodyMedium!.copyWith(color: context.colors.ink),
  );
}
