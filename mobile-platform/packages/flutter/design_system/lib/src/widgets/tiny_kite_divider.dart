import 'package:flutter/material.dart';

class TinyKiteDivider extends StatelessWidget {
  final Color? color;
  final double? height;

  const TinyKiteDivider({
    super.key,
    this.color,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: color,
      height: height,
    );
  }
}
