import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_view.dart';
import 'data/proposal.dart';

class ProposalsPage extends StatelessWidget {
  const ProposalsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Proposal')),
    body: LiveQuery<List<Proposal>>(
      placeholder: Skeleton.cards(height: 96),
      load: (services) => services.proposals.list(),
      builder: (context, proposals, query) {
        if (proposals.isEmpty) {
          return StateView(
            mood: Mood.ready,
            title: 'Belum ada proposal',
            message: 'Buat proposal dari detail program yang kamu pilih.',
          );
        }
        return RefreshIndicator(
          onRefresh: query.refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: pagePadding(context),
            itemCount: proposals.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _ProposalTile(proposals[index]),
          ),
        );
      },
    ),
  );
}

class _ProposalTile extends StatelessWidget {
  const _ProposalTile(this.proposal);

  final Proposal proposal;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: () => context.push('/proposal/${proposal.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(proposal.programName, style: context.text.titleLarge),
                  const SizedBox(height: 4),
                  Text(proposal.subject, style: context.text.bodyMedium),
                  if (proposal.recipientEmail case final email?) ...[
                    const SizedBox(height: 4),
                    Text(email, style: context.text.bodySmall),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Tag(
              proposal.status.label,
              tone: switch (proposal.status) {
                ProposalStatus.sent => TagTone.good,
                ProposalStatus.rejected || ProposalStatus.failed => TagTone.bad,
                ProposalStatus.awaitingApproval => TagTone.wait,
                ProposalStatus.draft => TagTone.neutral,
              },
            ),
          ],
        ),
      ),
    ),
  );
}
