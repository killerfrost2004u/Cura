import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../focus/presentation/focus_cubit.dart';
import '../../../focus/presentation/timer_screen.dart';
import '../widgets/adhd_page.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final count = context.select((FocusCubit c) =>
        c.state.failed ? null : c.state.timer?.sessions.length);
    final text = Theme.of(context).textTheme;
    Widget metric(int n) => Semantics(
        liveRegion: true,
        child: Text('$n',
            style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800)));
    return AdhdPage(
        title: l.progressTitle,
        content: (_, __, w) {
          final total = w.tasks.length;
          final ratio = total == 0 ? 0.0 : w.completed / total;
          return [
            Text(l.progressPeriod),
            TaskPanel([
              metric(w.completed),
              Text(l.progressTasks, style: text.titleMedium),
              Text('${w.completed} / $total · ${(100 * ratio).round()}%',
                  textDirection: TextDirection.ltr),
              LinearProgressIndicator(
                  value: ratio,
                  minHeight: 10,
                  color: context.curaMint,
                  backgroundColor: context.curaSurface3,
                  borderRadius: BorderRadius.circular(8),
                  semanticsLabel: l.progressTasks)
            ]),
            if (count == null)
              const TimerStatus()
            else
              TaskPanel([
                metric(count),
                Text(l.sessionTotal, style: text.titleMedium),
                Text(l.progressRest)
              ])
          ];
        });
  }
}
