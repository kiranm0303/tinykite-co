import 'package:flutter/widgets.dart';
import 'tiny_kite_theme.dart';

class TinyKiteThemeScope extends InheritedWidget {
  final TinyKiteTheme theme;

  const TinyKiteThemeScope({
    super.key,
    required this.theme,
    required super.child,
  });

  static TinyKiteTheme of(BuildContext context) {
    final TinyKiteThemeScope? result = context.dependOnInheritedWidgetOfExactType<TinyKiteThemeScope>();
    if (result != null) {
      return result.theme;
    }
    
    // Fallback to default theme based on platform brightness if no scope is found
    final brightness = MediaQuery.of(context).platformBrightness;
    return DefaultTinyKiteTheme(brightness: brightness);
  }

  @override
  bool updateShouldNotify(TinyKiteThemeScope oldWidget) {
    return theme != oldWidget.theme;
  }
}
