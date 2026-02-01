import 'package:flutter/material.dart';

class TinyKiteColors {
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color error;
  final Color onError;

  final Color accent;
  final Color cardBg;
  final Color placeholder;
  final Color danger;
  final LinearGradient buttonGradient;

  const TinyKiteColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.error,
    required this.onError,
    required this.accent,
    required this.cardBg,
    required this.placeholder,
    required this.danger,
    required this.buttonGradient,
  });

  factory TinyKiteColors.light() => const TinyKiteColors(
    primary: Color(0xFFE05680), // Updated to match Contraction Tracker
    onPrimary: Colors.white,
    secondary: Color(0xFFF3E5EC),
    onSecondary: Color(0xFF2D2629),
    background: Color(0xFFFAF7F8),
    onBackground: Color(0xFF2D2629),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF2D2629),
    error: Color(0xFFB00020),
    onError: Colors.white,
    accent: Color(0xFF9B5CA8),
    cardBg: Color(0xFFFFFFFF),
    placeholder: Color(0xFF8F7880),
    danger: Colors.red,
    buttonGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFE05680), Color(0xFF9B5CA8)],
    ),
  );

  factory TinyKiteColors.dark() => const TinyKiteColors(
    primary: Color(0xFF8B5CF6),
    onPrimary: Colors.white,
    secondary: Color(0xFF2D2435),
    onSecondary: Color(0xFFF2EFF3),
    background: Color(0xFF181320),
    onBackground: Color(0xFFF2EFF3),
    surface: Color(0xFF221B2E),
    onSurface: Color(0xFFF2EFF3),
    error: Color(0xFFCF6679),
    onError: Colors.black,
    accent: Color(0xFFE05680),
    cardBg: Color(0xFF221B2E),
    placeholder: Color(0xFF9D8FA3),
    danger: Color(0xFFFF6B6B),
    buttonGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF8B5CF6), Color(0xFFE05680)],
    ),
  );

  TinyKiteColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? onSurface,
    Color? error,
    Color? onError,
    Color? accent,
    Color? cardBg,
    Color? placeholder,
    Color? danger,
    LinearGradient? buttonGradient,
  }) {
    return TinyKiteColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      accent: accent ?? this.accent,
      cardBg: cardBg ?? this.cardBg,
      placeholder: placeholder ?? this.placeholder,
      danger: danger ?? this.danger,
      buttonGradient: buttonGradient ?? this.buttonGradient,
    );
  }
}
