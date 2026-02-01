import 'package:flutter/material.dart';
import '../../design_system.dart';

class TinyKiteIconCircle extends StatelessWidget {
  final IconData icon;
  final double size;

  const TinyKiteIconCircle({
    super.key,
    required this.icon,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TinyKiteTheme.of(context).colors;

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
