import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'tiny_kite_colors.dart';
import 'tiny_kite_theme.dart';
import 'tiny_kite_theme_scope.dart';
import 'tiny_kite_typography.dart';

class TinyKiteThemeProvider extends StatefulWidget {
  final Widget child;
  final ThemeMode themeMode;
  final TinyKiteColors? colorsOverride;
  final TinyKiteTypography? typographyOverride;

  const TinyKiteThemeProvider({
    super.key,
    required this.child,
    this.themeMode = ThemeMode.system,
    this.colorsOverride,
    this.typographyOverride,
  });

  @override
  State<TinyKiteThemeProvider> createState() => _TinyKiteThemeProviderState();
}

class _TinyKiteThemeProviderState extends State<TinyKiteThemeProvider> with WidgetsBindingObserver {
  late Brightness _platformBrightness;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _platformBrightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    setState(() {
      _platformBrightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Brightness effectiveBrightness;
    switch (widget.themeMode) {
      case ThemeMode.system:
        effectiveBrightness = _platformBrightness;
        break;
      case ThemeMode.light:
        effectiveBrightness = Brightness.light;
        break;
      case ThemeMode.dark:
        effectiveBrightness = Brightness.dark;
        break;
    }

    final theme = DefaultTinyKiteTheme(
      brightness: effectiveBrightness,
      colors: widget.colorsOverride,
      typography: widget.typographyOverride,
    );

    return TinyKiteThemeScope(
      theme: theme,
      child: widget.child,
    );
  }
}
