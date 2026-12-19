import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../reminders/domain/entities/plan.dart';
import '../../../reminders/presentation/cubit/planner_cubit.dart';
import '../../../reminders/presentation/widgets/plan_widgets.dart';
import '../../../settings/presentation/widgets/settings_panel.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String filter = 'all';

  (String, String) copy(BuildContext context, Notice notice) {
    final t = context.t;
    final entry = notice.entry;
    if (entry != null) {
      final status = notice.due
          ? t('Due now', 'حان الموعد')
          : context.statusLabel(entry.progress);
      return (
        context.entryName(entry),
        '$status · ${context.shortDate(entry.local)} · ${context.timeLabel(entry.local)}'
      );
    }
    return switch (notice.category) {
      NoticeCategory.reminders => (
          t('Your morning reminder is ready', 'تذكير الصباح جاهز'),
          t('Check your daily reminders.', 'راجع تذكيراتك اليومية.')
        ),
      NoticeCategory.devices => (
          t('CURA Mini connection preview', 'معاينة اتصال CURA Mini'),
          t('Simulated device update.', 'تحديث محاكى للجهاز.')
        ),
      NoticeCategory.privacy => (
          t('Review location preferences', 'راجع تفضيلات الموقع'),
          t('You control what is shared.', 'يمكنك التحكم بما تتم مشاركته.')
        )
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.read<PlannerCubit>();
    final labels = {
      'all': t('All', 'الكل'),
      'reminders': t('Reminders', 'تذكيرات'),
      'devices': t('Devices', 'الأجهزة'),
      'privacy': t('Privacy', 'الخصوصية'),
      'unread': t('Unread', 'غير مقروء')
    };
    return PlanPage(
        title: t('Notifications', 'الإشعارات'),
        content: (state, plan) {
          final notices = state.notices
              .where((n) =>
                  filter == 'all' ||
                  n.category.name == filter ||
                  filter == 'unread' && !plan.read.contains(n.id))
              .toList();
          Widget tile(Notice n) {
            final (title, body) = copy(context, n);
            final read = plan.read.contains(n.id);
            return SettingsPanel(children: [
              Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PlanBadge(labels[n.category.name]!,
                        color: context.curaCyan),
                    Semantics(
                        toggled: read,
                        label: title,
                        child: AppButton(
                            label: read
                                ? t('Read', 'مقروء')
                                : t('Mark read', 'تمييز كمقروء'),
                            kind: ButtonKind.secondary,
                            icon: read ? Icons.done_all : null,
                            onPressed: state.busy
                                ? null
                                : () => cubit.toggleRead(n.id)))
                  ]),
              Text(title,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: read ? FontWeight.w500 : FontWeight.bold)),
              Text(body, style: TextStyle(color: context.curaMuted))
            ]);
          }

          return [
            Text(
                t('In-app preview only. No push or background notifications.',
                    'معاينة داخل التطبيق فقط. لا تُرسل إشعارات فورية أو في الخلفية.'),
                style: TextStyle(color: context.curaMuted)),
            PlanOptions(
                label: t('Notification filter', 'تصفية الإشعارات'),
                value: filter,
                options: labels,
                change: (v) => setState(() => filter = v)),
            Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                    label: t('Mark all as read', 'تمييز الكل كمقروء'),
                    kind: ButtonKind.secondary,
                    onPressed: state.busy || state.unread == 0
                        ? null
                        : cubit.markAllRead)),
            if (notices.isEmpty)
              SettingsPanel(children: [
                Text(t('No matching notifications.', 'لا توجد إشعارات مطابقة.'))
              ]),
            for (final n in notices) tile(n)
          ];
        });
  }
}
