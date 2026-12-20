import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../settings/presentation/widgets/settings_panel.dart';
import '../../domain/entities/plan.dart';
import '../cubit/planner_cubit.dart';
import '../widgets/plan_widgets.dart';
import '../widgets/entry_editor.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key, this.schedule = false});
  final bool schedule;
  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  int filter = -1;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final days = widget.schedule ? context.watch<ScheduleCubit>() : null;
    final cubit = context.read<PlannerCubit>();
    final kind = widget.schedule ? EntryKind.event : EntryKind.reminder;
    final categories = {
      for (final c in Category.values) c.index: context.categoryLabel(c)
    };
    return PlanPage(
        title: widget.schedule
            ? t('Daily schedule', 'الجدول اليومي')
            : t('Reminders', 'التذكيرات'),
        content: (state, plan) {
          final items = plan.items(kind,
              day: days?.state,
              category: filter < 0 ? null : Category.values[filter]);
          Future<void> edit([PlanEntry? item]) async {
            final result = await showDialog<String>(
                context: context,
                builder: (_) => EntryEditor(
                    cubit: cubit,
                    day: days?.state ?? state.now,
                    kind: kind,
                    original: item));
            if (context.mounted && result != null) {
              context.feedback(result);
            }
          }

          return [
            if (days != null)
              SettingsPanel(children: [
                Row(children: [
                  IconButton(
                      tooltip: t('Previous day', 'اليوم السابق'),
                      icon: const Icon(Icons.chevron_left),
                      onPressed: days.state.isAfter(ScheduleCubit.firstDay)
                          ? () => days.shift(-1)
                          : null),
                  Expanded(
                      child: Text(context.dateLabel(days.state),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold))),
                  IconButton(
                      tooltip: t('Next day', 'اليوم التالي'),
                      icon: const Icon(Icons.chevron_right),
                      onPressed: days.state.isBefore(ScheduleCubit.lastDay)
                          ? () => days.shift(1)
                          : null)
                ]),
                AppButton(
                    kind: ButtonKind.secondary,
                    label: t('Jump to date', 'انتقل إلى تاريخ'),
                    icon: Icons.date_range,
                    onPressed: () async {
                      final selected = await pickDay(context, days.state);
                      if (selected != null && !days.isClosed) {
                        days.jump(selected);
                      }
                    })
              ])
            else
              PlanOptions(
                  label: t('Category filter', 'تصفية حسب الفئة'),
                  value: filter,
                  options: {
                    -1: t('All categories', 'كل الفئات'),
                    ...categories
                  },
                  change: (v) => setState(() => filter = v)),
            Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  Text(
                      '${t("Scheduled items", "العناصر المجدولة")} · ${items.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  AppButton(
                      label: t('Add', 'إضافة'),
                      icon: Icons.add,
                      onPressed: state.busy ? null : () => edit())
                ]),
            if (items.isEmpty)
              SettingsPanel(children: [
                Text(t('Nothing scheduled here yet.',
                    'لا توجد عناصر مجدولة هنا بعد.'))
              ]),
            for (final item in items)
              SettingsPanel(children: [
                Row(spacing: 10, children: [
                  PlanIcon(
                      widget.schedule
                          ? Icons.calendar_month_outlined
                          : Icons.notifications_outlined,
                      context.curaMint),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(context.entryName(item),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(
                            [
                              if (!widget.schedule)
                                context.shortDate(item.local),
                              context.timeLabel(item.local),
                              context.categoryLabel(item.category),
                              if (item.high) t('High priority', 'أولوية عالية')
                            ].join(' · '),
                            style: TextStyle(color: context.curaMuted))
                      ]))
                ]),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  PlanBadge(context.statusLabel(item.progress),
                      color: item.progress == Progress.snoozed
                          ? context.curaCyan
                          : context.curaMint),
                  if (!item.done &&
                      item.utc.isBefore(state.now) &&
                      !widget.schedule)
                    PlanBadge(t('Overdue', 'متأخر'), color: context.curaDanger)
                ]),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (!widget.schedule) ...[
                    AppButton(
                        kind: ButtonKind.secondary,
                        label: item.done
                            ? t('Undo', 'تراجع')
                            : t('Complete', 'إكمال'),
                        icon: item.done ? Icons.undo : Icons.check,
                        onPressed:
                            state.busy ? null : () => cubit.complete(item)),
                    if (!item.done)
                      AppButton(
                          kind: ButtonKind.secondary,
                          label: t('Snooze 10 min', 'تأجيل ١٠ دقائق'),
                          onPressed:
                              state.busy ? null : () => cubit.snooze(item))
                  ],
                  AppButton(
                      kind: ButtonKind.secondary,
                      label: t('Edit', 'تعديل'),
                      onPressed: state.busy ? null : () => edit(item))
                ])
              ])
          ];
        });
  }
}
