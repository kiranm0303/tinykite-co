import 'package:flutter/material.dart';
import '../../design_system.dart';

class TinyKiteGradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  const TinyKiteGradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = TinyKiteTheme.of(context).colors;
    final isEnabled = onPressed != null && !isLoading;

    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: isEnabled ? colors.buttonGradient : null,
        color: isEnabled ? null : colors.onSurface.withValues(alpha: 0.1), // Fallback for disabled
        borderRadius: BorderRadius.circular(16),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: colors.accent.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        text,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isEnabled ? Colors.white : colors.placeholder,
                        ),
                      ),
                      if (icon != null) ...[
                        const SizedBox(width: 8),
                        Icon(
                          icon,
                          size: 20,
                          color: isEnabled ? Colors.white : colors.placeholder,
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
