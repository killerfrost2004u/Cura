import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/normal_page.dart';
import '../../../reminders/presentation/widgets/plan_widgets.dart'
    show PlanIcon;
import '../widgets/adhd_page.dart';

class CurrentTaskScreen extends StatelessWidget {
  const CurrentTaskScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdhdPage(
        title: l.currentTask,
        root: true,
        content: (c, s, w) {
          final task = w.current;
          final progress =
              '${w.completed} / ${w.tasks.length} ${l.tasksCompleted}';
          return [
            TaskPanel([
              CuraBadge(l.oneThing, context.curaViolet),
              PlanIcon(Icons.access_time, context.curaViolet, size: 40),
              Semantics(
                  liveRegion: true,
                  header: true,
                  child: Text(task?.label(l.localeName == 'ar') ?? l.caughtUp,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold))),
              Text(
                  task != null && task.steps.trim().isNotEmpty
                      ? task.steps
                      : l.smallStep,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.curaMuted)),
              if (task != null) ...[
                AppButton(
                    label: s.running == task.id ? l.pauseTask : l.startTask,
                    onPressed: s.busy ? null : c.toggleRunning),
                AppButton(
                    label: l.completeTask,
                    kind: ButtonKind.secondary,
                    onPressed: s.busy
                        ? null
                        : () => c.submit(c.actions.changeTask(task.id)))
              ]
            ], center: true),
            TaskPanel([
              Semantics(
                  liveRegion: true,
                  child: Text(progress,
                      style: const TextStyle(fontWeight: FontWeight.bold))),
              ExcludeSemantics(
                  child: LinearProgressIndicator(
                      value: w.tasks.isEmpty ? 0 : w.completed / w.tasks.length,
                      minHeight: 10,
                      color: context.curaMint,
                      backgroundColor: context.curaSurface3,
                      borderRadius: BorderRadius.circular(8)))
            ]),
            AppButton(
                label: l.navModes,
                kind: ButtonKind.ghost,
                onPressed: () => context.push(RouteNames.modes)),
          ];
        });
  }
}
