import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_glass_theme.dart';

class AppTheme {
  static ThemeData light() => _buildLight();
  static ThemeData dark() => _buildDark();

  /// OLED-optimized pure black theme
  static ThemeData darkOled() => _buildDarkOled();
  
  /// Premium white theme with refined contrast
  static ThemeData lightPremium() => _buildLightPremium();

  static ThemeData _buildLight() {
    const brightness = Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.black,
      brightness: brightness,
    ).copyWith(
      primary: Colors.black,
      onPrimary: Colors.white,
      secondary: Colors.black,
    );

    return _buildBaseTheme(scheme, brightness);
  }

  static ThemeData _buildDark() {
    const brightness = Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.black,
      brightness: brightness,
    ).copyWith(
      primary: Colors.white,
      onPrimary: Colors.black,
      secondary: Colors.white,
    );

    return _buildBaseTheme(scheme, brightness);
  }

  /// OLED-optimized dark theme with true black (#000000)
  static ThemeData _buildDarkOled() {
    final scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: const Color(0xFFFFFFFF),
      onPrimary: const Color(0xFF000000),
      primaryContainer: const Color(0xFF1a1a1a),
      onPrimaryContainer: const Color(0xFFE8E8E8),
      secondary: const Color(0xFFE8E8E8),
      onSecondary: const Color(0xFF000000),
      secondaryContainer: const Color(0xFF2a2a2a),
      onSecondaryContainer: const Color(0xFFF0F0F0),
      tertiary: const Color(0xFFD0D0D0),
      onTertiary: const Color(0xFF000000),
      tertiaryContainer: const Color(0xFF1f1f1f),
      onTertiaryContainer: const Color(0xFFE0E0E0),
      error: const Color(0xFFFF6B6B),
      onError: const Color(0xFF000000),
      errorContainer: const Color(0xFF1a0000),
      onErrorContainer: const Color(0xFFFFCCCC),
      background: const Color(0xFF000000),
      onBackground: const Color(0xFFFFFFFF),
      surface: const Color(0xFF0a0a0a),
      onSurface: const Color(0xFFFFFFFF),
      surfaceVariant: const Color(0xFF1a1a1a),
      onSurfaceVariant: const Color(0xFFD0D0D0),
      outline: const Color(0xFF4a4a4a),
      outlineVariant: const Color(0xFF2a2a2a),
      scrim: const Color(0xFF000000),
      inverseSurface: const Color(0xFFF5F5F5),
    );

    return _buildBaseTheme(scheme, Brightness.dark);
  }

  /// Premium light theme with refined contrast
  static ThemeData _buildLightPremium() {
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: const Color(0xFF000000),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFEBEBEB),
      onPrimaryContainer: const Color(0xFF1a1a1a),
      secondary: const Color(0xFF1a1a1a),
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: const Color(0xFFF5F5F5),
      onSecondaryContainer: const Color(0xFF2a2a2a),
      tertiary: const Color(0xFF4a4a4a),
      onTertiary: const Color(0xFFFFFFFF),
      tertiaryContainer: const Color(0xFFE0E0E0),
      onTertiaryContainer: const Color(0xFF1a1a1a),
      error: const Color(0xFFD32F2F),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFFEAEA),
      onErrorContainer: const Color(0xFF8B0000),
      background: const Color(0xFFFFFFFF),
      onBackground: const Color(0xFF000000),
      surface: const Color(0xFFFAFAFA),
      onSurface: const Color(0xFF1a1a1a),
      surfaceVariant: const Color(0xFFF0F0F0),
      onSurfaceVariant: const Color(0xFF5a5a5a),
      outline: const Color(0xFF9a9a9a),
      outlineVariant: const Color(0xFFD0D0D0),
      scrim: const Color(0xFF000000),
      inverseSurface: const Color(0xFF1a1a1a),
    );

    return _buildBaseTheme(scheme, Brightness.light);
  }

  static ThemeData _buildBaseTheme(ColorScheme scheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );

    final inter = GoogleFonts.interTextTheme(base.textTheme);
    final pixel = GoogleFonts.pressStart2pTextTheme(base.textTheme);

    TextTheme selective(TextTheme t) => t.copyWith(
          displayLarge: pixel.displayLarge,
          displayMedium: pixel.displayMedium,
          displaySmall: pixel.displaySmall,
          headlineLarge: pixel.headlineLarge,
          headlineMedium: pixel.headlineMedium,
          headlineSmall: pixel.headlineSmall,
          titleLarge: pixel.titleLarge,
        );

    return base.copyWith(
      textTheme: selective(inter).apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: scheme.onSurface,
        titleTextStyle: selective(inter).titleLarge?.copyWith(
          color: scheme.onSurface,
          letterSpacing: 0.5,
        ),
      ),
      dividerColor: scheme.onSurface.withValues(alpha: isDark ? 0.14 : 0.10),
      extensions: <ThemeExtension<dynamic>>[
        isDark
            ? AppGlassTheme.darkPremium(scheme)
            : AppGlassTheme.lightPremium(scheme),
      ],
    );
  }
}


