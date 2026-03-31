import 'package:flutter/material.dart';
import 'dart:ui' show lerpDouble;

@immutable
class AppGlassTheme extends ThemeExtension<AppGlassTheme> {
  const AppGlassTheme({
    required this.blurSigma,
    required this.surface,
    required this.surfaceStrong,
    required this.border,
    required this.shadow,
  });

  final double blurSigma;
  final Color surface;
  final Color surfaceStrong;
  final Color border;
  final Color shadow;

  @override
  AppGlassTheme copyWith({
    double? blurSigma,
    Color? surface,
    Color? surfaceStrong,
    Color? border,
    Color? shadow,
  }) {
    return AppGlassTheme(
      blurSigma: blurSigma ?? this.blurSigma,
      surface: surface ?? this.surface,
      surfaceStrong: surfaceStrong ?? this.surfaceStrong,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  ThemeExtension<AppGlassTheme> lerp(
    covariant ThemeExtension<AppGlassTheme>? other,
    double t,
  ) {
    if (other is! AppGlassTheme) return this;
    return AppGlassTheme(
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t) ?? blurSigma,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceStrong: Color.lerp(surfaceStrong, other.surfaceStrong, t) ?? surfaceStrong,
      border: Color.lerp(border, other.border, t) ?? border,
      shadow: Color.lerp(shadow, other.shadow, t) ?? shadow,
    );
  }

  static AppGlassTheme light(ColorScheme scheme) {
    return AppGlassTheme(
      blurSigma: 18,
      surface: scheme.surface.withValues(alpha: 0.62),
      surfaceStrong: scheme.surface.withValues(alpha: 0.82),
      border: scheme.onSurface.withValues(alpha: 0.08),
      shadow: Colors.black.withValues(alpha: 0.10),
    );
  }

  static AppGlassTheme dark(ColorScheme scheme) {
    return AppGlassTheme(
      blurSigma: 18,
      surface: scheme.surface.withValues(alpha: 0.40),
      surfaceStrong: scheme.surface.withValues(alpha: 0.60),
      border: scheme.onSurface.withValues(alpha: 0.12),
      shadow: Colors.black.withValues(alpha: 0.30),
    );
  }

  /// Premium light theme with enhanced contrast and depth
  static AppGlassTheme lightPremium(ColorScheme scheme) {
    return AppGlassTheme(
      blurSigma: 20.0,
      surface: const Color(0xFFFAFAFA).withValues(alpha: 0.70),
      surfaceStrong: const Color(0xFFFAFAFA).withValues(alpha: 0.90),
      border: scheme.onSurface.withValues(alpha: 0.06),
      shadow: Colors.black.withValues(alpha: 0.08),
    );
  }

  /// Premium dark theme with OLED-optimized colors
  static AppGlassTheme darkPremium(ColorScheme scheme) {
    return AppGlassTheme(
      blurSigma: 22.0,
      surface: const Color(0xFF0a0a0a).withValues(alpha: 0.45),
      surfaceStrong: const Color(0xFF1a1a1a).withValues(alpha: 0.70),
      border: scheme.onSurface.withValues(alpha: 0.10),
      shadow: Colors.black.withValues(alpha: 0.40),
    );
  }
}

