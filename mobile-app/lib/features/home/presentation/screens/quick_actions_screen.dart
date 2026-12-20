import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../reminders/domain/entities/plan.dart';
import '../../../reminders/presentation/cubit/planner_cubit.dart';
import '../../../reminders/presentation/widgets/plan_widgets.dart';
import '../../../settings/presentation/widgets/settings_panel.dart';

extension ShortcutDisplay on Shortcut {
  String? get route => switch (this) {
        Shortcut.chat => RouteNames.chat,
        Shortcut.apps => RouteNames.apps,
        Shortcut.reminders => RouteNames.reminders,
        Shortcut.timer => RouteNames.timer
      };
  String title(BuildContext c) => switch (this) {
        Shortcut.reminders => c.t('Set a reminder', 'ضبط تذكير'),
        Shortcut.timer => c.t('Focus timer', 'مؤقت التركيز'),
        Shortcut.chat => c.t('AI chat', 'محادثة المساعد'),
        Shortcut.apps => c.t('App control', 'التحكم بالتطبيقات')
      };
  String subtitle(BuildContext c) => switch (this) {
        Shortcut.reminders =>
          c.t('Keep track of what matters', 'تتبّع ما يهمك'),
        Shortcut.timer => c.t('Make time to focus', 'خصص وقتًا للتركيز'),
        Shortcut.chat =>
          c.t('Get help with everyday tasks', 'مساعدة في المهام اليومية'),
        Shortcut.apps =>
          c.t('Explore supported commands', 'استكشف الأوامر المدعومة')
      };
  Color tone(BuildContext c) => switch (this) {
        Shortcut.reminders => c.curaViolet,
        Shortcut.timer => c.curaMint,
        Shortcut.chat => c.curaCyan,
        Shortcut.apps => c.curaBlue
      };
  IconData get icon => switch (this) {
        Shortcut.reminders => Icons.notifications_outlined,
        Shortcut.timer => Icons.timer_outlined,
        Shortcut.chat => Icons.chat_bubble_outline,
        Shortcut.apps => Icons.apps
      };
}

class QuickActionsScreen extends StatelessWidget {
  const QuickActionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlannerCubit>();
    final t = context.t;
    return PlanPage(
        title: t('Quick actions', 'اختصارات'),
        content: (state, plan) {
          final order = plan.favorites;
          return [
            for (final action in [
              ...order,
              ...Shortcut.values.where((a) => !order.contains(a))
            ])
              SettingsPanel(children: [
                Row(spacing: 10, children: [
                  PlanIcon(action.icon, action.tone(context)),
                  Expanded(
                      child: Text(action.title(context),
                          style: const TextStyle(fontWeight: FontWeight.bold)))
                ]),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (action.route != null)
                    AppButton(
                        label: t('Open', 'فتح'),
                        onPressed: () => context.push(action.route!)),
                  AppButton(
                      label: order.contains(action)
                          ? t('Remove favorite', 'إزالة من المفضلة')
                          : t('Add favorite', 'إضافة إلى المفضلة'),
                      kind: ButtonKind.secondary,
                      onPressed:
                          state.busy ? null : () => cubit.favorite(action)),
                  if (order.contains(action)) ...[
                    IconButton(
                        tooltip:
                            '${t("Move up", "تحريك للأعلى")} ${action.title(context)}',
                        icon: const Icon(Icons.arrow_upward),
                        onPressed: state.busy || order.first == action
                            ? null
                            : () => cubit.move(action, -1)),
                    IconButton(
                        tooltip:
                            '${t("Move down", "تحريك للأسفل")} ${action.title(context)}',
                        icon: const Icon(Icons.arrow_downward),
                        onPressed: state.busy || order.last == action
                            ? null
                            : () => cubit.move(action, 1))
                  ]
                ])
              ])
          ];
        });
  }
}

class FavoriteTile extends StatelessWidget {
  const FavoriteTile(this.action, {super.key});
  final Shortcut action;
  @override
  Widget build(BuildContext context) => Material(
      color: context.curaSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: context.curaLine)),
      child: InkWell(
          onTap: () {
            if (action.route != null) {
              context.push(action.route!);
            } else {
              context.feedback(context.t(
                  'This shortcut is unavailable in the local preview.',
                  'هذا الاختصار غير متاح في المعاينة المحلية.'));
            }
          },
          child: Container(
              constraints: const BoxConstraints(minHeight: 103),
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 13),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          PlanIcon(action.icon, action.tone(context), size: 31),
                          Icon(Icons.chevron_right,
                              size: 16, color: context.curaMuted)
                        ]),
                    Text(action.title(context),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(action.subtitle(context),
                        style:
                            TextStyle(fontSize: 13, color: context.curaMuted))
                  ]))));
}
