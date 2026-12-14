import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const primary = Color(0xFF8F3D00);
  static const background = Color(0xFFFAFAFA);
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF7F3F0);
  static const border = Color(0xFFDDD3CC);
  static const text = Color(0xFF221A15);
  static const textMuted = Color(0xFF55433A);
  static const online = Color(0xFF15803D);
}

/// Couleurs d'un badge selon la gravité.
@immutable
class SeverityColors extends ThemeExtension<SeverityColors> {
  const SeverityColors();

  ({Color background, Color foreground}) of(String severity) =>
      switch (severity) {
        'CRITICAL' => (background: const Color(0xFFFFDAD6), foreground: const Color(0xFF93000A)),
        'HIGH' => (background: const Color(0xFFFFEDD5), foreground: const Color(0xFF7C2D12)),
        'MEDIUM' => (background: const Color(0xFFFEF9C3), foreground: const Color(0xFF713F12)),
        'LOW' => (background: const Color(0xFFCFFAFE), foreground: const Color(0xFF155E75)),
        _ => (background: const Color(0xFFDCFCE7), foreground: const Color(0xFF14532D)),
      };

  @override
  SeverityColors copyWith() => this;

  @override
  SeverityColors lerp(SeverityColors? other, double t) => this;
}

abstract final class AppTheme {
  static const monoFonts = ['Consolas', 'DejaVu Sans Mono'];

  static ThemeData get light {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
    const padding = EdgeInsets.symmetric(horizontal: 24, vertical: 20);

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.textMuted,
        outlineVariant: AppColors.border,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: shape, padding: padding),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          padding: padding,
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      extensions: const [SeverityColors()],
    );
  }
}