import 'package:flutter/material.dart';

/// Paleta: preto profundo, branco, ciano (destaque) e azul escuro (apoio).
class AppColors {
  static const bg = Color(0xFF05080D);
  static const surface = Color(0xFF0C131B);
  static const surfaceHigh = Color(0xFF121C27);
  static const border = Color(0xFF1C2B3A);
  static const deepBlue = Color(0xFF0A2C3D);
  static const cyan = Color(0xFF00E5FF);
  static const blue = Color(0xFF2979FF);
  static const text = Color(0xFFF2F7FA);
  static const muted = Color(0xFF8CA0B3);

  // Cores de resultado do scan (semânticas)
  static const danger = Color(0xFFFF4D6D);
  static const warning = Color(0xFFFFB84D);
  static const success = Color(0xFF2EE6A6);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cyan, blue],
  );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.cyan, brightness: Brightness.dark).copyWith(
    primary: AppColors.cyan,
    onPrimary: Colors.black,
    secondary: AppColors.blue,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.muted,
    surfaceContainerHighest: AppColors.surfaceHigh,
    outline: AppColors.border,
    error: AppColors.danger,
    onError: Colors.black,
    errorContainer: const Color(0xFF3A1520),
    onErrorContainer: const Color(0xFFFFB3C0),
    tertiaryContainer: const Color(0xFF0B2A3A),
    onTertiaryContainer: AppColors.cyan,
  );

  final radius = BorderRadius.circular(12);
  OutlineInputBorder inputBorder(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: c, width: w));

  final base = ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: scheme);

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    canvasColor: AppColors.surfaceHigh,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceHigh,
      labelStyle: const TextStyle(color: AppColors.muted),
      prefixIconColor: AppColors.muted,
      suffixIconColor: AppColors.muted,
      border: inputBorder(AppColors.border),
      enabledBorder: inputBorder(AppColors.border),
      focusedBorder: inputBorder(AppColors.cyan, 1.6),
      errorBorder: inputBorder(AppColors.danger),
      focusedErrorBorder: inputBorder(AppColors.danger, 1.6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.cyan,
        foregroundColor: Colors.black,
        disabledBackgroundColor: AppColors.cyan.withValues(alpha: 0.25),
        disabledForegroundColor: Colors.black54,
        minimumSize: const Size(64, 46),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.cyan,
        minimumSize: const Size(64, 46),
        side: BorderSide(color: AppColors.cyan.withValues(alpha: 0.45)),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.cyan),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppColors.text),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: const TextStyle(color: AppColors.text),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.cyan),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: AppColors.cyan,
      linearTrackColor: AppColors.cyan.withValues(alpha: 0.15),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border),
  );
}
