import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/plan.dart';
import '../cubit/planner_cubit.dart';

extension PlannerLabels on BuildContext {
  String get language => Localizations.localeOf(this).languageCode;
  String dateLabel(DateTime d) =>
      DateFormat.MMMMEEEEd(language).format(d.toLocal());
  String shortDate(DateTime d) =>
      DateFormat.yMMMd(language).format(d.toLocal());
  String timeLabel(DateTime d) => (MediaQuery.alwaysUse24HourFormatOf(this)
          ? DateFormat.Hm(language)
          : DateFormat.jm(language))
      .format(d.toLocal());
  String number(int n) => NumberFormat('00', language).format(n);
  String entryName(PlanEntry e) => t(e.title, e.arabic ?? e.title);
  String categoryLabel(Category c) => switch (c) {
        Category.personal => t('Personal', 'شخصي'),
        Category.medication => t('Medication', 'دواء'),
        Category.wellness => t('Wellness', 'عافية')
      };
  String statusLabel(Progress s) => switch (s) {
        Progress.scheduled => t('Scheduled', 'مجدول'),
        Progress.completed => t('Completed', 'مكتمل'),
        Progress.snoozed => t('Snoozed', 'مؤجل')
      };
  void feedback(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class PlanPage extends StatelessWidget {
  const PlanPage({super.key, this.title, required this.content});
  final String? title;
  final List<Widget> Function(PlannerState, Plan) content;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlannerCubit>().state;
    final plan = state.plan;
    final home = title == null;
    final t = context.t;
    return Scaffold(
        body: SafeArea(
            child: Column(children: [
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(children: [
            if (!home)
              BackButton(onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(RouteNames.home);
                }
              }),
            Expanded(
                child: home
                    ? const CuraBrand()
                    : Semantics(
                        header: true,
                        child: Text(title!,
                            style: Theme.of(context).textTheme.headlineSmall))),
            if (home) ...[
              IconButton(
                  tooltip: t('Notifications', 'الإشعارات'),
                  onPressed: () => context.push(RouteNames.notifications),
                  icon: Badge(
                      isLabelVisible: state.unread > 0,
                      backgroundColor: context.curaMint,
                      textColor: context.curaBg,
                      label: Text('${state.unread}'),
                      child: const Icon(Icons.notifications_outlined))),
              IconButton(
                  tooltip: t('Sign out', 'تسجيل الخروج'),
                  onPressed: () => context.read<AuthCubit>().logout(),
                  icon: const Icon(Icons.logout))
            ]
          ])),
      if (state.busy)
        LinearProgressIndicator(semanticsLabel: t('Loading', 'جارٍ التحميل')),
      if (state.failed)
        Material(
            color: context.curaSurface2,
            child: Padding(
                padding: const EdgeInsets.all(10),
                child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    children: [
                      Semantics(
                          liveRegion: true,
                          child: Text(
                              t('Local data could not be saved or loaded.',
                                  'تعذر حفظ البيانات المحلية أو تحميلها.'),
                              style: TextStyle(color: context.curaDanger))),
                      AppButton(
                          label: t('Reload', 'إعادة التحميل'),
                          kind: ButtonKind.secondary,
                          onPressed: context.read<PlannerCubit>().load)
                    ]))),
      if (plan != null)
        Expanded(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Center(
                    child: ConstrainedBox(
                        constraints:
                            BoxConstraints(maxWidth: home ? 1170 : 720),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: home ? 20 : 12,
                            children: [
                              ...content(state, plan),
                              if (state.temporary)
                                Text(
                                    t('Secure storage unavailable. Changes are temporary.',
                                        'التخزين الآمن غير متاح. التغييرات مؤقتة.'),
                                    style: TextStyle(color: context.curaMuted))
                            ])))))
    ])));
  }
}

class PlanBadge extends StatelessWidget {
  const PlanBadge(this.text, {super.key, this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final tone = color ?? context.curaMint;
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
            color: Color.lerp(context.curaSurface, tone, .09),
            border: Border.all(color: Color.lerp(context.curaLine, tone, .28)!),
            borderRadius: BorderRadius.circular(30)),
        child: Text(text,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: tone)));
  }
}

class PlanIcon extends StatelessWidget {
  const PlanIcon(this.icon, this.tone, {super.key, this.size = 34});
  final IconData icon;
  final Color tone;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          color: Color.lerp(context.curaSurface, tone, .13),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Color.lerp(context.curaLine, tone, .23)!)),
      child: Icon(icon, size: 19, color: tone));
}

class PlanOptions<T> extends StatelessWidget {
  const PlanOptions(
      {super.key,
      required this.label,
      required this.value,
      required this.options,
      required this.change});
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> change;
  @override
  Widget build(BuildContext context) => Semantics(
      label: label,
      child: InputDecorator(
          decoration: InputDecoration(
              labelText: label,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
          child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                  isExpanded: true,
                  itemHeight: null,
                  value: value,
                  items: [
                    for (final o in options.entries)
                      DropdownMenuItem(
                          value: o.key,
                          child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              child: Text(o.value)))
                  ],
                  onChanged: (v) {
                    if (v != null) change(v);
                  }))));
}
