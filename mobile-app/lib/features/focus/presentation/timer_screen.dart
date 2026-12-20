import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/normal_page.dart';
import '../../../core/widgets/choice_buttons.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/task_panel.dart';
import '../../onboarding/domain/entities/app_mode.dart';
import '../../onboarding/presentation/cubit/mode_cubit.dart';
import '../domain/focus_timer.dart';
import 'focus_cubit.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.watch<FocusCubit>();
    final s = c.state;
    final t = s.timer;
    final running = t?.deadline != null;
    return ModePage(
        title: l.timerTitle,
        adhd: context.watch<ModeCubit>().state.selected == AppMode.adhd,
        children: [
          if (s.failed || t == null)
            const TimerStatus()
          else
            TaskPanel([
              ChoiceButtons(
                  [l.timerFocus, l.timerShort, l.timerLong],
                  t.mode.index,
                  s.busy
                      ? null
                      : (index) => c.reset(mode: TimerMode.values[index])),
              Center(child: _Dial(s)),
              Semantics(
                  liveRegion: true,
                  child: Text(running
                      ? l.timerRunning
                      : t.paused
                          ? l.timerPaused
                          : t.remaining == 0
                              ? l.timerFinished
                              : l.timerReady)),
              Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    AppButton(
                        label: running
                            ? l.timerPause
                            : t.paused
                                ? l.timerResume
                                : l.timerStart,
                        onPressed: s.busy ? null : c.toggle),
                    AppButton(
                        label: l.timerReset,
                        kind: ButtonKind.secondary,
                        onPressed: s.busy ? null : () => c.reset())
                  ]),
              if (t.mode == TimerMode.focus) _Minutes(t.minutes, s.busy),
              Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    const Icon(Icons.volume_off_outlined),
                    Text(l.timerAmbient, textAlign: TextAlign.center)
                  ]),
              Text('${t.sessions.length} ${l.sessionTotal}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.curaMuted))
            ], center: true)
        ]);
  }
}

class TimerStatus extends StatelessWidget {
  const TimerStatus({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.watch<FocusCubit>();
    return c.state.failed
        ? TaskPanel([
            Semantics(
                liveRegion: true,
                child: Text(l.timerError,
                    style: TextStyle(color: context.curaDanger))),
            AppButton(label: l.adhdRetry, onPressed: c.load)
          ])
        : Center(
            child: CircularProgressIndicator(semanticsLabel: l.adhdLoading));
  }
}

class _Dial extends StatelessWidget {
  const _Dial(this.state);
  final FocusState state;
  @override
  Widget build(BuildContext context) {
    final seconds = state.seconds;
    String pad(int n) => n.toString().padLeft(2, '0');
    final display = '${pad(seconds ~/ 60)}:${pad(seconds % 60)}';
    return Semantics(
        label: AppLocalizations.of(context).timerRemaining,
        value: display,
        excludeSemantics: true,
        child: Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
                width: 220,
                child: AspectRatio(
                    aspectRatio: 1,
                    child: Stack(alignment: Alignment.center, children: [
                      Positioned.fill(
                          child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: CircularProgressIndicator(
                                  strokeWidth: 8,
                                  value: state.left / state.timer!.total,
                                  color: context.curaMint,
                                  backgroundColor: context.curaSurface3))),
                      Padding(
                          padding: const EdgeInsets.all(16),
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(display,
                                  style: const TextStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: [
                                        FontFeature.tabularFigures()
                                      ]))))
                    ])))));
  }
}

class _Minutes extends StatefulWidget {
  const _Minutes(this.minutes, this.busy);
  final int minutes;
  final bool busy;
  @override
  State<_Minutes> createState() => _MinutesState();
}

class _MinutesState extends State<_Minutes> {
  int? preview;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final minutes = preview ?? widget.minutes;
    return Column(children: [
      Text('${l.timerMinutes} · $minutes'),
      Semantics(
          label: l.timerMinutes,
          child: Slider(
              value: minutes.toDouble(),
              min: 1,
              max: 90,
              divisions: 89,
              activeColor: context.curaMint,
              semanticFormatterCallback: (v) => '${v.round()}',
              onChanged: widget.busy
                  ? null
                  : (v) => setState(() => preview = v.round()),
              onChangeEnd: (v) {
                setState(() => preview = null);
                if (v.round() != widget.minutes) {
                  context.read<FocusCubit>().reset(minutes: v.round());
                }
              }))
    ]);
  }
}
