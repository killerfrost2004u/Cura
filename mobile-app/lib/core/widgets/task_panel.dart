import 'package:flutter/material.dart';
import '../theme/app_theme_colors.dart';

class TaskPanel extends StatelessWidget {
  const TaskPanel(this.children, {this.center = false, super.key});
  final List<Widget> children;
  final bool center;
  @override
  Widget build(BuildContext context) => Material(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: context.curaLine)),
      color: context.curaSurface,
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: center
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.stretch,
              spacing: 10,
              children: children)));
}
