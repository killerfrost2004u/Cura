import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/adhd_workspace.dart';
import '../cubit/adhd_cubit.dart';
import '../../../reminders/presentation/widgets/plan_widgets.dart'
    show PlanOptions;
import 'adhd_page.dart';

Future<void> showTaskEditor(BuildContext context, AdhdCubit cubit,
        [AdhdTask? task]) =>
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: context.curaSurface,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
        builder: (sheet) => _TaskEditor(cubit, task,
            task?.label(AppLocalizations.of(sheet).localeName == 'ar') ?? ''));

class _TaskEditor extends StatefulWidget {
  const _TaskEditor(this.cubit, this.task, this.title);
  final AdhdCubit cubit;
  final AdhdTask? task;
  final String title;
  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.title);
  late final minutes =
      TextEditingController(text: (widget.task?.minutes ?? 25).toString());
  late final steps = TextEditingController(text: widget.task?.steps);
  late TaskCategory category = widget.task?.category ?? TaskCategory.personal;
  late bool high = widget.task?.high ?? false;
  bool failed = false;
  @override
  void dispose() {
    name.dispose();
    minutes.dispose();
    steps.dispose();
    super.dispose();
  }

  int? parseMinutes(String raw) {
    final digits = raw.trim().replaceAllMapped(
        RegExp('[٠-٩]'), (m) => (m[0]!.codeUnitAt(0) - 0x660).toString());
    return int.tryParse(digits, radix: 10);
  }

  Future<void> submit({bool delete = false}) async {
    final c = widget.cubit;
    if (c.state.busy || (!delete && !form.currentState!.validate())) return;
    final ok = await c.submit(delete
        ? c.actions.changeTask(widget.task!.id, delete: true)
        : c.actions.save(
            id: widget.task?.id,
            name: name.text,
            minutes: parseMinutes(minutes.text)!,
            steps: steps.text,
            category: category,
            high: high));
    if (!mounted || !c.active || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<AdhdCubit, AdhdState>(
        bloc: widget.cubit,
        builder: (context, state) {
          final fields = [
            PlanOptions(
                label: l.taskCategory,
                value: category,
                options: categories(l),
                change: (v) => setState(() => category = v)),
            PlanOptions(
                label: l.taskPriority,
                value: high,
                options: {false: l.taskStandard, true: l.taskHigh},
                change: (v) => setState(() => high = v))
          ];
          return SafeArea(
              child: Padding(
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.viewInsetsOf(context).bottom),
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: AbsorbPointer(
                          absorbing: state.busy,
                          child: Form(
                              key: form,
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 14,
                                  children: [
                                    Row(children: [
                                      Expanded(
                                          child: Text(l.taskDetails,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge)),
                                      IconButton(
                                          tooltip: l.close,
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          icon: const Icon(Icons.close))
                                    ]),
                                    TextFormField(
                                        controller: name,
                                        autofocus: true,
                                        decoration: InputDecoration(
                                            labelText: l.taskName,
                                            errorMaxLines: 3),
                                        validator: (v) => v!.trim().isEmpty
                                            ? l.taskNameError
                                            : null),
                                    LayoutBuilder(
                                        builder: (context, box) => box
                                                        .maxWidth <
                                                    400 ||
                                                MediaQuery.textScalerOf(context)
                                                        .scale(16) >
                                                    20
                                            ? Column(
                                                spacing: 14, children: fields)
                                            : Row(spacing: 10, children: [
                                                for (final f in fields)
                                                  Expanded(child: f)
                                              ])),
                                    TextFormField(
                                        controller: minutes,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                            labelText: l.taskMinutes,
                                            errorMaxLines: 4),
                                        validator: (v) {
                                          final n = parseMinutes(v!);
                                          return n == null || n < 1 || n > 240
                                              ? l.taskMinutesError
                                              : null;
                                        }),
                                    TextFormField(
                                        controller: steps,
                                        minLines: 3,
                                        maxLines: null,
                                        decoration: InputDecoration(
                                            labelText: l.taskSteps)),
                                    AppButton(
                                        label: l.taskBreakdown,
                                        icon: Icons.auto_fix_high,
                                        kind: ButtonKind.secondary,
                                        onPressed: () =>
                                            steps.text = l.taskSample),
                                    if (failed)
                                      Semantics(
                                          liveRegion: true,
                                          child: Text(l.adhdSaveError,
                                              style: TextStyle(
                                                  color: context.curaDanger))),
                                    Wrap(spacing: 8, runSpacing: 8, children: [
                                      AppButton(
                                          label: l.taskSave,
                                          isLoading: state.busy,
                                          onPressed: submit),
                                      if (widget.task != null)
                                        AppButton(
                                            label: l.taskDelete,
                                            kind: ButtonKind.danger,
                                            onPressed: () =>
                                                submit(delete: true))
                                    ])
                                  ]))))));
        });
  }
}
