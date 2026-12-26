import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/status_bar.dart';

/// Kait mengunci cincin, sekali, sambil sesi tersimpan diperiksa.
class SplashPage extends StatefulWidget {
  const SplashPage({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (context.stillMotion) _controller.duration = Duration.zero;
    _controller.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return StatusBarStyle(
      onDark: true,
      child: Scaffold(
        backgroundColor: c.board,
        body: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrandMark(
                  size: 132,
                  ring: c.onBoard,
                  background: c.board,
                  progress: _controller.value,
                ),
                const SizedBox(height: 18),
                Opacity(
                  opacity: ((_controller.value - 0.6) / 0.3).clamp(0, 1),
                  child: Text(
                    'Gandengin',
                    style: context.text.headlineMedium!.copyWith(
                      color: c.onBoard,
                      fontSize: 34,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
