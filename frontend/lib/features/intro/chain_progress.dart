import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Kemajuan perkenalan sebagai rantai. Mata rantai terisi mengikuti jari.
class ChainProgress extends StatelessWidget {
  const ChainProgress({
    required this.pages,
    required this.count,
    required this.current,
    super.key,
  });

  final PageController pages;
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: 'Bagian ${current + 1} dari $count',
      child: AnimatedBuilder(
        animation: pages,
        builder: (context, _) => CustomPaint(
          size: Size(28 + (count - 1) * 24, 28),
          painter: _ChainPainter(
            page: pages.hasClients && pages.position.hasContentDimensions
                ? pages.page!
                : current.toDouble(),
            count: count,
            joined: c.primary,
            empty: c.line,
          ),
        ),
      ),
    );
  }
}

class _ChainPainter extends CustomPainter {
  const _ChainPainter({
    required this.page,
    required this.count,
    required this.joined,
    required this.empty,
  });

  final double page;
  final int count;
  final Color joined, empty;

  @override
  void paint(Canvas canvas, Size size) {
    // Yang belum tercapai digambar dulu, supaya yang tersambung ada di depan.
    for (var i = count - 1; i >= 0; i--) {
      final reached = (page - i + 1).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(14 + i * 24, size.height / 2),
        8 + 2 * (1 - (page - i).abs().clamp(0.0, 1.0)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.5
          ..color = Color.lerp(empty, joined, reached)!,
      );
    }
  }

  @override
  bool shouldRepaint(_ChainPainter old) =>
      old.page != page || old.joined != joined || old.empty != empty;
}
