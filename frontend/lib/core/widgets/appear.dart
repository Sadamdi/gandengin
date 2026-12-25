import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Isi masuk berurutan dari atas supaya mata tahu harus mulai dari mana.
/// Hanya enam yang pertama. Sisanya langsung tampil.
class Appear extends StatefulWidget {
  const Appear({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  static const _gap = Duration(milliseconds: 40);

  late final _delay = _gap * widget.index;
  late final _controller = AnimationController(
    vsync: this,
    duration: _delay + Motion.standard,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _delay.inMilliseconds / (_delay + Motion.standard).inMilliseconds,
      1,
      curve: Motion.curve,
    ),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (context.stillMotion || widget.index > 5) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(_curve),
      child: widget.child,
    ),
  );
}
