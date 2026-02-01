import 'package:flutter/material.dart';

enum TinyKiteTagType {
  primary,
  success,
  warning,
  error,
  info,
  neutral,
}

class TinyKiteTag extends StatelessWidget {
  final String label;
  final TinyKiteTagType type;
  final VoidCallback? onDeleted;
  final VoidCallback? onTap;
  final IconData? icon;

  const TinyKiteTag({
    super.key,
    required this.label,
    this.type = TinyKiteTagType.neutral,
    this.onDeleted,
    this.onTap,
    this.icon,
  });

  Color _getBackgroundColor(BuildContext context, TinyKiteTagType type) {
    final theme = Theme.of(context);
    switch (type) {
      case TinyKiteTagType.primary:
        return theme.colorScheme.primaryContainer;
      case TinyKiteTagType.success:
        return Colors.green.shade100;
      case TinyKiteTagType.warning:
        return Colors.orange.shade100;
      case TinyKiteTagType.error:
        return theme.colorScheme.errorContainer;
      case TinyKiteTagType.info:
        return Colors.blue.shade100;
      case TinyKiteTagType.neutral:
        return theme.colorScheme.surfaceVariant;
    }
  }

  Color _getForegroundColor(BuildContext context, TinyKiteTagType type) {
    final theme = Theme.of(context);
    switch (type) {
      case TinyKiteTagType.primary:
        return theme.colorScheme.onPrimaryContainer;
      case TinyKiteTagType.success:
        return Colors.green.shade900;
      case TinyKiteTagType.warning:
        return Colors.orange.shade900;
      case TinyKiteTagType.error:
        return theme.colorScheme.onErrorContainer;
      case TinyKiteTagType.info:
        return Colors.blue.shade900;
      case TinyKiteTagType.neutral:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _getBackgroundColor(context, type);
    final fgColor = _getForegroundColor(context, type);

    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: fgColor),
          const SizedBox(width: 4),
        ],
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: fgColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        if (onDeleted != null) ...[
          const SizedBox(width: 4),
          InkWell(
            onTap: onDeleted,
            child: Icon(Icons.close, size: 14, color: fgColor),
          ),
        ],
      ],
    );

    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: content,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: content,
    );
  }
}
