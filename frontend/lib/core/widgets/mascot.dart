import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Keadaan agent yang ditunjukkan maskot Kait.
enum Mood {
  ready('Kait siap'),
  working('Kait sedang bekerja'),
  waiting('Kait menunggu keputusanmu'),
  done('Kait selesai'),
  confused('Kait bingung');

  const Mood(this.label);
  final String label;
}

/// Angka gambarnya sama dengan design/sumber/gambar.py. Berganti [mood]
/// menggerakkan tangan dan mata ke pose baru.
class Mascot extends StatefulWidget {
  const Mascot({
    required this.mood,
    this.size = 160,
    this.onBoard = false,
    this.playful = false,
    super.key,
  });

  final Mood mood;
  final double size;

  /// Di atas papan hijau tua, badannya memakai hijau muda.
  final bool onBoard;

  /// Melompat kalau diketuk. Matikan di dalam kartu yang punya ketukan sendiri.
  final bool playful;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with TickerProviderStateMixin {
  late final _life = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  late final _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _play();
  }

  @override
  void didUpdateWidget(Mascot old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) _play();
  }

  /// Hanya bergerak terus selama agent bekerja. Keadaan lain bergerak sekali.
  void _play() {
    if (widget.mood == Mood.done) _jump();
    if (context.stillMotion) {
      _life.value = 0;
    } else if (widget.mood == Mood.working) {
      _life.repeat();
    } else {
      _life.forward(from: 0);
    }
  }

  void _jump() {
    if (!context.stillMotion) _hop.forward(from: 0);
  }

  void _poke() {
    HapticFeedback.selectionClick();
    _jump();
  }

  @override
  void dispose() {
    _hop.dispose();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final target = _Pose.of(widget.mood);
    final body = TweenAnimationBuilder<_Pose>(
      tween: _PoseTween(end: target),
      duration: context.stillMotion ? Duration.zero : Motion.slow,
      curve: Motion.curve,
      builder: (context, pose, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: _MascotPainter(
          pose: pose,
          mood: widget.mood,
          life: _life,
          hop: _hop,
          body: widget.onBoard ? AppColors.mint : c.primary,
          hook: c.action,
        ),
      ),
    );
    return Semantics(
      label: widget.mood.label,
      image: true,
      child: widget.playful
          ? GestureDetector(
              excludeFromSemantics: true,
              onTap: _poke,
              child: body,
            )
          : body,
    );
  }
}

/// Tangan ditulis sebagai dua kurva bezier yang bersambung (tujuh titik),
/// supaya semua pose bisa dicampur satu sama lain.
class _Pose {
  const _Pose(this.right, this.left, this.eyes, this.smile);

  factory _Pose.of(Mood mood) => switch (mood) {
    Mood.ready => const _Pose(
      [
        152,
        118,
        152,
        125,
        152,
        133,
        152,
        140,
        152,
        157.3,
        126,
        157.3,
        126,
        140,
      ],
      _restingLeft,
      [82, 98, 6, 8.5, 112, 98, 6, 8.5],
      0,
    ),
    Mood.working => const _Pose(
      [152, 112, 160, 119, 161, 127, 154, 138, 148, 151, 129, 146, 132, 128],
      [44, 118, 36, 127.3, 36, 136.7, 44, 146, 44, 146, 44, 146, 44, 146],
      [86, 103, 6, 6.5, 116, 103, 6, 6.5],
      0,
    ),
    Mood.waiting => const _Pose(
      [150, 86, 150, 72, 150, 58, 150, 44, 150, 26.7, 176, 26.7, 176, 44],
      _restingLeft,
      [82, 95, 6.5, 9, 112, 95, 6.5, 9],
      0,
    ),
    Mood.done => const _Pose(
      [150, 86, 150, 73, 150, 61, 150, 48, 150, 30.7, 176, 30.7, 176, 48],
      [46, 86, 46, 73, 46, 61, 46, 48, 46, 30.7, 20, 30.7, 20, 48],
      [82, 97, 6, 8.5, 112, 97, 6, 8.5],
      1,
    ),
    Mood.confused => const _Pose(
      [152, 104, 165.3, 101.3, 171.3, 94, 170, 82, 168, 67, 153, 64, 150, 76],
      _restingLeft,
      [82, 99, 6, 6, 112, 99, 4, 4],
      0,
    ),
  };

