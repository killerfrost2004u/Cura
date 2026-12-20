import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme_colors.dart';

class CuraWave extends StatefulWidget {
  const CuraWave({this.active = false, super.key});
  final bool active;
  @override
  State<CuraWave> createState() => _CuraWaveState();
}

class _CuraWaveState extends State<CuraWave>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300));
  void sync() {
    if (!widget.active ||
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      controller.reset();
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(CuraWave oldWidget) {
    super.didUpdateWidget(oldWidget);
    sync();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: SizedBox(
          height: 41,
          child: Center(
              child: AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) => Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 3,
                          children: [
                            for (final (i, h) in const [
                              4,
                              7,
                              12,
                              19,
                              10,
                              26,
                              15,
                              32,
                              22,
                              38,
                              20,
                              29,
                              13,
                              21,
                              10,
                              15,
                              7,
                              4,
                              8,
                              4,
                              2
                            ].indexed)
                              Container(
                                  width: 2,
                                  height: h *
                                      (controller.isAnimating
                                          ? .74 +
                                              .44 *
                                                  sin(controller.value *
                                                          2 *
                                                          pi +
                                                      i * .343)
                                          : 1.0),
                                  decoration: BoxDecoration(
                                      color: context.curaCyan
                                          .withValues(alpha: .65),
                                      borderRadius: BorderRadius.circular(3)))
                          ])))));
}
