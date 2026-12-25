import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Logo: cincin (agent) dan kait (pengguna) yang mengunci. Bentuknya sama dengan
/// design/sumber/gambar.py. [progress] 0 sampai 1 menggambar pertemuan keduanya.
class BrandMark extends StatelessWidget {
  const BrandMark({
    this.size = 40,
    this.ring,
    this.background,
    this.progress = 1,
    super.key,
  });

  final double size;
  final Color? ring;

  /// Warna di belakang logo, dipakai untuk celah di persilangan.
  final Color? background;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: 'Gandengin',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _BrandPainter(
          ring: ring ?? c.primary,
          hook: c.action,
          gap: background ?? c.background,
          progress: progress,
        ),
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  const _BrandPainter({
    required this.ring,
    required this.hook,
    required this.gap,
    required this.progress,
  });

  static const _center = Offset(46, 37);
  static const _radius = 23.0;
  static const _width = 11.0;
  static const _gapWidth = _width + 5.2;

  final Color ring, hook, gap;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 96);
    final circle = Rect.fromCircle(center: _center, radius: _radius);
    Paint stroke(Color color, double width, [StrokeCap cap = StrokeCap.butt]) =>
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color
          ..strokeWidth = width
          ..strokeCap = cap;

    final ringT = Curves.easeOutCubic.transform((progress / 0.5).clamp(0, 1));
    final hookT = Curves.easeOutBack.transform(
      ((progress - 0.35) / 0.65).clamp(0, 1),
    );
    canvas.drawArc(
      circle,
      -pi / 2,
      2 * pi * ringT,
      false,
      stroke(ring, _width),
    );
    if (progress <= 0.35) return;

    canvas.save();
    // Kait turun dari atas lalu berhenti sedikit lewat, seperti benda yang mengunci.
    canvas.translate(0, -70 * (1 - hookT));
    canvas.drawLine(
      const Offset(55, 8.5),
      const Offset(55, 37),
      stroke(gap, _gapWidth),
    );
    final path = Path()
      ..moveTo(55, 8.5)
      ..lineTo(55, 67)
      ..arcToPoint(const Offset(26, 67), radius: const Radius.circular(14.5));
    canvas.drawPath(path, stroke(hook, _width, StrokeCap.round));
    canvas.restore();

    if (hookT < 0.9) return;
    final cross = acos(9 / _radius);
    final start = cross - 0.95, sweep = 1.55;
    canvas.drawArc(circle, start, sweep, false, stroke(gap, _gapWidth));
    canvas.drawArc(
      circle,
      start - 0.06,
      sweep + 0.12,
      false,
      stroke(ring, _width),
    );
  }

  @override
  bool shouldRepaint(_BrandPainter old) =>
      old.progress != progress || old.ring != ring || old.gap != gap;
}
