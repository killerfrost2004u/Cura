import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/accessibility/accessibility_cubit.dart';
import '../../../../core/widgets/cura_panel.dart';

class ProfilePreferences extends StatelessWidget {
  const ProfilePreferences(
      {super.key,
      required this.appearance,
      required this.locale,
      required this.onTheme,
      required this.onLanguage});
  final ThemeMode appearance;
  final String locale;
  final Future<void> Function(ThemeMode) onTheme;
  final Future<void> Function(String) onLanguage;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final theme = _Selector(
        title: t('Appearance', 'المظهر'),
        value: appearance,
        labels: {
          ThemeMode.dark: t('Dark', 'داكن'),
          ThemeMode.light: t('Light', 'فاتح'),
          ThemeMode.system: t('System', 'النظام')
        },
        onChanged: onTheme);
    final language = _Selector(
        title: t('Language', 'اللغة'),
        value: locale,
        labels: const {'en': 'English', 'ar': 'العربية'},
        onChanged: onLanguage);
    return LayoutBuilder(builder: (context, box) {
      if (box.maxWidth < MediaQuery.textScalerOf(context).scale(330)) {
        return Column(spacing: 12, children: [theme, language]);
      }
      return Row(
          spacing: 12,
          children: [Expanded(child: theme), Expanded(child: language)]);
    });
  }
}

class _Selector<T> extends StatelessWidget {
  const _Selector(
      {required this.title,
      required this.value,
      required this.labels,
      required this.onChanged});
  final String title;
  final T value;
  final Map<T, String> labels;
  final Future<void> Function(T) onChanged;
  @override
  Widget build(BuildContext context) {
    final large = context.watch<AccessibilityCubit>().state.largeTargets;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          ExcludeSemantics(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Semantics(
              label: title,
              child: InputDecorator(
                  decoration: InputDecoration(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 11),
                      constraints: BoxConstraints(minHeight: large ? 56 : 48)),
                  child: DropdownButtonHideUnderline(
                      child: DropdownButton<T>(
                          isExpanded: true,
                          value: value,
                          itemHeight: null,
                          items: [
                            for (final item in labels.entries)
                              DropdownMenuItem(
                                  value: item.key,
                                  child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                          minHeight: large ? 56 : 48),
                                      child: Align(
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: Text(item.value))))
                          ],
                          onChanged: (next) async {
                            if (next == null) return;
                            try {
                              await onChanged(next);
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(context.t(
                                            'Could not save. Please try again.',
                                            'تعذر الحفظ. حاول مرة أخرى.'))));
                              }
                            }
                          }))))
        ]);
  }
}
