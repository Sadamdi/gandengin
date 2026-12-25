import 'package:flutter/material.dart';

import 'app_colors.dart';

const _display = 'Bricolage Grotesque';
const _body = 'Figtree';
const _control = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(14)),
);

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;

  TextStyle display(double size, double height) => TextStyle(
    fontFamily: _display,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: height / size,
    letterSpacing: -0.01 * size,
    color: c.ink,
  );
  TextStyle body(
    double size,
    double height, [
    FontWeight? weight,
    Color? color,
  ]) => TextStyle(
    fontFamily: _body,
    fontWeight: weight ?? FontWeight.w400,
    fontSize: size,
    height: height / size,
    letterSpacing: 0,
    color: color ?? c.ink,
  );

  final text = TextTheme(
    displaySmall: display(44, 46),
    headlineMedium: display(28, 34),
    titleLarge: display(20, 26),
    titleMedium: body(16, 24, FontWeight.w600),
    titleSmall: body(14, 20, FontWeight.w600),
    bodyLarge: body(16, 24),
    bodyMedium: body(14, 20, null, c.muted),
    bodySmall: body(13, 18, null, c.muted),
    labelLarge: body(16, 24, FontWeight.w700),
    labelMedium: body(13, 18, FontWeight.w600),
    labelSmall: body(12, 16, FontWeight.w600),
  );

  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.light.primary,
        brightness: brightness,
      ).copyWith(
        primary: c.primary,
        onPrimary: c.onPrimary,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.primary,
        secondaryContainer: c.primarySoft,
        onSecondaryContainer: c.primary,
        surface: c.background,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        surfaceContainerLow: c.surface,
        surfaceContainer: c.surface,
        surfaceContainerHigh: c.surface,
        outline: c.line,
        outlineVariant: c.line,
        error: c.danger,
        errorContainer: c.dangerSoft,
        onErrorContainer: c.danger,
      );

  OutlineInputBorder border(Color color, [double width = 1.5]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  const buttonSize = Size(64, 52);
  const buttonPadding = EdgeInsets.symmetric(horizontal: 18, vertical: 12);

  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    fontFamily: _body,
    textTheme: text,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: _control,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: _control,
        foregroundColor: c.ink,
        side: BorderSide(color: c.line, width: 1.5),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: _control,
        foregroundColor: c.primary,
        textStyle: text.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surface,
      hintStyle: text.bodyLarge!.copyWith(color: c.muted),
      errorStyle: text.bodySmall!.copyWith(color: c.danger),
      errorMaxLines: 3,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      prefixIconColor: c.muted,
      suffixIconColor: c.muted,
      border: border(c.line),
      enabledBorder: border(c.line),
      disabledBorder: border(c.line),
      focusedBorder: border(c.primary, 2),
      errorBorder: border(c.danger),
      focusedErrorBorder: border(c.danger, 2),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      selectedColor: c.primarySoft,
      side: BorderSide(color: c.line, width: 1.5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      labelStyle: text.titleSmall,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      showCheckmark: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      height: 72,
      indicatorColor: c.primarySoft,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? c.primary : c.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelSmall!.copyWith(
          color: states.contains(WidgetState.selected) ? c.primary : c.muted,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.line,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: text.titleSmall!.copyWith(color: c.background),
      actionTextColor: c.action,
      shape: _control,
    ),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1.5, space: 1.5),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.primary,
      linearTrackColor: c.primarySoft,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.primary,
      inactiveTrackColor: c.primarySoft,
      thumbColor: c.primary,
      trackHeight: 6,
    ),
  );
}
