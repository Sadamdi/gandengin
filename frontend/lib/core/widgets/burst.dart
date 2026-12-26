import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Cincin dan kait kecil yang terlempar sekali dari tengah. Hanya dipakai saat
/// keputusan pengguna benar-benar tercatat.
class Burst extends StatefulWidget {
  const Burst({required this.child, this.onBoard = false, super.key});

  final Widget child;

  /// Di atas papan hijau tua, cincinnya memakai hijau muda.
  final bool onBoard;

  @override
  State<Burst> createState() => _BurstState();
}

class _BurstState extends State<Burst> with SingleTickerProviderStateMixin {
  late final _flight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_flight.isAnimating || _flight.isCompleted) return;
    context.stillMotion ? _flight.value = 1 : _flight.forward();
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      painter: _BurstPainter(
        _flight,
        widget.onBoard ? AppColors.mint : c.primary,
        c.action,
      ),
      child: widget.child,
    );
  }
}

class _Piece {
  _Piece(Random random, int index)
    // Terbagi rata seperti kipas ke atas, supaya tidak jatuh menimpa judul.
    : angle = -pi * (1.06 - (index + random.nextDouble() * 0.8) / count * 1.12),
      reach = 110 + random.nextDouble() * 70,
      size = 9 + random.nextDouble() * 7,
      spin = (random.nextDouble() - 0.5) * 7,
      isHook = index.isOdd;

  static const count = 18;

  final double angle, reach, size, spin;
  final bool isHook;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.flight, this.ring, this.hook) : super(repaint: flight);

  // Benihnya tetap, jadi sebarannya selalu yang sudah dilihat dan disetujui.
  static final _pieces = () {
    final random = Random(7);
    return [for (var i = 0; i < _Piece.count; i++) _Piece(random, i)];
  }();

  final Animation<double> flight;
  final Color ring, hook;

  @override
  void paint(Canvas canvas, Size size) {
    final t = flight.value;
    if (t == 0 || t == 1) return;
    final out = Curves.easeOutQuart.transform(t);
    final fade = 1 - Curves.easeIn.transform(((t - 0.45) / 0.55).clamp(0, 1));
    for (final piece in _pieces) {
      final offset =
          size.center(Offset.zero) +
          Offset.fromDirection(piece.angle, 40 + piece.reach * out) +
          Offset(0, 40 * t * t);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = piece.size * 0.36
        ..color = (piece.isHook ? hook : ring).withValues(alpha: fade);
      canvas
        ..save()
        ..translate(offset.dx, offset.dy)
        ..rotate(piece.angle + piece.spin * out);
      final r = piece.size / 2;
      if (piece.isHook) {
        canvas.drawPath(
          Path()
            ..moveTo(r, -piece.size)
            ..lineTo(r, 0)
            ..arcToPoint(Offset(-r, 0), radius: Radius.circular(r)),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, r, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.ring != ring || old.hook != hook;
}
