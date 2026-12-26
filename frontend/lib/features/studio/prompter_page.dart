import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/live_query.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/pieces.dart';
import '../../core/widgets/status_bar.dart';
import 'data/script.dart';
import 'recorder.dart';

/// Naskah berjalan selama merekam. Lajunya mengikuti lama video yang dipilih,
/// dan bisa digeser dengan jari kapan saja. Kameranya boleh dinyalakan, jadi
/// naskah dibaca sambil direkam.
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
  static const _record = Color(0xFFD23B2F);
  static const _speeds = [0.75, 1.0, 1.25, 1.5];

  final _scroll = ScrollController();
  late final Ticker _ticker = createTicker(_advance);
  Duration _last = Duration.zero;
  final _recorder = Recorder();
  bool _opening = false, _saving = false;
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
    _recorder.addListener(_cameraChanged);
  }

  @override
  void dispose() {
    _keepAwake(false);
    _countdown.dispose();
    _recorder.dispose();
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Kamera yang diambil sistem menghentikan naskahnya juga.
  void _cameraChanged() {
    if (!mounted) return;
    if (!_recorder.isOpen && _ticker.isActive) _ticker.stop();
    setState(() {});
  }

  Future<void> _toggleCamera() async {
    if (_opening || _saving) return;
    setState(() => _opening = true);
    try {
      _recorder.isOpen ? await _recorder.close() : await _recorder.open();
      if (mounted && _recorder.isOpen) _scroll.jumpTo(0);
    } on RecorderProblem catch (problem) {
      if (mounted) showMessage(context, problem.message);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _switchCamera() async {
    try {
      await _recorder.switchCamera();
    } on RecorderProblem catch (problem) {
      if (mounted) showMessage(context, problem.message);
    }
  }

  /// Berhenti membaca, menyimpan videonya, lalu memberi tahu letaknya.
  Future<void> _finishRecording() async {
    if (_saving || !_recorder.isRecording) return;
    if (_ticker.isActive) _ticker.stop();
    setState(() => _saving = true);
    try {
      await _recorder.save();
      if (!mounted) return;
      _scroll.jumpTo(0);
      await showSheet<void>(context, (_) => const _SavedSheet());
    } on RecorderProblem catch (problem) {
      if (mounted) showMessage(context, problem.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
      // Sisakan sebentar supaya kata terakhir tidak terpotong.
      if (_recorder.isRecording) {
        Timer(const Duration(milliseconds: 1200), () {
          if (mounted) _finishRecording();
        });
      }
    } else {
      _scroll.jumpTo(next);
    }
  }

  void _pause() => setState(_ticker.stop);

  void _toggle() {
    if (_saving) return;
    if (_recorder.isRecording) {
      _finishRecording();
      return;
    }
    if (_ticker.isActive) return _pause();
    if (_countdown.isAnimating) return setState(_countdown.reset);
    if (_scroll.offset >= _scroll.position.maxScrollExtent) _scroll.jumpTo(0);
    // Melanjutkan dari tengah tidak perlu menunggu.
    if (_scroll.offset > 0 && !_recorder.isOpen) {
      _start();
      return;
    }
    setState(() {
      _countdown.forward(from: 0);
    });
  }

  Future<void> _start() async {
    if (_recorder.isOpen) {
      try {
        await _recorder.record();
      } on RecorderProblem catch (problem) {
        if (mounted) showMessage(context, problem.message);
        return;
      }
      if (!mounted) return;
    }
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
    final filming = _recorder.isOpen;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (filming) _Viewfinder(_recorder.camera!),
        _controls(context, size, counting, playing, filming),
      ],
    );
  }

  Widget _controls(
    BuildContext context,
    Size size,
    bool counting,
    bool playing,
    bool filming,
  ) {
    final recording = _recorder.isRecording;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  tooltip: 'Tutup naskah',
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
                if (_recorder.canSwitch && !playing)
                  IconButton(
                    onPressed: _switchCamera,
                    tooltip: 'Ganti kamera',
                    color: _cream,
                    icon: const Icon(Icons.cameraswitch_rounded),
                  ),
                if (recording)
                  const _RecordingLight()
                else
                  IconButton(
                    onPressed: playing || _opening ? null : _toggleCamera,
                    tooltip: filming ? 'Matikan kamera' : 'Nyalakan kamera',
                    color: _cream,
                    disabledColor: _cream.withValues(alpha: 0.4),
                    icon: Icon(
                      filming
                          ? Icons.videocam_off_rounded
                          : Icons.videocam_rounded,
                    ),
                  ),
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
                        size.height * (filming ? 0.06 : 0.16),
                        24,
                        size.height * (filming ? 0.7 : 0.5),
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
                                // Lebih kecil saat merekam supaya mata tidak
                                // jauh dari kamera.
                                fontSize: filming ? 27 : 34,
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
                      : recording
                      ? 'Selesai merekam'
                      : filming
                      ? 'Mulai merekam'
                      : playing
                      ? 'Jeda'
                      : 'Jalankan naskah',
                  iconSize: 32,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(64, 64),
                    backgroundColor: filming ? _record : AppColors.mint,
                    foregroundColor: filming
                        ? Colors.white
                        : const Color(0xFF06281B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: Icon(
                    counting
                        ? Icons.close_rounded
                        : recording
                        ? Icons.stop_rounded
                        : filming
                        ? Icons.fiber_manual_record_rounded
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
                        _saving
                            ? 'Menyimpan video'
                            : 'Pas ${(widget.script.durationSeconds / _speed).round()} detik',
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

/// Gambar kamera memenuhi layar, dengan atas dan bawah digelapkan supaya
/// naskah dan tombolnya tetap terbaca.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder(this.camera);

  final CameraController camera;

  @override
  Widget build(BuildContext context) {
    final size = camera.value.previewSize;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              // Ukuran dari kamera selalu mendatar.
              width: size?.height ?? 1080,
              height: size?.width ?? 1920,
              child: CameraPreview(camera),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xD907100C),
                Color(0x8007100C),
                Color(0x0007100C),
                Color(0x0007100C),
                Color(0xCC07100C),
              ],
              stops: [0, 0.32, 0.5, 0.74, 0.92],
            ),
          ),
        ),
      ],
    );
  }
}

/// Tanda bahwa kamera sedang menyimpan gambar dan suara.
class _RecordingLight extends StatelessWidget {
  const _RecordingLight();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        spacing: 6,
        children: [
          const Icon(
            Icons.fiber_manual_record_rounded,
            size: 14,
            color: Color(0xFFFF6B5E),
          ),
          Text(
            'Merekam',
            style: context.text.titleSmall!.copyWith(
              color: const Color(0xFFFFF6E9),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SavedSheet extends StatelessWidget {
  const _SavedSheet();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Center(child: Mascot(mood: Mood.done, size: 120, playful: true)),
      const SizedBox(height: 8),
      Text(
        'Video tersimpan',
        textAlign: TextAlign.center,
        style: context.text.titleLarge,
      ),
      const SizedBox(height: 4),
      Text(
        'Ada di galeri, album ${Recorder.album}. Videonya tidak diunggah ke mana pun.',
        textAlign: TextAlign.center,
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: 18),
      FilledButton(onPressed: Gal.open, child: const Text('Lihat di galeri')),
      const SizedBox(height: 10),
      OutlinedButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Rekam lagi'),
      ),
    ],
  );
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
