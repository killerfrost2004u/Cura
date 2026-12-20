import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../../core/widgets/normal_page.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/widgets/settings_panel.dart';
import '../../domain/app_commands.dart';
import '../cubit/app_control_cubit.dart';

class AppControlScreen extends StatelessWidget {
  const AppControlScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<AppControlCubit>();
    final state = cubit.state;
    (String, String) copy(SupportedApp app) => switch (app) {
          SupportedApp.spotify => ('Spotify', t('Play music', 'شغّل الموسيقى')),
          SupportedApp.whatsApp => (
              'WhatsApp',
              t('Open conversations', 'افتح المحادثات')
            ),
          SupportedApp.maps => (
              t('Maps', 'الخرائط'),
              t('Show my neighborhood', 'اعرض الحي')
            ),
          SupportedApp.calendar => (
              t('Calendar', 'التقويم'),
              t('Show today’s schedule', 'اعرض جدول اليوم')
            ),
          SupportedApp.mini => (
              'CURA Mini',
              t('Preview device controls', 'اعرض عناصر تحكم الجهاز')
            ),
        };
    final matches = cubit.matches((app) {
      final (name, command) = copy(app);
      return '$name $command';
    });
    final result = state.result;
    final feedback = result == null
        ? ''
        : result == SupportedApp.mini
            ? t('CURA Mini device preview is unavailable. No command was sent.',
                'معاينة جهاز CURA Mini غير متاحة. لم يُرسل أي أمر.')
            : t('${copy(result).$1} is not connected. No command was sent.',
                'تطبيق ${copy(result).$1} غير متصل. لم يُرسل أي أمر.');
    return NormalPage(
        title: AppLocalizations.of(context).appControl,
        children: [
          Text(
              t('Supported commands preview, not a list of installed apps.',
                  'معاينة للأوامر المدعومة وليست قائمة بالتطبيقات المثبتة.'),
              style: TextStyle(color: context.curaMuted)),
          LayoutBuilder(builder: (context, box) {
            final fields = <Widget>[
              TextFormField(
                  initialValue: state.query,
                  onChanged: cubit.search,
                  decoration: InputDecoration(
                      labelText: t('Search apps', 'ابحث عن تطبيق'),
                      prefixIcon: const Icon(Icons.search))),
              DropdownButtonFormField<int>(
                  initialValue:
                      state.category == null ? 0 : state.category!.index + 1,
                  isExpanded: true,
                  itemHeight: null,
                  decoration:
                      InputDecoration(labelText: t('Category', 'الفئة')),
                  items: [
                    for (final (i, title) in [
                      t('All', 'الكل'),
                      t('Media', 'الوسائط'),
                      t('Messaging', 'المراسلة'),
                      t('Utilities', 'الأدوات')
                    ].indexed)
                      DropdownMenuItem(value: i, child: Text(title))
                  ],
                  onChanged: (i) => cubit.filter(
                      i == null || i == 0 ? null : AppCategory.values[i - 1])),
            ];
            if (box.maxWidth < MediaQuery.textScalerOf(context).scale(460)) {
              return Column(spacing: 14, children: fields);
            }
            return Row(
                spacing: 12,
                children: [for (final field in fields) Expanded(child: field)]);
          }),
          if (matches.isEmpty)
            Semantics(
                liveRegion: true,
                child: Text(t('No matching apps.', 'لا توجد تطبيقات مطابقة.'))),
          for (final item in matches)
            Builder(builder: (context) {
              final (name, command) = copy(item.app);
              final preview = item.app == SupportedApp.calendar ||
                  item.app == SupportedApp.mini;
              return SettingsPanel(children: [
                LayoutBuilder(builder: (context, box) {
                  final details = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(name,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text('“$command”',
                            style: TextStyle(color: context.curaMuted))
                      ]);
                  final action = Semantics(
                      label: name,
                      child: AppButton(
                          label: preview
                              ? t('Open preview', 'افتح المعاينة')
                              : t('Test command', 'جرّب الأمر'),
                          kind: ButtonKind.secondary,
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            if (cubit.test(item.app) ==
                                AppCommandResult.schedule) {
                              context.push(RouteNames.schedule);
                            }
                          }));
                  return box.maxWidth <
                          MediaQuery.textScalerOf(context).scale(305)
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [details, action])
                      : Row(spacing: 10, children: [
                          Expanded(child: details),
                          Flexible(child: action)
                        ]);
                }),
                if (result == item.app)
                  Semantics(
                      liveRegion: true,
                      child: Text(feedback,
                          style: TextStyle(color: context.curaMuted)))
              ]);
            })
        ]);
  }
}
