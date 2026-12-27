import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Kartu yang digantung: berayun sebentar dari tepi atasnya lalu diam.
class Hang extends StatelessWidget {
  const Hang({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: context.stillMotion ? 1 : 0, end: 1),
    duration: context.stillMotion
        ? Duration.zero
        : const Duration(milliseconds: 1100),
    builder: (context, t, child) {
      final drop = Motion.curve.transform((t / 0.3).clamp(0, 1));
      return Opacity(
        opacity: drop,
        child: Transform.translate(
          offset: Offset(0, -18 * (1 - drop)),
          child: Transform.rotate(
            angle: 0.045 * cos(t * 5 * pi) * pow(1 - t, 2),
            alignment: Alignment.topCenter,
            child: child,
          ),
        ),
      );
    },
    child: child,
  );
}

/// Membesar sedikit lewat ukurannya lalu kembali, sekali setiap kali muncul.
class Pop extends StatelessWidget {
  const Pop({required this.child, this.from = 0.7, super.key});

  final Widget child;
  final double from;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: context.stillMotion ? 1 : from, end: 1),
    duration: context.stillMotion
        ? Duration.zero
        : const Duration(milliseconds: 320),
    curve: Curves.easeOutBack,
    builder: (context, scale, child) =>
        Transform.scale(scale: scale, child: child),
    child: child,
  );
}

/// Isi tab masuk dari arah tab yang dipilih. Semua tab tetap hidup supaya
/// posisi gulirnya tidak hilang.
class TabPanes extends StatefulWidget {
  const TabPanes({required this.index, required this.children, super.key});

  final int index;
  final List<Widget> children;

  @override
  State<TabPanes> createState() => _TabPanesState();
}

class _TabPanesState extends State<TabPanes>
    with SingleTickerProviderStateMixin {
  late final _enter = AnimationController(
    vsync: this,
    duration: Motion.standard,
    value: 1,
  );
  late final _curve = CurvedAnimation(parent: _enter, curve: Motion.curve);
  double _side = 1;

  @override
  void didUpdateWidget(TabPanes old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index || context.stillMotion) return;
    _side = widget.index > old.index ? 1 : -1;
    _enter.forward(from: 0);
  }

  @override
  void dispose() {
    _curve.dispose();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Transform.translate(
        offset: Offset(36 * _side * (1 - _curve.value), 0),
        child: child,
      ),
      child: IndexedStack(
        index: widget.index,
        sizing: StackFit.expand,
        children: [
          for (final (index, child) in widget.children.indexed)
            TickerMode(enabled: index == widget.index, child: child),
        ],
      ),
    ),
  );
}

/// Berganti isi dengan memudar di tempat. Isi baru yang menentukan ukurannya.
class Swap extends StatelessWidget {
  const Swap({
    required this.child,
    this.alignment = Alignment.topCenter,
    this.duration = Motion.standard,
    this.covers = false,
    super.key,
  });

  /// Beri key yang berbeda untuk isi yang berbeda.
  final Widget child;
  final AlignmentGeometry alignment;
  final Duration duration;

  /// Isi baru punya latar sendiri dan menutup yang lama. Yang lama tidak ikut
  /// memudar, jadi warna yang sama di keduanya tidak sempat pucat.
  final bool covers;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: context.stillMotion ? Duration.zero : duration,
    switchInCurve: Motion.curve,
    switchOutCurve: covers ? const Threshold(0) : Motion.curve.flipped,
    layoutBuilder: (current, previous) => Stack(
      alignment: alignment,
      fit: StackFit.passthrough,
      children: [
        // Bungkusnya sama untuk isi lama dan baru, jadi keadaan isi lama tidak
        // hilang saat ia berpindah ke belakang.
        for (final old in previous)
          Positioned.fill(
            key: old.key,
            child: IgnorePointer(child: old),
          ),
        if (current != null)
          Positioned(
            key: current.key,
            child: IgnorePointer(ignoring: false, child: current),
          ),
      ],
    ),
    child: child,
  );
}

/// Garis yang menyapu [child] dari atas ke bawah selama server memeriksanya.
class ScanSweep extends StatefulWidget {
  const ScanSweep({required this.active, required this.child, super.key});

  final bool active;
  final Widget child;

  @override
  State<ScanSweep> createState() => _ScanSweepState();
}

class _ScanSweepState extends State<ScanSweep>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didUpdateWidget(ScanSweep old) {
    super.didUpdateWidget(old);
    if (old.active == widget.active || context.stillMotion) return;
    widget.active ? _sweep.repeat() : _sweep.reset();
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _SweepPainter(_sweep, context.colors.primary),
    child: widget.child,
  );
}

class _SweepPainter extends CustomPainter {
  _SweepPainter(this.sweep, this.color) : super(repaint: sweep);

  static const _tail = 120.0;

  final Animation<double> sweep;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (sweep.value == 0) return;
    final y = (size.height + _tail) * Curves.easeInOut.transform(sweep.value);
    final glow = Rect.fromLTWH(0, y - _tail, size.width, _tail);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(
        glow,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0), color.withValues(alpha: 0.2)],
          ).createShader(glow),
      )
      ..drawRect(
        Rect.fromLTWH(0, y - 3, size.width, 3),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_SweepPainter old) => old.color != color;
}
