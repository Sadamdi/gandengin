import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/motion.dart';

/// Prangko di pojok surat. Capnya baru ada setelah pengguna memberi izin.
class Postage extends StatelessWidget {
  const Postage({this.cancelledOn, super.key});

  /// Tanggal izin diberikan. Null berarti belum.
  final DateTime? cancelledOn;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: SizedBox(
        width: 74,
        height: 66,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: 0,
              child: CustomPaint(
                size: const Size(52, 62),
                painter: _StampPainter(paper: c.primary, edge: c.primarySoft),
                child: SizedBox(
                  width: 52,
                  height: 62,
                  child: Center(
                    child: BrandMark(
                      size: 32,
                      ring: c.onPrimary,
                      background: c.primary,
                    ),
                  ),
                ),
              ),
            ),
            if (cancelledOn case final date?)
              Positioned(
                left: 0,
                bottom: -6,
                child: Pop(
                  from: 1.6,
                  child: Transform.rotate(angle: -0.22, child: _Postmark(date)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Postmark extends StatelessWidget {
  const _Postmark(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.ink;
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ink, width: 2),
        color: context.colors.surface.withValues(alpha: 0.82),
      ),
      child: Text(
        '${date.day}\n${shortMonth(date.month)}',
        textAlign: TextAlign.center,
        textScaler: TextScaler.noScaling,
        style: context.text.labelMedium!.copyWith(color: ink, height: 1.1),
      ),
    );
  }
}

/// Kertas dengan tepi berlubang seperti sobekan prangko.
class _StampPainter extends CustomPainter {
  const _StampPainter({required this.paper, required this.edge});

  final Color paper, edge;

  @override
  void paint(Canvas canvas, Size size) {
    const hole = 2.6;
    var outline = Path()..addRect(Offset.zero & size);
    final holes = Path();
    void row(double length, Offset Function(double at) place) {
      final count = max(1, (length / 7.4).round());
      for (var i = 0; i <= count; i++) {
        holes.addOval(
          Rect.fromCircle(center: place(length * i / count), radius: hole),
        );
      }
    }

    row(size.width, (x) => Offset(x, 0));
    row(size.width, (x) => Offset(x, size.height));
    row(size.height, (y) => Offset(0, y));
    row(size.height, (y) => Offset(size.width, y));
    outline = Path.combine(PathOperation.difference, outline, holes);
    canvas
      ..drawPath(outline, Paint()..color = edge)
      ..drawRect((Offset.zero & size).deflate(5.5), Paint()..color = paper);
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.paper != paper || old.edge != edge;
}
