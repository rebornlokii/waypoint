import 'package:material_ui/material_ui.dart';

/// WAYPOINT design tokens.
///
/// A distinctive visual identity starts with a small, deliberate set of tokens:
/// color, typography, spacing, radius, and motion. Screens should reference these
/// rather than hard-coding values, so the identity can evolve in one place.
abstract final class AppColors {
  /// Primary brand hue — a calm, cartographic teal.
  static const Color primary = Color(0xFF0E7C7B);

  /// Secondary accent — warm trail-marker amber.
  static const Color accent = Color(0xFFF2A541);

  /// Map-paper neutral used behind translucent surfaces.
  static const Color paper = Color(0xFFF5F1E8);

  /// Ink for primary text on light surfaces.
  static const Color ink = Color(0xFF1B1B1E);

  /// Muted ink for secondary text.
  static const Color inkMuted = Color(0xFF6B6B70);
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
}

/// Builds the light WAYPOINT theme. Dark mode is a Phase 4 follow-up.
abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.paper,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.paper,
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: 'sans-serif',
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
        bodyMedium: TextStyle(color: AppColors.ink),
        bodySmall: TextStyle(color: AppColors.inkMuted),
      ),
    );
  }
}
