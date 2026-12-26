import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Mengatur ikon baris status supaya terbaca di atas [child].
/// Bagian yang lebih gelap dari temanya, misalnya papan hijau, memakai [onDark].
class StatusBarStyle extends StatelessWidget {
  const StatusBarStyle({required this.child, this.onDark, super.key});

  final Widget child;
  final bool? onDark;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    Brightness icons(bool onDark) =>
        onDark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: icons(onDark ?? dark),
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: icons(dark),
        systemNavigationBarContrastEnforced: false,
      ),
      child: child,
    );
  }
}
