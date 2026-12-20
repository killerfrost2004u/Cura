import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';
import '../router/route_names.dart';
import '../theme/app_theme_colors.dart';
import 'cura_panel.dart';

class NormalPage extends StatelessWidget {
  const NormalPage({required this.title, required this.children, super.key});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) =>
      ModePage(title: title, children: children);
}

class ModePage extends StatelessWidget {
  const ModePage(
      {required this.title,
      required this.children,
      this.adhd = false,
      this.root = false,
      super.key});
  final String title;
  final List<Widget> children;
  final bool adhd, root;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
        child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: adhd ? 12 : 14,
                        children: [
                          Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (root)
                                  Text(l.appTitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: context.curaMint))
                                else
                                  BackButton(onPressed: () {
                                    if (context.canPop()) {
                                      context.pop();
                                    } else {
                                      context.go(RouteNames.home);
                                    }
                                  }),
                                IconButton(
                                    tooltip: l.openSettings,
                                    onPressed: () =>
                                        context.push(RouteNames.settings),
                                    icon: const Icon(Icons.settings_outlined))
                              ]),
                          if (adhd)
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 7,
                                children: [
                                  CuraBadge(l.adhdMode, context.curaViolet),
                                  Semantics(
                                      header: true,
                                      child: Text(title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall
                                              ?.copyWith(
                                                  fontWeight: FontWeight.bold)))
                                ])
                          else
                            Wrap(
                                spacing: 10,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  CuraBadge(
                                      context.t('Normal mode', 'الوضع العادي'),
                                      context.curaMint),
                                  Semantics(
                                      header: true,
                                      child: Text(title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall))
                                ]),
                          ...children
                        ])))));
  }
}

class CuraBadge extends StatelessWidget {
  const CuraBadge(this.label, this.color, {super.key});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: .32))),
      child: Text(label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color:
                  MediaQuery.highContrastOf(context) ? context.curaText : color,
              fontWeight: FontWeight.w700)));
}
