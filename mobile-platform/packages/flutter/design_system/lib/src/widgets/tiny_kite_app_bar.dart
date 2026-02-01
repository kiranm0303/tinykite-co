import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class TinyKiteAppBar extends StatelessWidget implements ObstructingPreferredSizeWidget {
  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final PreferredSizeWidget? bottom;
  final double? elevation;
  final bool centerTitle;

  const TinyKiteAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.backgroundColor,
    this.bottom,
    this.elevation,
    this.centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final isIos = !kIsWeb && Platform.isIOS;

    if (isIos) {
      return CupertinoNavigationBar(
        backgroundColor: backgroundColor,
        middle: title,
        leading: leading != null 
            ? Material(type: MaterialType.transparency, child: leading) 
            : null,
        trailing: actions != null && actions!.isNotEmpty
            ? Material(
                type: MaterialType.transparency,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: actions!,
                ),
              )
            : null,
        border: bottom != null
            ? const Border(bottom: BorderSide(color: Color(0x4C000000), width: 0.0)) // iOS style border
            : null,
      );
    }

    return AppBar(
      title: title,
      leading: leading,
      actions: actions,
      backgroundColor: backgroundColor,
      bottom: bottom,
      elevation: elevation,
      centerTitle: centerTitle,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));

  @override
  bool shouldFullyObstruct(BuildContext context) {
    final Color backgroundColor = this.backgroundColor ?? 
        (Theme.of(context).brightness == Brightness.dark ? Colors.black : Colors.white);
    return backgroundColor.alpha == 0xFF;
  }
}
