// lib/widgets/onboarding/icon_circle.dart
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
// ignore: unused_import
import 'package:flutter_application_1/theme/color_extensions.dart';

class IconCircle extends StatelessWidget {
  final IconData icon;
  final double size;

  const IconCircle({
    super.key,
    required this.icon,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppThemeColors>()!;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: colors.buttonGradient,
        boxShadow: [
          BoxShadow(
            color: colors.accent.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        icon,
        size: size * 0.45,
        color: Colors.white,
      ),
    );
  }
}
