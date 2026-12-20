import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../domain/entities/plan.dart';
import '../cubit/planner_cubit.dart';
import 'plan_widgets.dart';

Future<DateTime?> pickDay(BuildContext context, DateTime day) => showDatePicker(
    context: context,
    initialDate: day,
    firstDate: ScheduleCubit.firstDay,
    lastDate: ScheduleCubit.lastDay);

class EntryEditor extends StatefulWidget {
  const EntryEditor(
      {super.key,
      required this.cubit,
      required this.day,
      required this.kind,
      this.original});
  final PlannerCubit cubit;
  final DateTime day;
  final EntryKind kind;
  final PlanEntry? original;
  @override
  State<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<EntryEditor> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: originalName);
  late final String originalName;
  late DateTime day = widget.original?.local ?? widget.day;
  late TimeOfDay time = widget.original == null
      ? const TimeOfDay(hour: 9, minute: 0)
      : TimeOfDay.fromDateTime(day);
  late Category category = widget.original?.category ?? Category.personal;
  late bool high = widget.original?.high ?? false;
  bool busy = false;
  String? error;
  bool initialized = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      originalName =
          widget.original == null ? '' : context.entryName(widget.original!);
      initialized = true;
    }
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save({bool deleting = false}) async {
    if (busy) return;
    final t = context.t;
    final old = widget.original;
    if (deleting) {
      final yes = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
                  scrollable: true,
                  title: Text(t('Delete this item?', 'حذف هذا العنصر؟')),
                  content: Text(originalName),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialog, false),
                        child: Text(t('Cancel', 'إلغاء'))),
                    TextButton(
                        onPressed: () => Navigator.pop(dialog, true),
                        child: Text(t('Delete', 'حذف'),
                            style: TextStyle(color: context.curaDanger)))
                  ]));
      if (yes != true || !mounted) return;
    } else if (!form.currentState!.validate()) {
      return;
    }
    final at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (!deleting &&
        (!DateUtils.isSameDay(day, at) ||
            at.hour != time.hour ||
            at.minute != time.minute)) {
      setState(() => error = t(
          'That time does not exist locally. Pick another time.',
          'هذا الوقت غير متاح محليًا. اختر وقتًا آخر.'));
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    final sameTitle = old != null && originalName == name.text.trim();
    final sameTime = old != null &&
        DateUtils.isSameDay(old.local, day) &&
        TimeOfDay.fromDateTime(old.local) == time;
    final ok = deleting
        ? await widget.cubit.delete(old!)
        : await widget.cubit.saveEntry(PlanEntry(
            id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
            title: sameTitle ? old.title : name.text.trim(),
            arabic: sameTitle ? old.arabic : null,
            kind: widget.kind,
            at: sameTime ? old.utc : at,
            category: category,
            high: high,
            progress: sameTime ? old.progress : Progress.scheduled));
    if (!mounted) return;
    if (ok) {
      Navigator.pop(
          context,
          deleting
              ? t('Item deleted.', 'تم الحذف.')
              : t('Saved.', 'تم الحفظ.'));
    } else {
      setState(() {
        busy = false;
        error = t(
            'Could not save. Please try again.', 'تعذر الحفظ. حاول مرة أخرى.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PopScope(
        canPop: !busy,
        child: Dialog(
            insetPadding: const EdgeInsets.all(12),
            backgroundColor: context.curaSurface,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: context.curaLine)),
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                    key: form,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          Row(children: [
                            Expanded(
                                child: Text(t('Edit details', 'تعديل التفاصيل'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge)),
                            const CloseButton()
                          ]),
                          Text(
                              t('Local demo only. Use sample details. Times use your device’s time zone.',
                                  'تجربة محلية فقط. استخدم بيانات تجريبية. الأوقات حسب المنطقة الزمنية للجهاز.'),
                              style: TextStyle(color: context.curaMuted)),
                          AppTextField(
                              controller: name,
                              label: t('Name', 'الاسم'),
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? t('Enter a name.', 'أدخل اسمًا.')
                                  : null,
                              submit: () => save()),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            AppButton(
                                kind: ButtonKind.secondary,
                                icon: Icons.calendar_today,
                                label:
                                    '${t("Date", "التاريخ")} · ${context.shortDate(day)}',
                                onPressed: () async {
                                  final result = await pickDay(context, day);
                                  if (mounted && result != null) {
                                    setState(() => day = result);
                                  }
                                }),
                            AppButton(
                                kind: ButtonKind.secondary,
                                icon: Icons.access_time,
                                label:
                                    '${t("Time", "الوقت")} · ${context.timeLabel(DateTime(2000, 1, 1, time.hour, time.minute))}',
                                onPressed: () async {
                                  final result = await showTimePicker(
                                      context: context, initialTime: time);
                                  if (mounted && result != null) {
                                    setState(() => time = result);
                                  }
                                })
                          ]),
                          PlanOptions(
                              label: t('Category', 'الفئة'),
                              value: category,
                              options: {
                                for (final c in Category.values)
                                  c: context.categoryLabel(c)
                              },
                              change: (c) => setState(() => category = c)),
                          PlanOptions(
                              label: t('Priority', 'الأولوية'),
                              value: high,
                              options: {
                                false: t('Standard', 'عادية'),
                                true: t('High', 'عالية')
                              },
                              change: (v) => setState(() => high = v)),
                          if (error != null)
                            Semantics(
                                liveRegion: true,
                                child: Text(error!,
                                    style:
                                        TextStyle(color: context.curaDanger))),
                          Wrap(spacing: 8, runSpacing: 8, children: [
                            AppButton(
                                label: t('Save', 'حفظ'),
                                isLoading: busy,
                                onPressed: () => save()),
                            if (widget.original != null)
                              AppButton(
                                  label: t('Delete', 'حذف'),
                                  kind: ButtonKind.danger,
                                  onPressed:
                                      busy ? null : () => save(deleting: true))
                          ])
                        ])))));
  }
}
