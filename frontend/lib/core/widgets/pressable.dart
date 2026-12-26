import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Permukaan yang mengecil sedikit saat ditekan, supaya sentuhan terasa sebelum
/// halaman berikutnya terbuka.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.onTap,
    required this.child,
    this.color,
    this.radius = 20,
    super.key,
  });

  final VoidCallback? onTap;
  final Widget child;
  final Color? color;
  final double radius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _down && !context.stillMotion ? 0.975 : 1,
    duration: Motion.quick,
    curve: Motion.curve,
    child: Material(
      color: widget.color ?? context.colors.surface,
      borderRadius: BorderRadius.circular(widget.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: (down) => setState(() => _down = down),
        child: widget.child,
      ),
    ),
  );
}
