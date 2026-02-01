import 'package:flutter/widgets.dart';

class TinyKiteIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double? size;

  const TinyKiteIcon(this.icon, {
    super.key,
    this.color,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: color,
      size: size,
    );
  }
}
