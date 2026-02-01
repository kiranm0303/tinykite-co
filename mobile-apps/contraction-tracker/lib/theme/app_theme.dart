// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
// ignore: unused_import
import 'color_extensions.dart'; // currently unused → warning

class ThemeTokens {
  // Light theme colors
  static const Color lightPrimaryColor = Color(0xFFE05680);
  static const Color lightAccentColor = Color(0xFF9B5CA8);
  static const Color lightSecondaryColor = Color(0xFFF3E5EC);
  static const Color lightBackgroundColor = Color(0xFFFAF7F8);
  static const Color lightCardColor = Color(0xFFFFFFFF);
  static const Color lightDividerColor = Color(0xFFEDD7DF);
  static const Color lightTextPrimary = Color(0xFF2D2629);
  static const Color lightTextMuted = Color(0xFF8F7880);

  // Dark theme colors
  static const Color darkPrimaryColor = Color(0xFF8B5CF6);
  static const Color darkAccentColor = Color(0xFFE05680);
  static const Color darkSecondaryColor = Color(0xFF2D2435);
  static const Color darkBackgroundColor = Color(0xFF181320);
  static const Color darkCardColor = Color(0xFF221B2E);
  static const Color darkDividerColor = Color(0xFF3D3442);
  static const Color darkTextPrimary = Color(0xFFF2EFF3);
  static const Color darkTextMuted = Color(0xFF9D8FA3);
  static const Color darkDangerColor =
      Color(0xFFFF6B6B); // Softer red for dark mode

  // Shared
  static const String fontFamily = 'Inter';
  static const double iconSizeMedium = 20.0;

  // Gradients
  static const LinearGradient buttonGradientLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lightPrimaryColor, lightAccentColor],
  );

  static const LinearGradient buttonGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkPrimaryColor, darkAccentColor],
  );
}

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color background;
  final Color surface;
  final Color headerText;
  final Color bodyText;
  final Color accent;
  final Color cardBg;
  final Color cardShadowColor;
  final Color tableHeaderBg;
  final Color tableRowBg;
  final Color tableBorder;
  final Color placeholder;
  final Color cardShadowBase; // For dynamic shadows (replaces Colors.black)
  final Color danger; // For delete actions
  final LinearGradient buttonGradient;

  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.headerText,
    required this.bodyText,
    required this.accent,
    required this.cardBg,
    required this.cardShadowColor,
    required this.tableHeaderBg,
    required this.tableRowBg,
    required this.tableBorder,
    required this.placeholder,
    required this.cardShadowBase,
    required this.danger,
    required this.buttonGradient,
  });

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? headerText,
    Color? bodyText,
    Color? accent,
    Color? cardBg,
    Color? cardShadowColor,
    Color? tableHeaderBg,
    Color? tableRowBg,
    Color? tableBorder,
    Color? placeholder,
    Color? cardShadowBase,
    Color? danger,
    LinearGradient? buttonGradient,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      headerText: headerText ?? this.headerText,
      bodyText: bodyText ?? this.bodyText,
      accent: accent ?? this.accent,
      cardBg: cardBg ?? this.cardBg,
      cardShadowColor: cardShadowColor ?? this.cardShadowColor,
      tableHeaderBg: tableHeaderBg ?? this.tableHeaderBg,
      tableRowBg: tableRowBg ?? this.tableRowBg,
      tableBorder: tableBorder ?? this.tableBorder,
      placeholder: placeholder ?? this.placeholder,
      cardShadowBase: cardShadowBase ?? this.cardShadowBase,
      danger: danger ?? this.danger,
      buttonGradient: buttonGradient ?? this.buttonGradient,
    );
  }

  @override
  ThemeExtension<AppThemeColors> lerp(
      covariant ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      headerText: Color.lerp(headerText, other.headerText, t)!,
      bodyText: Color.lerp(bodyText, other.bodyText, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      cardShadowColor: Color.lerp(cardShadowColor, other.cardShadowColor, t)!,
      tableHeaderBg: Color.lerp(tableHeaderBg, other.tableHeaderBg, t)!,
      tableRowBg: Color.lerp(tableRowBg, other.tableRowBg, t)!,
      tableBorder: Color.lerp(tableBorder, other.tableBorder, t)!,
      placeholder: Color.lerp(placeholder, other.placeholder, t)!,
      cardShadowBase: Color.lerp(cardShadowBase, other.cardShadowBase, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      buttonGradient: t < 0.5 ? buttonGradient : other.buttonGradient,
    );
  }
}

ThemeData buildLightTheme() {
  const colors = AppThemeColors(
    background: ThemeTokens.lightBackgroundColor,
    surface: ThemeTokens.lightCardColor,
    headerText: ThemeTokens.lightTextPrimary,
    bodyText: ThemeTokens.lightTextPrimary,
    accent: ThemeTokens.lightPrimaryColor,
    cardBg: ThemeTokens.lightCardColor,
    cardShadowColor: ThemeTokens.lightDividerColor,
    tableHeaderBg: ThemeTokens.lightSecondaryColor,
    tableRowBg: ThemeTokens.lightCardColor,
    tableBorder: ThemeTokens.lightDividerColor,
    placeholder: ThemeTokens.lightTextMuted,
    cardShadowBase: Colors.black,
    danger: Colors.red,
    buttonGradient: ThemeTokens.buttonGradientLight,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: ThemeTokens.lightBackgroundColor,
    primaryColor: ThemeTokens.lightPrimaryColor,
    fontFamily: ThemeTokens.fontFamily,
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: ThemeTokens.lightTextPrimary,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: ThemeTokens.lightTextPrimary),
      titleTextStyle: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: ThemeTokens.lightTextPrimary,
        fontFamily: ThemeTokens.fontFamily,
      ),
    ),
    extensions: const [colors],
  );
}

ThemeData buildDarkTheme() {
  const colors = AppThemeColors(
    background: ThemeTokens.darkBackgroundColor,
    surface: ThemeTokens.darkCardColor,
    headerText: ThemeTokens.darkTextPrimary,
    bodyText: ThemeTokens.darkTextPrimary,
    accent: ThemeTokens.darkPrimaryColor,
    cardBg: ThemeTokens.darkCardColor,
    cardShadowColor: ThemeTokens.darkDividerColor,
    tableHeaderBg: ThemeTokens.darkSecondaryColor,
    tableRowBg: ThemeTokens.darkCardColor,
    tableBorder: ThemeTokens.darkDividerColor,
    placeholder: ThemeTokens.darkTextMuted,
    cardShadowBase: Colors.black,
    danger: ThemeTokens.darkDangerColor,
    buttonGradient: ThemeTokens.buttonGradientDark,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: ThemeTokens.darkBackgroundColor,
    primaryColor: ThemeTokens.darkPrimaryColor,
    fontFamily: ThemeTokens.fontFamily,
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: ThemeTokens.darkTextPrimary,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: ThemeTokens.darkTextPrimary),
      titleTextStyle: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: ThemeTokens.darkTextPrimary,
        fontFamily: ThemeTokens.fontFamily,
      ),
    ),
    extensions: const [colors],
  );
}
