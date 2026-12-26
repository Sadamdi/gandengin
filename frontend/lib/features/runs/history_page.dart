import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/state_view.dart';
import 'data/run.dart';
import 'run_tile.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Riwayat agent')),
    body: LiveQuery<List<Run>>(
      placeholder: Skeleton.cards(height: 56),
      load: (services) => services.runs.list(),
      builder: (context, runs, query) {
        if (runs.isEmpty) {
          return const StateView(
            mood: Mood.ready,
            title: 'Belum ada tugas',
            message: 'Suruh agent mencari program dari Beranda. Semua langkahnya tercatat di sini.',
          );
        }
        return RefreshIndicator(
          onRefresh: query.refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: pagePadding(context),
            itemCount: runs.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  'Yang dikerjakan agent atas namamu, 50 tugas terakhir.',
                  style: context.text.bodyMedium,
                );
              }
              final run = runs[index - 1];
              final day = formatDay(run.createdAt);
              final isNewDay =
                  index == 1 || formatDay(runs[index - 2].createdAt) != day;
              return Appear(
                index: index - 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isNewDay)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Text(day, style: context.text.titleLarge),
                      ),
                    RunTile(run),
                  ],
                ),
              );
            },
          ),
        );
      },
    ),
  );
}
