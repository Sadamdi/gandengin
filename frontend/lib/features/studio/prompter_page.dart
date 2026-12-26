import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/status_bar.dart';
import 'data/script.dart';

/// Naskah berjalan selama merekam. Lajunya mengikuti lama video yang dipilih,
/// dan bisa digeser dengan jari kapan saja.
class PrompterPage extends StatelessWidget {
  const PrompterPage({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => StatusBarStyle(
    onDark: true,
    // Selalu gelap supaya layar tidak memantul di wajah atau produk.
    child: Theme(
      data: buildTheme(Brightness.dark)
          .copyWith(scaffoldBackgroundColor: const Color(0xFF07100C)),
      child: Scaffold(
        body: LiveQuery<Script>(
          load: (services) => services.scripts.get(id),
          builder: (context, script, _) => _Prompter(script),
        ),
      ),
    ),
  );
}

class _Prompter extends StatefulWidget {
  const _Prompter(this.script);

  final Script script;

  @override
  State<_Prompter> createState() => _PrompterState();
}

class _PrompterState extends State<_Prompter> with TickerProviderStateMixin {
  static const _cream = Color(0xFFFFF6E9);
  static const _speeds = [0.75, 1.0, 1.25, 1.5];

  final _scroll = ScrollController();
  late final Ticker _ticker = createTicker(_advance);
  Duration _last = Duration.zero;
  double _speed = 1;

  /// Tiga detik untuk menatap kamera sebelum naskah berjalan.
  late final _countdown =
      AnimationController(
        vsync: this,
        duration: const Duration(seconds: 3),
        // Hitungan ini fungsi, bukan hiasan, jadi tetap tiga detik.
        animationBehavior: AnimationBehavior.preserve,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _start();
      });

  @override
  void initState() {
    super.initState();
    _keepAwake(true);
    // Pesan dari halaman sebelumnya jangan menutupi naskah.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.of(context).clearSnackBars();
    });
    _scroll.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _keepAwake(false);
    _countdown.dispose();
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _keepAwake(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } on Exception {
      // Naskah tetap bisa dibaca walau layar bisa meredup.
    }
  }

  void _advance(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final position = _scroll.position;
    final perSecond = position.maxScrollExtent / widget.script.durationSeconds;
    final next = position.pixels + perSecond * _speed * seconds;
    if (next >= position.maxScrollExtent) {
      _scroll.jumpTo(position.maxScrollExtent);
      _pause();
    } else {
      _scroll.jumpTo(next);
    }
  }

  void _pause() => setState(_ticker.stop);

  void _toggle() {
    if (_ticker.isActive) return _pause();
    if (_countdown.isAnimating) return setState(_countdown.reset);
    if (_scroll.offset >= _scroll.position.maxScrollExtent) _scroll.jumpTo(0);
    // Melanjutkan dari tengah tidak perlu menunggu.
    if (_scroll.offset > 0) return _start();
    setState(() {
      _countdown.forward(from: 0);
    });
  }

  void _start() {
    _last = Duration.zero;
    setState(() {
      _ticker.start();
    });
  }

  void _changeSpeed() => setState(() {
    _speed = _speeds[(_speeds.indexOf(_speed) + 1) % _speeds.length];
  });

  double get _progress {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) return 0;
    final max = _scroll.position.maxScrollExtent;
    return max <= 0 ? 1 : (_scroll.offset / max).clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final counting = _countdown.isAnimating;
    final playing = _ticker.isActive || counting;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  tooltip: 'Tutup mode baca',
                  color: _cream,
                  icon: const Icon(Icons.close_rounded),
                ),
                Expanded(
                  child: Text(
                    widget.script.programName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium!.copyWith(color: _cream),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedOpacity(
                  opacity: counting ? 0.25 : 1,
                  duration: Motion.standard,
                  child: ShaderMask(
                    // Tepi atas dan bawah meredup supaya mata tetap di tengah.
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x33FFFFFF),
                        Colors.white,
                        Colors.white,
                        Color(0x55FFFFFF),
                      ],
                      stops: [0, 0.18, 0.5, 1],
                    ).createShader(rect),
                    child: ListView(
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(
                        24,
                        size.height * 0.16,
                        24,
                        size.height * 0.5,
                      ),
                      children: [
                        for (final scene in widget.script.scenes)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 36),
                            child: Text(
                              scene.narration,
                              style: context.text.headlineMedium!.copyWith(
                                color: _cream,
                                fontWeight: FontWeight.w700,
                                fontSize: 34,
                                height: 1.35,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (counting) _Countdown(_countdown),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Row(
              children: [
                IconButton.filled(
                  onPressed: _toggle,
                  tooltip: counting
                      ? 'Batalkan hitungan'
                      : playing
                      ? 'Jeda'
                      : 'Jalankan naskah',
                  iconSize: 32,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(64, 64),
                    backgroundColor: AppColors.mint,
                    foregroundColor: const Color(0xFF06281B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: Icon(
                    counting
                        ? Icons.close_rounded
                        : playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Pas ${(widget.script.durationSeconds / _speed).round()} detik',
                        style: context.text.titleSmall!.copyWith(color: _cream),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: _progress,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                        color: AppColors.mint,
                        backgroundColor: const Color(0xFF24332C),
                        semanticsLabel: 'Kemajuan naskah',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _changeSpeed,
                  style: TextButton.styleFrom(foregroundColor: _cream),
                  child: Text(
                    '${_speed.toString().replaceAll('.', ',')}x',
                    semanticsLabel: 'Kecepatan $_speed kali',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Angka 3, 2, 1 di dalam cincin yang habis bersama waktunya.
class _Countdown extends StatelessWidget {
  const _Countdown(this.progress);

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => Center(
    child: AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final left = 3 * (1 - progress.value);
        final number = left.ceil().clamp(1, 3);
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.square(
              dimension: 168,
              child: CircularProgressIndicator(
                value: left / 3,
                strokeWidth: 14,
                strokeCap: StrokeCap.round,
                color: AppColors.mint,
                backgroundColor: const Color(0xFF24332C),
              ),
            ),
            Semantics(
              liveRegion: true,
              child: Pop(
                key: ValueKey(number),
                child: Text(
                  '$number',
                  style: context.text.displaySmall!.copyWith(
                    color: const Color(0xFFFFF6E9),
                    fontSize: 84,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
