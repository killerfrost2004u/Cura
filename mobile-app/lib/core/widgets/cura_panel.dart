import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

extension CuraLanguage on BuildContext {
  String t(String en, String ar) =>
      Localizations.localeOf(this).languageCode == 'ar' ? ar : en;
}

class CuraPanel extends StatelessWidget {
  const CuraPanel({super.key, required this.children, this.centered = false});
  final List<Widget> children;
  final bool centered;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Scaffold(
        body: SafeArea(
            child: Center(
                child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                        width: 480,
                        padding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: centered ? 24 : 16),
                        decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius:
                                BorderRadius.circular(AppColors.radiusPanel),
                            border: Border.all(color: c.outline)),
                        child: Material(
                            type: MaterialType.transparency,
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: centered
                                    ? CrossAxisAlignment.center
                                    : CrossAxisAlignment.stretch,
                                spacing: centered ? 10 : 12,
                                children: children)))))));
  }
}

class CuraBrand extends StatelessWidget {
  const CuraBrand({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Semantics(
        header: true,
        label: 'CURA V2',
        excludeSemantics: true,
        child: Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.keyboard_command_key,
                      size: 20, color: AppColors.ink)),
              const Text('CURA',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.1,
                      fontFamily: 'Inter')),
              Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 2, horizontal: 5),
                  decoration: BoxDecoration(
                      border: Border.all(color: c.outline),
                      borderRadius: BorderRadius.circular(6)),
                  child: Text('V2',
                      style: TextStyle(
                          fontFamily: 'Inter',
                          color: c.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)))
            ]));
  }
}

class TourCopy extends StatelessWidget {
  const TourCopy(this.heading, this.body, {super.key});
  final String heading, body;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Semantics(
          liveRegion: true,
          child: Column(spacing: 19, children: [
            Semantics(
                header: true,
                child: Text(heading,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall)),
            Text(body, textAlign: TextAlign.center)
          ])));
}
