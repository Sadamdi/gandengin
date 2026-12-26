import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'art.dart';
import 'mascot.dart';

/// Kios tempat Kait bekerja, dengan matahari atau bulan sesuai jam di HP.
class KiosScene extends StatelessWidget {
  const KiosScene({required this.mood, required this.height, super.key});

  final Mood mood;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final kiosWidth = (height * _ratio).clamp(0, box.maxWidth * 0.86);
          final mascot = height * 0.52;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: box.maxWidth * 0.05,
                top: height * 0.06,
                child: _Sky(night: hour < 5 || hour >= 18, size: height * 0.2),
              ),
              Positioned(
                right: -box.maxWidth * 0.03,
                bottom: 0,
                child: ArtImage(Art.kios, width: kiosWidth.toDouble()),
              ),
              Positioned(
                left: (box.maxWidth - kiosWidth) * 0.55,
                // Bayangannya jatuh di trotoar kios.
                bottom: -height * 0.03,
                child: Mascot(
                  mood: mood,
                  size: mascot,
                  onBoard: true,
                  playful: true,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static const _ratio = 1140 / 1047;
}

/// Naik ke tempatnya sekali saat halaman dibuka.
class _Sky extends StatelessWidget {
  const _Sky({required this.night, required this.size});

  final bool night;
  final double size;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: context.stillMotion ? 1 : 0, end: 1),
    duration: context.stillMotion
        ? Duration.zero
        : const Duration(milliseconds: 900),
    curve: Motion.curve,
    builder: (context, t, child) => Transform.translate(
      offset: Offset(0, size * 1.4 * (1 - t)),
      child: Opacity(opacity: t, child: child),
    ),
    child: CustomPaint(
      size: Size.square(size),
      painter: _SkyPainter(night: night),
    ),
  );
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter({required this.night});

  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero), radius = size.width / 2;
    final disc = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    // Sisi terang di kiri atas, sama dengan cahaya di ilustrasinya.
    final lit = Path()
      ..addOval(
        Rect.fromCircle(
          center: center - Offset(radius * 0.22, radius * 0.22),
          radius: radius,
        ),
      );
    if (night) {
      canvas.drawPath(
        Path.combine(PathOperation.difference, disc, lit),
        Paint()..color = const Color(0xFFFFF3CF),
      );
    } else {
      canvas
        ..drawPath(disc, Paint()..color = const Color(0xFFC79A3A))
        ..drawPath(
          Path.combine(PathOperation.intersect, disc, lit),
          Paint()..color = const Color(0xFFF0B63F),
        );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.night != night;
}
