import 'package:flutter/material.dart';

/// Warna dari docs/design/ARAH_DESAIN.md. Jingga ([action]) hanya untuk hal yang
/// menunggu keputusan pengguna.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.stage,
    required this.action,
    required this.onAction,
    required this.actionSoft,
    required this.onActionSoft,
    required this.danger,
    required this.dangerSoft,
    required this.board,
    required this.boardInner,
    required this.onBoard,
    required this.onBoardMuted,
  });

  static const light = AppColors(
    background: Color(0xFFF3F6F1),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF10241C),
    muted: Color(0xFF55675E),
    line: Color(0xFFD5DFD6),
    primary: Color(0xFF0B6B4B),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFDDEFE4),
    stage: Color(0xFFDDEFE4),
    action: Color(0xFFFF7A3D),
    onAction: Color(0xFF2A1206),
    actionSoft: Color(0xFFFFE7D9),
    onActionSoft: Color(0xFF7A2E0E),
    danger: Color(0xFFB3261E),
    dangerSoft: Color(0xFFFBE4E1),
    board: Color(0xFF0B4B36),
    boardInner: Color(0xFF0F5D44),
    onBoard: Color(0xFFFFF6E9),
    onBoardMuted: Color(0xFFB9D6C6),
  );

  static const dark = AppColors(
    background: Color(0xFF0D1512),
    surface: Color(0xFF16211C),
    ink: Color(0xFFEAF2EC),
    muted: Color(0xFF9DB0A5),
    line: Color(0xFF2C3B33),
    primary: Color(0xFF5CC79A),
    onPrimary: Color(0xFF06281B),
    primarySoft: Color(0xFF173A2B),
    stage: Color(0xFF2A5846),
    action: Color(0xFFFF8E58),
    onAction: Color(0xFF2A1206),
    actionSoft: Color(0xFF3D2416),
    onActionSoft: Color(0xFFFFC4A3),
    danger: Color(0xFFFFB4AB),
    dangerSoft: Color(0xFF4A1F1B),
    board: Color(0xFF103528),
    boardInner: Color(0xFF17473A),
    onBoard: Color(0xFFFFF6E9),
    onBoardMuted: Color(0xFFA9C7B7),
  );

  /// Hijau maskot di atas papan, sama di kedua tema.
  static const mint = Color(0xFF5CC79A);

  final Color background, surface, ink, muted, line;
  final Color primary, onPrimary, primarySoft;

  /// Latar di belakang gambar produk. Lebih terang dari kartu di tema gelap,
  /// supaya benda berwarna tua tetap terlihat.
  final Color stage;
  final Color action, onAction, actionSoft, onActionSoft;
  final Color danger, dangerSoft;
  final Color board, boardInner, onBoard, onBoardMuted;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primarySoft: mix(primarySoft, other.primarySoft),
      stage: mix(stage, other.stage),
      action: mix(action, other.action),
      onAction: mix(onAction, other.onAction),
      actionSoft: mix(actionSoft, other.actionSoft),
      onActionSoft: mix(onActionSoft, other.onActionSoft),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      board: mix(board, other.board),
      boardInner: mix(boardInner, other.boardInner),
      onBoard: mix(onBoard, other.onBoard),
      onBoardMuted: mix(onBoardMuted, other.onBoardMuted),
    );
  }
}

extension ThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;

  /// Benar kalau pengguna mematikan animasi di pengaturan HP.
  bool get stillMotion => MediaQuery.disableAnimationsOf(this);
}

/// Satu kurva dan tiga durasi untuk seluruh aplikasi.
abstract final class Motion {
  static const curve = Cubic(0.2, 0, 0, 1);
  static const quick = Duration(milliseconds: 140);
  static const standard = Duration(milliseconds: 260);
  static const slow = Duration(milliseconds: 480);
}
