import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import 'brand_mark.dart';
import 'motion.dart';

/// Menarik kait ke cincin untuk menyetujui. Dibuat sebagai geseran, bukan
/// tombol, supaya email tidak terkirim karena salah sentuh.
class HookSlider extends StatefulWidget {
  const HookSlider({
    required this.label,
    required this.onLatched,
    required this.onTapInstead,
    super.key,
  });

  final String label;

  /// Kait kembali ke awal kalau ini gagal.
  final Future<bool> Function() onLatched;

  /// Untuk pembaca layar dan papan ketik, yang tidak bisa menggeser.
  final VoidCallback onTapInstead;

  @override
  State<HookSlider> createState() => _HookSliderState();
}

class _HookSliderState extends State<HookSlider> with TickerProviderStateMixin {
  static const _height = 68.0;
  static const _thumb = 54.0;
  static const _inset = 6.0;

  /// Lewat titik ini, melepas jari berarti menyetujui.
  static const _latch = 0.82;

  late final _position = AnimationController(vsync: this);

  /// Gelombang yang keluar dari cincin tepat saat kait mengunci.
  late final _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  bool _sending = false;

  /// Kait dan cincin sudah menyatu, dan tidak bisa ditarik lagi.
  bool _joined = false;

  @override
  void dispose() {
    _ripple.dispose();
    _position.dispose();
    super.dispose();
  }

  Future<void> _release() async {
    if (_sending || _joined) return;
    final duration = context.stillMotion ? Duration.zero : Motion.standard;
    if (_position.value < _latch) {
      await _position.animateTo(0, duration: duration, curve: Motion.curve);
      return;
    }
    setState(() => _sending = true);
    HapticFeedback.mediumImpact();
    await _position.animateTo(1, duration: duration, curve: Motion.curve);
    if (mounted && !context.stillMotion) unawaited(_ripple.forward(from: 0));
    final accepted = await widget.onLatched();
    if (!mounted) return;
    setState(() {
      _sending = false;
      _joined = accepted;
    });
    if (!accepted) {
      await _position.animateTo(0, duration: duration, curve: Motion.curve);
    }
  }

  void _drag(double delta) {
    final before = _position.value;
    _position.value += delta;
    // Terasa di jari begitu cincinnya terjangkau, dan begitu lepas lagi.
    if ((before < _latch) != (_position.value < _latch)) {
      HapticFeedback.selectionClick();
    }
  }

  /// Ketukan biasa menunjukkan arah gesernya.
  Future<void> _hint() async {
    if (_sending || _joined || context.stillMotion) return;
    await _position.animateTo(0.14, duration: Motion.quick);
    if (mounted) {
      await _position.animateTo(
        0,
        duration: Motion.standard,
        curve: Motion.curve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: widget.label,
      onTap: _sending || _joined ? null : widget.onTapInstead,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                if (!_sending && !_joined) widget.onTapInstead();
                return null;
              },
            ),
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final travel = constraints.maxWidth - _thumb - _inset * 2;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _hint,
                onHorizontalDragUpdate: _sending || _joined
                    ? null
                    : (details) => _drag(details.primaryDelta! / travel),
                onHorizontalDragEnd: (_) => _release(),
                onHorizontalDragCancel: _release,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_position, _ripple]),
                  builder: (context, _) => _buildTrack(c, travel),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTrack(AppColors c, double travel) {
    final value = _position.value;
    final left = _inset + travel * value;
    return Container(
      height: _height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.line, width: 1.5),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: value == 0 ? 0 : left + _thumb + _inset,
            child: AnimatedContainer(
              duration: context.stillMotion ? Duration.zero : Motion.slow,
              color: _joined ? c.primarySoft : c.actionSoft,
            ),
          ),
          Positioned.fill(
            left: _thumb + 16,
            right: _thumb + 16,
            child: Center(
              child: Opacity(
                opacity: (1 - value * 3).clamp(0, 1),
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: context.text.titleSmall!.copyWith(color: c.muted),
                ),
              ),
            ),
          ),
          if (!_joined || _ripple.isAnimating)
            Positioned(
              right: _inset + 1,
              top: (_height - 52) / 2,
              child: CustomPaint(
                size: const Size.square(52),
                painter: _RingPainter(
                  c.primary,
                  // Cincin membesar menyambut kait yang mendekat.
                  reach: ((value - 0.45) / 0.4).clamp(0, 1),
                  visible: !_joined,
                  ripple: _ripple.value,
                ),
              ),
            ),
          Positioned(
            left: left,
            top: (_height - _thumb) / 2,
            child: _joined
                ? Pop(
                    from: 0.6,
                    child: BrandMark(size: _thumb, background: c.primarySoft),
                  )
                : Container(
                    width: _thumb,
                    height: _thumb,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.action,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _sending
                        ? SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 4,
                              color: c.onAction,
                            ),
                          )
                        : Transform.rotate(
                            // Kait berputar masuk saat mendekati cincin.
                            angle: value * pi / 2,
                            child: CustomPaint(
                              size: const Size.square(34),
                              painter: _HookPainter(c.onAction),
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(
    this.color, {
    required this.reach,
    required this.ripple,
    required this.visible,
  });

  final Color color;
  final double reach, ripple;
  final bool visible;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()..style = PaintingStyle.stroke;
    if (ripple > 0 && ripple < 1) {
      final out = Curves.easeOutCubic.transform(ripple);
      canvas.drawCircle(
        center,
        24 + 120 * out,
        paint
          ..strokeWidth = 3 + 12 * (1 - out)
          ..color = color.withValues(alpha: 1 - ripple),
      );
    }
    if (!visible) return;
    canvas.drawCircle(
      center,
      19 + 3 * reach,
      paint
        ..strokeWidth = 9
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color ||
      old.reach != reach ||
      old.ripple != ripple ||
      old.visible != visible;
}

class _HookPainter extends CustomPainter {
  const _HookPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(6, 9)
      ..lineTo(21, 9)
      ..arcToPoint(const Offset(21, 25), radius: const Radius.circular(8))
      ..lineTo(16, 25);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_HookPainter old) => old.color != color;
}