  static const _restingLeft = <double>[
    44, 118, 33.3, 123.3, 28.7, 132, 30, 144, 30, 144, 30, 144, 30, 144, //
  ];

  final List<double> right, left;

  /// Dua mata: x, y, jari-jari mendatar, jari-jari tegak.
  final List<double> eyes;

  /// 1 berarti mata tertutup senang.
  final double smile;

  static _Pose lerp(_Pose a, _Pose b, double t) {
    List<double> mix(List<double> x, List<double> y) => [
      for (var i = 0; i < x.length; i++) lerpDouble(x[i], y[i], t)!,
    ];
    return _Pose(
      mix(a.right, b.right),
      mix(a.left, b.left),
      mix(a.eyes, b.eyes),
      lerpDouble(a.smile, b.smile, t)!,
    );
  }
}

class _PoseTween extends Tween<_Pose> {
  _PoseTween({super.end});

  @override
  _Pose lerp(double t) => _Pose.lerp(begin!, end!, t);
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.pose,
    required this.mood,
    required this.life,
    required this.hop,
    required this.body,
    required this.hook,
  }) : super(repaint: Listenable.merge([life, hop]));

  static const _face = Color(0xFFFFF6E9);
  static const _ink = Color(0xFF10241C);
  static const _shadow = Color(0xFF0A3A2C);

  final _Pose pose;
  final Mood mood;
  final Animation<double> life, hop;
  final Color body, hook;

  /// Lompatan: menekuk dulu, melayang, mendarat, lalu kembali tegak.
  /// Mengembalikan tinggi lompatan dan gepengnya badan.
  static (double, double) _jump(double t) {
    if (t <= 0 || t >= 1) return (0, 1);
    if (t < 0.2) return (0, 1 - 0.12 * sin(t / 0.2 * pi / 2));
    if (t < 0.65) {
      final air = (t - 0.2) / 0.45;
      return (26 * sin(air * pi), 0.88 + 0.12 * air + 0.06 * sin(air * pi));
    }
    final settle = (t - 0.65) / 0.35;
    return (0, 1 - 0.14 * sin(settle * 2 * pi) * (1 - settle));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    final t = life.value;
    final wave = sin(t * 2 * pi);
    final working = mood == Mood.working;
    final (height, stretch) = _jump(hop.value);
    // Gepeng dan memanjang dari telapak kaki.
    canvas
      ..translate(97, 180 - height)
      ..scale(2 - stretch, stretch)
      ..translate(-97, -180);

    _tube(canvas, body, 15, (canvas, paint) {
      canvas
        ..drawLine(const Offset(80, 150), const Offset(80, 174), paint)
        ..drawLine(const Offset(114, 150), const Offset(114, 174), paint);
    });

    // Badan naik turun sedikit saat bekerja. Kaki tetap di tempat.
    canvas.translate(0, working ? wave * 2.5 : 0);
    _tube(canvas, body, 15, (canvas, paint) {
      canvas.drawPath(_arm(pose.left), paint);
    });
    const center = Offset(97, 104);
    canvas.drawCircle(center, 50, Paint()..color = _face);
    _tube(canvas, body, 18, (canvas, paint) {
      canvas.drawCircle(center, 50, paint);
    });

    canvas.save();
    final shoulder = Offset(pose.right[0], pose.right[1]);
    final swing = switch (mood) {
      Mood.waiting || Mood.done => sin(t * 6 * pi) * 0.16 * (1 - t),
      Mood.working => sin(t * 4 * pi) * 0.10,
      _ => sin(hop.value * 4 * pi) * 0.22 * (1 - hop.value),
    };
    canvas
      ..translate(shoulder.dx, shoulder.dy)
      ..rotate(swing)
      ..translate(-shoulder.dx, -shoulder.dy);
    _tube(canvas, hook, 16, (canvas, paint) {
      canvas.drawPath(_arm(pose.right), paint);
    });
    canvas.restore();

    _paintEyes(canvas, t, look: working ? sin(t * 2 * pi) * 5 : 0);
    _paintMouth(canvas);
  }

  void _paintEyes(Canvas canvas, double t, {required double look}) {
    // Berkedip sekali di tengah putaran.
    final blink = 1 - (1 - ((t - 0.5).abs() / 0.03)).clamp(0.0, 1.0) * 0.9;
    for (var i = 0; i < 8; i += 4) {
      final center = Offset(pose.eyes[i] + look, pose.eyes[i + 1]);
      final rx = pose.eyes[i + 2], ry = pose.eyes[i + 3];
      if (pose.smile < 0.5) {
        canvas.drawOval(
          Rect.fromCenter(
            center: center,
            width: rx * 2,
            height: ry * 2 * blink * (1 - pose.smile),
          ),
          Paint()..color = _ink,
        );
        if (blink > 0.8 && mood != Mood.confused) {
          canvas.drawCircle(
            center + Offset(2, -ry * 0.35),
            2,
            Paint()..color = Colors.white,
          );
        }
      } else {
        final arc = Path()
          ..moveTo(center.dx - 7, center.dy + 3)
          ..relativeQuadraticBezierTo(7, -10 * pose.smile, 14, 0);
        canvas.drawPath(arc, _stroke(_ink, 4.5));
      }
    }
    if (mood == Mood.confused) {
      canvas.drawLine(
        const Offset(104, 86),
        const Offset(118, 82),
        _stroke(_ink, 4),
      );
    }
  }

  void _paintMouth(Canvas canvas) {
    final line = _stroke(_ink, 4);
    final path = Path();
    switch (mood) {
      case Mood.ready:
        path
          ..moveTo(90, 113)
          ..relativeQuadraticBezierTo(7, 6, 14, 0);
      case Mood.working:
        path
          ..moveTo(95, 118)
          ..relativeLineTo(10, 0);
      case Mood.waiting:
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(97, 115), width: 10, height: 8),
          Paint()..color = _ink,
        );
        return;
      case Mood.done:
        path
          ..moveTo(87, 110)
          ..relativeLineTo(20, 0)
          ..arcToPoint(
            const Offset(87, 110),
            radius: const Radius.circular(10),
          );
        canvas.drawPath(path, Paint()..color = _ink);
        return;
      case Mood.confused:
        path
          ..moveTo(89, 117)
          ..relativeQuadraticBezierTo(4, -5, 8, 0)
          ..relativeQuadraticBezierTo(4, 5, 8, 0);
    }
    canvas.drawPath(path, line);
  }

  static Path _arm(List<double> p) => Path()
    ..moveTo(p[0], p[1])
    ..cubicTo(p[2], p[3], p[4], p[5], p[6], p[7])
    ..cubicTo(p[8], p[9], p[10], p[11], p[12], p[13]);

  /// Arsiran dua nada, sama dengan ilustrasinya: warna bayangan memenuhi
  /// bentuknya, lalu warna terang digambar lebih tipis dan bergeser ke arah
  /// cahaya di kiri atas.
  static void _tube(
    Canvas canvas,
    Color color,
    double width,
    void Function(Canvas canvas, Paint paint) draw,
  ) {
    draw(canvas, _stroke(Color.lerp(color, _shadow, 0.32)!, width));
    canvas
      ..save()
      ..translate(-width * 0.1, -width * 0.1);
    draw(canvas, _stroke(color, width * 0.72));
    canvas.restore();
  }

  static Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(_MascotPainter old) =>
      old.pose != pose || old.body != body || old.mood != mood;
}
