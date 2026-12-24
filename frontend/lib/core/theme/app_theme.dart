import 'package:flutter/material.dart';

/// Warna sementara. Ganti di sini saja setelah tim memilih identitas visual
/// (lihat docs/design/DESIGN_BRIEF.md).
const Color _seed = Color(0xFF1F6F54);

ThemeData buildTheme(Brightness brightness) {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  );
}
