import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/state_view.dart';
import '../../core/widgets/step_chain.dart';
import '../discover/program_card.dart';
import 'data/run.dart';

/// Tugas agent yang sedang berjalan atau sudah selesai, beserta langkahnya.
class RunPage extends StatefulWidget {
  const RunPage({required this.id, super.key});

  final String id;

  @override
  State<RunPage> createState() => _RunPageState();
}

class _RunPageState extends State<RunPage> {
  static const _interval = Duration(milliseconds: 1500);

  late final AppServices _services;
  Timer? _timer;
  Run? _run;
  Object? _error;

  bool _reconnecting = false;

  @override
  void initState() {
    super.initState();
    _services = AppScope.of(context);
    _poll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    try {
      final run = await _services.runs.get(widget.id);
      if (!mounted) return;
      setState(() {
        _run = run;
        _error = null;
        _reconnecting = false;
      });
      if (run.isRunning) {
        _timer = Timer(_interval, _poll);
      } else {
        _services.changes.announce();
        _openDocument(run);
      }
    } catch (error) {
      if (!mounted) return;
      // Tugasnya tetap jalan di server, jadi sambungan putus sebentar tidak masalah.
      final offline =
          error is ApiException &&
          {'NETWORK', 'TIMEOUT', 'BAD_RESPONSE'}.contains(error.code);
      if (_run != null && offline) {
        setState(() => _reconnecting = true);
        _timer = Timer(_interval * 2, _poll);
      } else {
        setState(() => _error = error);
      }
    }
  }

  /// Proposal dan naskah punya layar sendiri. Jedanya memberi waktu mata rantai
  /// terakhir terlihat selesai.
  void _openDocument(Run run) {
    if (run.documentId == null) return;
    _timer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) context.pushReplacement(run.path);
    });
  }

  @override
  Widget build(BuildContext context) {
    final run = _run;
    final finding = run?.kind == RunKind.findPrograms;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          run != null && !run.isRunning && finding
              ? 'Hasil pencarian'
              : 'Tugas agent',
        ),
      ),
      body: Swap(
        child: switch ((run, _error)) {
          (_, final error?) => StateView.error(error, () {
            setState(() => _error = null);
            _poll();
          }),
          (null, _) => const LoadingView(),
          (final run?, _) when run.isRunning || run.recommendations.isEmpty =>
            ListView(
              key: const ValueKey('langkah'),
              padding: pagePadding(context),
              children: _progress(run),
            ),
          (final run?, _) => ListView(
            key: const ValueKey('hasil'),
            padding: pagePadding(context),
            children: _results(run),
          ),
        },
      ),
      bottomNavigationBar: run?.isRunning ?? false
          ? BottomActions(
              children: [
                OutlinedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Tinggalkan, kerjakan di belakang'),
                ),
              ],
            )
          : null,
    );
  }

  List<Widget> _progress(Run run) {
    final (mood, note) = switch (run.status) {
      RunStatus.running => (
        Mood.working,
        _reconnecting
            ? 'Sambungan putus. Agent tetap bekerja, kami coba lagi.'
            : 'Biasanya selesai dalam 15 detik',
      ),
      RunStatus.failed => (
        Mood.confused,
        run.errorMessage ?? 'Tugas berhenti sebelum selesai.',
      ),
      RunStatus.succeeded when run.kind == RunKind.findPrograms => (
        Mood.confused,
        'Tidak ada program yang cocok. Coba kata yang lebih umum, misalnya kategori produknya.',
      ),
      RunStatus.succeeded => (Mood.done, 'Selesai, membuka hasilnya'),
    };
    return [
      Center(child: Mascot(mood: mood, size: 168)),
      const SizedBox(height: 4),
      Text(
        run.title,
        textAlign: TextAlign.center,
        style: context.text.headlineMedium,
      ),
      const SizedBox(height: 4),
      Semantics(
        liveRegion: true,
        child: Text(
          note,
          textAlign: TextAlign.center,
          style: context.text.bodyLarge!.copyWith(color: context.colors.muted),
        ),
      ),
      const SizedBox(height: 24),
      StepChain(steps: _chain(run)),
      if (run.status == RunStatus.failed) ...[
        const SizedBox(height: 24),
        BusyButton(
          label: 'Kembali dan ulangi',
          icon: Icons.refresh_rounded,
          onPressed: () async => context.pop(),
        ),
      ] else if (run.status == RunStatus.succeeded &&
          run.documentId == null) ...[
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.pop(),
          child: const Text('Coba kata lain'),
        ),
      ],
    ];
  }

  /// Server menambah langkah saat dikerjakan, jadi selalu ada satu mata rantai
  /// kosong selama tugas berjalan.
  List<ChainStep> _chain(Run run) => [
    for (final step in run.steps)
      ChainStep(
        title: step.title,
        tool: step.tool,
        detail:
            step.summary ??
            switch (step.status) {
              'running' => 'Sedang berjalan',
              'failed' => 'Berhenti di sini',
              _ => null,
            },
        state: switch (step.status) {
          'succeeded' => LinkState.done,
          'failed' => LinkState.failed,
          'running' => run.isRunning ? LinkState.active : LinkState.failed,
          _ => LinkState.idle,
        },
      ),
    if (run.isRunning)
      ChainStep(
        title: run.steps.any((step) => step.status == 'running')
            ? 'Langkah berikutnya'
            : 'Agent sedang memilih langkah',
        state: run.steps.any((step) => step.status == 'running')
            ? LinkState.idle
            : LinkState.active,
      ),
  ];

  List<Widget> _results(Run run) => [
    Row(
      children: [
        const Mascot(mood: Mood.done, size: 92),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${run.recommendations.length} program cocok',
                style: context.text.titleLarge,
              ),
              Text(run.title, style: context.text.bodyMedium),
            ],
          ),
        ),
      ],
    ),
    const SizedBox(height: 14),
    for (final (index, item) in run.recommendations.indexed)
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Appear(
          index: index,
          child: index == 0
              ? TopProgramCard(item.program, reason: item.reason)
              : ProgramCard(item.program, reason: item.reason),
        ),
      ),
    Card(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            'Lihat ${run.steps.length} langkah agent',
            style: context.text.titleMedium,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          children: [StepChain(steps: _chain(run))],
        ),
      ),
    ),
  ];
}
