import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/art.dart';
import '../../core/widgets/pressable.dart';
import 'data/commission.dart';

/// Ringkasan komisi di Beranda. Kalengnya menyembul dari tepi kartu.
class CommissionBanner extends StatelessWidget {
  const CommissionBanner(this.summary, {super.key});

  final CommissionSummary summary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final empty = summary.entries.isEmpty;
    final held = summary.total(CommissionStatus.held);
    final waiting = summary.total(CommissionStatus.waiting);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Semantics(
          container: true,
          button: true,
          child: Pressable(
            onTap: () => context.go('/komisi'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 150, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    empty ? 'Catat komisimu' : 'Komisi sudah cair',
                    style: empty
                        ? context.text.titleLarge
                        : context.text.titleSmall,
                  ),
                  if (empty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Yang cair, yang ditahan, dan potongannya.',
                      style: context.text.bodyMedium,
                    ),
                  ] else ...[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatRupiah(summary.total(CommissionStatus.paid)),
                        style: context.text.headlineMedium!.copyWith(
                          color: c.primary,
                        ),
                      ),
                    ),
                    Text(
                      held > 0
                          ? '${formatRupiah(held)} ditahan'
                          : waiting > 0
                          ? '${formatRupiah(waiting)} menunggu cair'
                          : 'Tidak ada yang tertahan',
                      style: context.text.bodyMedium!.copyWith(
                        color: held > 0 ? c.danger : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const Positioned(
          right: 4,
          bottom: 4,
          child: IgnorePointer(child: ArtImage(Art.komisi, width: 148)),
        ),
      ],
    );
  }
}
