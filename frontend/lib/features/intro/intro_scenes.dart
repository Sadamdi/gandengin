import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/burst.dart';
import '../../core/widgets/hook_slider.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/step_chain.dart';

/// Satu bagian perkenalan: gambar di papan, penjelasan di bawahnya.
class _Scene extends StatelessWidget {
  const _Scene({
    required this.boardHeight,
    required this.art,
    required this.title,
    required this.message,
  });

  final double boardHeight;
  final Widget art;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: boardHeight,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 44, 20, 16),
              // Di layar pendek gambarnya mengecil, bukan terpotong.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(width: 340, child: art),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.headlineMedium),
              const SizedBox(height: 8),
              Swap(
                alignment: Alignment.topLeft,
                child: Text(
                  message,
                  key: ValueKey(message),
                  style: context.text.bodyLarge!.copyWith(
                    color: context.colors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Memutar beberapa langkah berurutan, mulai saat bagiannya terlihat, lalu
/// berhenti di langkah terakhir.
class _Steps extends StatefulWidget {
  const _Steps({
    required this.active,
    required this.last,
    required this.interval,
    required this.builder,
  });

  final bool active;
  final int last;
  final Duration interval;
  final Widget Function(BuildContext context, int step) builder;

  @override
  State<_Steps> createState() => _StepsState();
}

class _StepsState extends State<_Steps> {
  Timer? _timer;
  int _step = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer == null) _play();
  }

  @override
  void didUpdateWidget(_Steps old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _play();
  }

  void _play() {
    _timer?.cancel();
    if (context.stillMotion) {
      _step = widget.last;
      return;
    }
    if (!widget.active) return;
    _step = 0;
    _timer = Timer.periodic(widget.interval, (timer) {
      if (_step >= widget.last) return timer.cancel();
      setState(() => _step++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _step);
}

class SearchScene extends StatelessWidget {
  const SearchScene({
    required this.boardHeight,
    required this.active,
    super.key,
  });

  final double boardHeight;
  final bool active;

  static const _titles = [
    'Mencari program yang cocok',
    'Membaca komisi dan aturannya',
    'Memilih, lengkap dengan alasan',
  ];

  @override
  Widget build(BuildContext context) => _Scene(
    boardHeight: boardHeight,
    title: 'Agent yang mencari programnya',
    message: 'Sebut produk yang mau kamu promosikan. Tiap langkahnya bisa kamu lihat.',
    art: _Steps(
      active: active,
      last: _titles.length,
      interval: const Duration(milliseconds: 1100),
      builder: (context, step) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Mascot(
            mood: step == _titles.length ? Mood.done : Mood.working,
            size: 180,
            onBoard: true,
            playful: true,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: StepChain(
                steps: [
                  for (final (index, title) in _titles.indexed)
                    ChainStep(
                      title: title,
                      state: index < step
                          ? LinkState.done
                          : index == step
                          ? LinkState.active
                          : LinkState.idle,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class DecideScene extends StatefulWidget {
  const DecideScene({
    required this.boardHeight,
    required this.active,
    super.key,
  });

  final double boardHeight;
  final bool active;

  @override
  State<DecideScene> createState() => _DecideSceneState();
}

class _DecideSceneState extends State<DecideScene>
    with AutomaticKeepAliveClientMixin {
  bool _joined = false;

  @override
  bool get wantKeepAlive => _joined;

  Future<bool> _join() async {
    setState(() => _joined = true);
    updateKeepAlive();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final mascot = Mascot(
      mood: _joined ? Mood.done : Mood.waiting,
      size: 180,
      onBoard: true,
      playful: true,
    );
    return _Scene(
      boardHeight: widget.boardHeight,
      title: 'Kamu yang memutuskan',
      message: _joined
          ? 'Begitu caranya. Kaitnya milikmu, jadi keputusannya juga.'
          : 'Email baru keluar setelah kamu setuju. Coba geser kaitnya ke cincin.',
      art: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_joined) Burst(onBoard: true, child: mascot) else mascot,
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Tawaran kerja sama', style: context.text.titleLarge),
                  Text(
                    'Contoh email untuk brand',
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  HookSlider(
                    label: 'Geser untuk setuju',
                    onLatched: _join,
                    onTapInstead: _join,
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

class ScriptScene extends StatelessWidget {
  const ScriptScene({
    required this.boardHeight,
    required this.active,
    super.key,
  });

  final double boardHeight;
  final bool active;

  @override
  Widget build(BuildContext context) => _Scene(
    boardHeight: boardHeight,
    title: 'Naskah diperiksa sebelum direkam',
    message: 'Kalimat yang berisiko melanggar ditandai. Setelah beres, baca naskahnya sambil direkam.',
    art: _Steps(
      active: active,
      last: 3,
      interval: const Duration(milliseconds: 1500),
      builder: (context, step) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Mascot(
            mood: switch (step) {
              < 2 => Mood.working,
              2 => Mood.confused,
              _ => Mood.done,
            },
            size: 180,
            onBoard: true,
            playful: true,
          ),
          Card(
            child: ScanSweep(
              active: step == 1,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: SizedBox(
                  width: double.infinity,
                  height: 132,
                  child: Swap(
                    alignment: Alignment.topLeft,
                    child: _Line(key: ValueKey(step.clamp(1, 3)), step: step),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Kalimat contoh sebelum diperiksa, saat ditandai, dan setelah diperbaiki.
class _Line extends StatelessWidget {
  const _Line({required this.step, super.key});

  final int step;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final body = context.text.titleMedium;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 296,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pembuka', style: context.text.titleLarge),
            const SizedBox(height: 6),
            if (step < 3)
              Text.rich(
                TextSpan(
                  text: 'Wajan ini ',
                  children: [
                    TextSpan(
                      text: 'dijamin awet selamanya',
                      style: step == 2
                          ? TextStyle(
                              color: c.danger,
                              backgroundColor: c.dangerSoft,
                            )
                          : null,
                    ),
                    const TextSpan(text: ', beli sekarang.'),
                  ],
                ),
                style: body,
              )
            else
              Text(
                'Wajan ini kupakai tiap hari buat masak di kos.',
                style: body,
              ),
            const SizedBox(height: 12),
            if (step >= 2)
              Pop(
                child: step == 2
                    ? const Tag(
                        'Klaim berlebihan',
                        icon: Icons.gavel_rounded,
                        tone: TagTone.bad,
                      )
                    : const Tag(
                        'Tidak ada temuan',
                        icon: Icons.check_rounded,
                        tone: TagTone.good,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
