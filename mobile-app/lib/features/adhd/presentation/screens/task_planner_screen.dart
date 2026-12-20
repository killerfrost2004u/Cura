import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/normal_page.dart';
import '../../../reminders/presentation/widgets/plan_widgets.dart'
    show PlanIcon;
import '../widgets/adhd_page.dart';
import '../widgets/task_editor.dart';

class TaskPlannerScreen extends StatelessWidget {
  const TaskPlannerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdhdPage(
        title: l.taskPlanner,
        content: (c, s, w) => [
              Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Text('${l.taskItems} · ${w.tasks.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    AppButton(
                        label: l.taskAdd,
                        icon: Icons.add,
                        onPressed:
                            s.busy ? null : () => showTaskEditor(context, c))
                  ]),
              if (w.tasks.isEmpty)
                TaskPanel([Text(l.taskEmpty, textAlign: TextAlign.center)]),
              for (final t in w.scheduled)
                TaskPanel(key: ValueKey(t.id), [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    PlanIcon(Icons.notifications_none, context.curaViolet),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.label(l.localeName == 'ar'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold)),
                                Text(
                                    '${t.minutes} ${l.taskMin} · ${t.high ? l.taskHighPriority : categories(l)[t.category]}',
                                    style: TextStyle(color: context.curaMuted))
                              ]),
                          Semantics(
                              liveRegion: true,
                              child: CuraBadge(
                                  t.done ? l.taskCompleted : l.taskScheduled,
                                  context.curaMint))
                        ]))
                  ]),
                  if (t.steps.isNotEmpty) Text(t.steps),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    AppButton(
                        label: t.done ? l.taskUndo : l.taskComplete,
                        icon: Icons.check,
                        kind: ButtonKind.secondary,
                        onPressed: s.busy
                            ? null
                            : () => c.submit(c.actions.changeTask(t.id))),
                    AppButton(
                        label: l.taskEdit,
                        kind: ButtonKind.secondary,
                        onPressed:
                            s.busy ? null : () => showTaskEditor(context, c, t))
                  ])
                ])
            ]);
  }
}
