import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/normal_page.dart';
import '../../../core/widgets/choice_buttons.dart';
import '../../../core/theme/app_theme_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/widgets/task_panel.dart';
import '../domain/check_ins.dart';
import 'check_cubit.dart';

class CheckScreen extends StatefulWidget {
  const CheckScreen(this.kind, {super.key});
  final CheckKind kind;
  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  final notes = TextEditingController();
  int? pick;
  bool saved = false;
  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.watch<CheckCubit>();
    final s = c.state;
    final focus = widget.kind == CheckKind.focus;
    final labels = focus
        ? [l.checkLight, l.checkSteady, l.checkDeep]
        : [
            l.checkStruggling,
            l.checkLow,
            l.checkOkay,
            l.checkGood,
            l.checkGreat
          ];
    final history = s.history(widget.kind);
    final theme = Theme.of(context).textTheme;
    final format = DateFormat.yMMMd(l.localeName).add_jm();
    Widget error() => Semantics(
        liveRegion: true,
        child: Text(l.checkError, style: TextStyle(color: context.curaDanger)));
    return ModePage(
        adhd: true,
        title: focus ? l.focusTitle : l.moodTitle,
        children: [
          if (s.entries == null) ...[
            if (s.failed) ...[
              error(),
              AppButton(label: l.adhdRetry, onPressed: c.load)
            ] else
              Center(
                  child:
                      CircularProgressIndicator(semanticsLabel: l.adhdLoading))
          ] else ...[
            TaskPanel([
              Text(focus ? l.checkFocus : l.checkMood, style: theme.titleLarge),
              Text(l.checkReflection,
                  style: TextStyle(color: context.curaMuted)),
              ChoiceButtons(
                  labels,
                  pick,
                  s.busy
                      ? null
                      : (i) => setState(() {
                            pick = i;
                            saved = false;
                          })),
              TextField(
                  controller: notes,
                  minLines: 3,
                  maxLines: 6,
                  readOnly: s.busy,
                  decoration: InputDecoration(
                      labelText: l.checkNotes, alignLabelWithHint: true),
                  onChanged: (_) {
                    if (saved) setState(() => saved = false);
                  }),
              if (s.failed)
                error()
              else if (saved)
                Semantics(liveRegion: true, child: Text(l.checkSaved))
              else if (pick == null)
                Text(l.checkRequired),
              AppButton(
                  label: l.checkSave,
                  isLoading: s.busy,
                  onPressed: pick == null || s.busy
                      ? null
                      : () async {
                          final ok =
                              await c.save(widget.kind, pick, notes.text);
                          if (!mounted || !ok) return;
                          notes.clear();
                          setState(() {
                            pick = null;
                            saved = true;
                          });
                        })
            ]),
            Semantics(
                header: true,
                child: Text(l.checkRecent, style: theme.titleMedium)),
            if (history.isEmpty) TaskPanel([Text(l.checkEmpty)]),
            for (final entry in history)
              TaskPanel([
                Text(labels[entry.value], style: theme.titleMedium),
                Text(format.format(entry.at.toLocal()),
                    style: TextStyle(color: context.curaMuted)),
                if (entry.note.isNotEmpty) Text(entry.note)
              ])
          ]
        ]);
  }
}
