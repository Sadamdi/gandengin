import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/state_view.dart';
import 'data/approval.dart';
import 'waiting_card.dart';

class ApprovalsPage extends StatelessWidget {
  const ApprovalsPage({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text('Persetujuan', style: context.text.headlineMedium),
        ),
        Expanded(
          child: LiveQuery<List<Approval>>(
            placeholder: Skeleton.cards(),
            load: (services) => services.approvals.list(),
            builder: (context, approvals, query) {
              if (approvals.isEmpty) {
                return StateView(
                  mood: Mood.ready,
                  title: 'Belum ada yang perlu izinmu',
                  message: 'Proposal yang kamu ajukan muncul di sini. Tidak ada email yang keluar sebelum kamu setuju.',
                  action: FilledButton(
                    onPressed: () => context.go('/cari'),
                    child: const Text('Cari program dulu'),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: query.refresh,
                child: _list(context, approvals),
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _list(BuildContext context, List<Approval> approvals) {
    final waiting = approvals.where((item) => item.isPending).toList();
    final decided = approvals.where((item) => !item.isPending).toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Text(
          'Email hanya keluar dari sini, setelah kamu setuju.',
          style: context.text.bodyMedium,
        ),
        const SizedBox(height: 16),
        for (final (index, approval) in waiting.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Appear(index: index, child: WaitingCard(approval)),
          ),
        if (decided.isNotEmpty) ...[
          if (waiting.isNotEmpty) const SizedBox(height: 12),
          Text('Sudah diputuskan', style: context.text.titleLarge),
          const SizedBox(height: 12),
        ],
        for (final (index, approval) in decided.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Appear(
              index: waiting.length + index,
              child: _DecidedCard(approval),
            ),
          ),
      ],
    );
  }
}

class _DecidedCard extends StatelessWidget {
  const _DecidedCard(this.approval);

  final Approval approval;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: () => context.push('/persetujuan/${approval.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ApprovalTag(approval),
                const Spacer(),
                Text(
                  formatWhen(approval.decidedAt ?? approval.createdAt),
                  style: context.text.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(approval.subject, style: context.text.titleLarge),
            Text(approval.to, style: context.text.bodyMedium),
          ],
        ),
      ),
    ),
  );
}

class ApprovalTag extends StatelessWidget {
  const ApprovalTag(this.approval, {super.key});

  final Approval approval;

  @override
  Widget build(BuildContext context) => switch (approval.status) {
    ApprovalStatus.pending => const Tag(
      'Menunggu keputusanmu',
      icon: Icons.hourglass_top_rounded,
      tone: TagTone.wait,
    ),
    ApprovalStatus.approved when !approval.isDelivered => const Tag(
      'Disetujui, belum terkirim',
      icon: Icons.schedule_rounded,
    ),
    ApprovalStatus.approved => Tag(
      approval.isDemo ? 'Disetujui, simulasi' : 'Terkirim',
      icon: Icons.check_rounded,
      tone: TagTone.good,
    ),
    ApprovalStatus.rejected => const Tag(
      'Ditolak',
      icon: Icons.close_rounded,
      tone: TagTone.bad,
    ),
    ApprovalStatus.superseded => const Tag(
      'Batal, isinya diubah',
      icon: Icons.edit_rounded,
    ),
  };
}
