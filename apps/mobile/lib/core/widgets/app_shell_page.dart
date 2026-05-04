import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

class AppShellPage extends StatelessWidget {
  const AppShellPage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      body: SafeArea(
        child: Container(
          color: AppColors.background,
          child: child,
        ),
      ),
    );
  }
}
