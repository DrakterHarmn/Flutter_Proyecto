import 'dart:ui';

import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.bottom,
  });
  final Widget title;
  final Widget? leading;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  @override
  Size get preferredSize =>
      Size.fromHeight(56 + (bottom?.preferredSize.height ?? 0));
  @override
  Widget build(BuildContext context) => ClipRect(
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: AppBar(
        title: title,
        leading: leading,
        actions: actions,
        bottom: bottom,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor
            .withValues(alpha: .82),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
    ),
  );
}
