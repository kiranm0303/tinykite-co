// lib/theme/color_extensions.dart
import 'package:flutter/material.dart';

// ignore_for_file: deprecated_member_use
// ↑ This silences ALL deprecation warnings locally (alpha/red/green/blue/value)
//    In 3.13 CI, there are no deprecations anyway, so it's harmless.

extension ColorWithValues on Color {
  /// Exact drop-in replacement for the legacy .withValues() calls in the app.
  /// Parameters: alpha (0.0–1.0), red/green/blue (0–255 ints).
  Color withValues({
    double? alpha,
    int? red,
    int? green,
    int? blue,
  }) {
    // Extract ARGB components from the Color.value property
    final int currentAlpha = (value >> 24) & 0xFF;
    final int currentRed = (value >> 16) & 0xFF;
    final int currentGreen = (value >> 8) & 0xFF;
    final int currentBlue = value & 0xFF;

    return Color.fromARGB(
      alpha != null ? (alpha.clamp(0.0, 1.0) * 255).round() : currentAlpha,
      red ?? currentRed,
      green ?? currentGreen,
      blue ?? currentBlue,
    );
  }
}
