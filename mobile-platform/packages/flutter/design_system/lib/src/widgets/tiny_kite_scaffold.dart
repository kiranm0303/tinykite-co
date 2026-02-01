import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class TinyKiteScaffold extends StatelessWidget {
  final Widget body;
  final Color? backgroundColor;
  final String? title;
  final PreferredSizeWidget? appBar;

  const TinyKiteScaffold({
    super.key,
    required this.body,
    this.backgroundColor,
    this.title,
    this.appBar,
  });

  @override
  Widget build(BuildContext context) {
    // Simple platform check logic
    final isIos = !kIsWeb && Platform.isIOS;

    if (isIos) {
      return CupertinoPageScaffold(
        backgroundColor: backgroundColor,
        navigationBar: appBar as ObstructingPreferredSizeWidget? ?? 
          (title != null ? CupertinoNavigationBar(middle: Text(title!)) : null),
        child: SafeArea(
          child: Material(
            type: MaterialType.transparency,
            child: body,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar ?? (title != null ? AppBar(title: Text(title!)) : null),
      body: SafeArea(child: body),
    );
  }
}
