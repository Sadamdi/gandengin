import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/kios_scene.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/status_bar.dart';
import '../account/avatar.dart';
import '../approvals/data/approval.dart';
import '../approvals/waiting_card.dart';
import '../commissions/commission_banner.dart';
import '../commissions/data/commission.dart';
import '../runs/data/run.dart';
import '../runs/run_tile.dart';
import '../runs/start_run.dart';

typedef _HomeData = ({
  List<Approval> waiting,
  List<Run> runs,
  CommissionSummary? commissions,
});

/// Menjawab dua hal: ada yang harus kuputuskan, dan mau promosi apa hari ini.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<_HomeData> _load(AppServices services) async {
    final (waiting, runs, commissions) = await (
      services.approvals.pending(),
      services.runs.list(),
      _commissions(services),
    ).wait;
    return (waiting: waiting, runs: runs, commissions: commissions);
  }

  /// Catatan komisi hanya pelengkap di sini, jadi galatnya tidak menutup Beranda.
  Future<CommissionSummary?> _commissions(AppServices services) async {
    try {
      return await services.commissions.summary();
    } on Exception {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => LiveQuery<_HomeData>(
    load: _load,
    placeholder: const _HomeSkeleton(),
    builder: (context, data, query) => RefreshIndicator(
      onRefresh: query.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.zero,
        children: [
          _Board(waiting: data.waiting, runs: data.runs),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Mau promosi apa hari ini?',
                  style: context.text.titleLarge,
                ),
                const SizedBox(height: 12),
                const SearchTask(),
                if (data.commissions case final summary?) ...[
                  const SizedBox(height: 36),
                  CommissionBanner(summary),
                ],
                const SizedBox(height: 32),
                _Recent(data.runs),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Board extends StatelessWidget {
  const _Board({required this.waiting, required this.runs});

  final List<Approval> waiting;
  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final running = runs.where((run) => run.isRunning).length;
    final (mood, sentence) = switch ((waiting.length, running)) {
      (1, _) => (Mood.waiting, 'Satu email menunggu izinmu'),
      (final count, _) when count > 1 => (
        Mood.waiting,
        '$count email menunggu izinmu',
      ),
      (_, final count) when count > 0 => (
        Mood.working,
        'Agent sedang bekerja untukmu',
      ),
      _ when runs.isEmpty => (Mood.ready, 'Kiosmu siap. Mulai dari mana?'),
      _ => (Mood.ready, 'Tidak ada yang menunggumu'),
    };
    final tall = MediaQuery.sizeOf(context).height;
    return Stack(
      children: [
        // Kartu keputusan menggantung keluar dari papan.
        Positioned.fill(
          bottom: waiting.isEmpty ? 0 : 40,
          child: StatusBarStyle(
            onDark: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.board,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    BrandMark(size: 38, ring: c.onBoard, background: c.board),
                    const Spacer(),
                    IconButton(
                      onPressed: () => context.push('/riwayat'),
                      tooltip: 'Riwayat agent',
                      color: c.onBoard,
                      icon: const Icon(Icons.history_rounded),
                    ),
                    const SizedBox(width: 4),
                    const AccountButton(),
                  ],
                ),
                const SizedBox(height: 10),
                Swap(
                  alignment: Alignment.topLeft,
                  child: Text(
                    sentence,
                    key: ValueKey(sentence),
                    style: context.text.headlineMedium!.copyWith(
                      color: c.onBoard,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                KiosScene(
                  mood: mood,
                  height: waiting.isEmpty
                      ? (tall * 0.27).clamp(150, 240)
                      : (tall * 0.19).clamp(120, 170),
                ),
                if (waiting.isNotEmpty) ...[
                  Hang(
                    key: ValueKey(waiting.first.id),
                    child: WaitingCard(waiting.first),
                  ),
                  if (waiting.length > 1)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go('/persetujuan'),
                        child: Text('Lihat ${waiting.length - 1} lainnya'),
                      ),
                    ),
                ] else
                  const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent(this.runs);

  final List<Run> runs;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text('Terakhir dikerjakan', style: context.text.titleLarge),
          ),
          if (runs.length > 3)
            TextButton(
              onPressed: () => context.push('/riwayat'),
              child: const Text('Semua'),
            ),
        ],
      ),
      if (runs.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Belum ada. Tugas pertama biasanya selesai dalam 15 detik, dan tiap langkahnya bisa kamu lihat.',
            style: context.text.bodyMedium,
          ),
        ),
      for (final (index, run) in runs.take(3).indexed)
        Appear(index: index, child: RunTile(run)),
    ],
  );
}

/// Papan hijau tetap ada selama memuat, jadi Beranda tidak berkedip.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatusBarStyle(
          onDark: true,
          child: Container(
            height:
                MediaQuery.paddingOf(context).top +
                126 +
                (MediaQuery.sizeOf(context).height * 0.27).clamp(150, 240),
            decoration: BoxDecoration(
              color: c.board,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
            ),
          ),
        ),
        const Expanded(
          child: Skeleton(
            child: SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20, 34, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone(height: 24, width: 230),
                  SizedBox(height: 14),
                  Bone(height: 56, radius: 14),
                  SizedBox(height: 40),
                  Bone(height: 24, width: 190),
                  SizedBox(height: 16),
                  Bone(height: 48, radius: 14),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
