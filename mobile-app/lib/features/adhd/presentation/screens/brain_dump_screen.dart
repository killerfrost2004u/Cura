import 'package:flutter/material.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../widgets/adhd_page.dart';

class BrainDumpScreen extends StatefulWidget {
  const BrainDumpScreen({super.key});
  @override
  State<BrainDumpScreen> createState() => _BrainDumpScreenState();
}

class _BrainDumpScreenState extends State<BrainDumpScreen> {
  final input = TextEditingController();
  bool invalid = false;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AdhdPage(
        title: l.brainDump,
        content: (c, s, w) => [
              TaskPanel([
                ExcludeSemantics(child: Text(l.thoughtPrompt)),
                Semantics(
                    label: l.thoughtPrompt,
                    child: TextField(
                        controller: input,
                        minLines: 3,
                        maxLines: null,
                        readOnly: s.busy,
                        decoration: InputDecoration(
                            errorMaxLines: 3,
                            errorText: invalid ? l.thoughtError : null),
                        onChanged: (_) {
                          if (invalid) setState(() => invalid = false);
                        })),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  AppButton(
                      label: l.thoughtCapture,
                      onPressed: s.busy
                          ? null
                          : () async {
                              final text = input.text;
                              if (text.trim().isEmpty) {
                                setState(() => invalid = true);
                                return;
                              }
                              if (await c.submit(c.actions.capture(text)) &&
                                  mounted &&
                                  input.text == text) {
                                input.clear();
                              }
                            }),
                  AppButton(
                      label: l.voiceSample,
                      icon: Icons.mic_none,
                      kind: ButtonKind.secondary,
                      onPressed: s.busy
                          ? null
                          : () {
                              input.text = l.thoughtSample;
                              setState(() => invalid = false);
                            })
                ])
              ]),
              for (final n in w.thoughts)
                TaskPanel(key: ValueKey(n.id), [
                  Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(n.text),
                        AppButton(
                            label: l.thoughtConvert,
                            kind: ButtonKind.secondary,
                            onPressed: s.busy
                                ? null
                                : () async {
                                    final saved =
                                        await c.submit(c.actions.convert(n.id));
                                    if (saved &&
                                        context.mounted &&
                                        ModalRoute.of(context)?.isCurrent ==
                                            true) {
                                      context.push(RouteNames.planner);
                                    }
                                  })
                      ])
                ])
            ]);
  }
}
