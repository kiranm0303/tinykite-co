import 'package:flutter/material.dart';
import 'tiny_kite_colors.dart';
import 'tiny_kite_typography.dart';
import 'tiny_kite_theme_scope.dart';

/// Abstract class defining the contract for the app's theme.
/// This allows different apps to provide their own theme implementation
/// while shared packages consume this interface.
abstract class TinyKiteTheme {
  TinyKiteColors get colors;
  TinyKiteTypography get typography;
  ThemeData get themeData;

  static TinyKiteTheme of(BuildContext context) => TinyKiteThemeScope.of(context);
}

/// A default implementation of AppTheme
class DefaultTinyKiteTheme implements TinyKiteTheme {
  final Brightness brightness;
  final TinyKiteColors? _colorsOverride;
  final TinyKiteTypography? _typographyOverride;

  DefaultTinyKiteTheme({
    this.brightness = Brightness.light,
    TinyKiteColors? colors,
    TinyKiteTypography? typography,
  })  : _colorsOverride = colors,
        _typographyOverride = typography;

  @override
  TinyKiteColors get colors {
    final defaultColors = brightness == Brightness.light
        ? TinyKiteColors.light()
        : TinyKiteColors.dark();
    
    // If we have an override, we might want to merge it or just return it.
    // Since TinyKiteColors doesn't have a merge, we assume the override is complete 
    // OR the user used copyWith on the default before passing it in.
    // However, to be safe and support the "override" concept, if the user passed a full object, we use it.
    return _colorsOverride ?? defaultColors;
  }

  @override
  TinyKiteTypography get typography => _typographyOverride ?? TinyKiteTypography();

  @override
  ThemeData get themeData => ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
      surface: colors.background,
      onSurface: colors.onBackground,
    ),
    scaffoldBackgroundColor: colors.background,
    textTheme: typography.textTheme,
  );
}
