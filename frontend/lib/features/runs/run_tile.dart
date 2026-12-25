import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/pieces.dart';
import 'data/run.dart';

IconData runIcon(RunKind kind) => switch (kind) {
  RunKind.findPrograms => Icons.travel_explore_rounded,
  RunKind.draftProposal => Icons.edit_note_rounded,
  RunKind.draftScript => Icons.movie_rounded,
};

class RunTile extends StatelessWidget {
  const RunTile(this.run, {super.key});

  final Run run;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: () => context.push(run.path),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(runIcon(run.kind), color: c.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    run.title.isEmpty ? 'Tugas agent' : run.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(run.outcome, style: context.text.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: 8),
            switch (run.status) {
              RunStatus.failed => const Tag('Gagal', tone: TagTone.bad),
              RunStatus.running => const Tag('Berjalan', tone: TagTone.good),
              RunStatus.succeeded => Text(
                formatClock(run.createdAt),
                style: context.text.bodySmall,
              ),
            },
          ],
        ),
      ),
    );
  }
}
