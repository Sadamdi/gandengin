import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Kerangka isi yang sedang dimuat. Bentuknya sama dengan isi aslinya, jadi
/// layar tidak meloncat saat datanya datang.
class Skeleton extends StatefulWidget {
  const Skeleton({required this.child, super.key});

  /// Tumpukan kartu, untuk layar berisi daftar.
  Skeleton.cards({double height = 132, EdgeInsets? padding, Key? key})
    : this(
        key: key,
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: padding ?? const EdgeInsets.fromLTRB(20, 14, 20, 0),
          children: [
            for (var i = 0; i < 6; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Bone(height: height, radius: 20),
              ),
          ],
        ),
      );

  /// Judul, lalu satu kartu besar dan beberapa baris, untuk layar detail.
  const Skeleton.detail({Key? key}) : this(key: key, child: const _Detail());

  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.stillMotion) _breath.repeat(reverse: true, min: 0.45, max: 1);
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Memuat',
    child: ExcludeSemantics(
      child: FadeTransition(opacity: _breath, child: widget.child),
    ),
  );
}

/// Satu balok pengganti teks atau kartu.
class Bone extends StatelessWidget {
  const Bone({
    required this.height,
    this.width,
    this.radius = 9,
    this.color,
    super.key,
  });

  final double height;
  final double? width;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color ?? context.colors.line.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class _Detail extends StatelessWidget {
  const _Detail();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
    children: const [
      Align(
        alignment: Alignment.centerLeft,
        child: Bone(height: 30, width: 220),
      ),
      SizedBox(height: 12),
      Bone(height: 16),
      SizedBox(height: 20),
      Bone(height: 150, radius: 20),
      SizedBox(height: 14),
      Bone(height: 150, radius: 20),
      SizedBox(height: 14),
      Bone(height: 150, radius: 20),
    ],
  );
}
