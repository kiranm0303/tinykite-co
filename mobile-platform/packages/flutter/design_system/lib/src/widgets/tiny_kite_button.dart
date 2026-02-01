import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum TinyKiteButtonVariant {
  primary,
  secondary,
  text,
  outline,
}

class TinyKiteButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final TinyKiteButtonVariant variant;
  final Widget? icon;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const TinyKiteButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = TinyKiteButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isIos = !kIsWeb && Platform.isIOS;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (isIos) {
      // Cupertino implementation
      return CupertinoButton(
        onPressed: onPressed,
        color: variant == TinyKiteButtonVariant.primary ? (backgroundColor ?? CupertinoColors.activeBlue) : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 8)],
            Text(
              text,
              style: TextStyle(
                color: foregroundColor ?? (variant == TinyKiteButtonVariant.primary ? CupertinoColors.white : CupertinoColors.activeBlue),
              ),
            ),
          ],
        ),
      );
    }

    // Material implementation
    switch (variant) {
      case TinyKiteButtonVariant.primary:
        if (icon != null) {
          return ElevatedButton.icon(
            onPressed: onPressed,
            icon: icon!,
            label: Text(text),
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor,
            ),
          );
        }
        return ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
          ),
          child: Text(text),
        );
      case TinyKiteButtonVariant.secondary:
      case TinyKiteButtonVariant.outline:
        if (icon != null) {
          return OutlinedButton.icon(
            onPressed: onPressed,
            icon: icon!,
            label: Text(text),
            style: OutlinedButton.styleFrom(
              foregroundColor: foregroundColor,
              side: backgroundColor != null ? BorderSide(color: backgroundColor!) : null,
            ),
          );
        }
        return OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: foregroundColor,
            side: backgroundColor != null ? BorderSide(color: backgroundColor!) : null,
          ),
          child: Text(text),
        );
      case TinyKiteButtonVariant.text:
        return TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: foregroundColor,
          ),
          child: Text(text),
        );
    }
  }
}
