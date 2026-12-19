import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/accessibility/accessibility_cubit.dart';
import '../../../../core/accessibility/accessibility_state.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_orb.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../onboarding/presentation/widgets/setup_page.dart';
import '../widgets/settings_panel.dart';

class AccessibilityScreen extends StatefulWidget {
  const AccessibilityScreen({super.key});
  @override
  State<AccessibilityScreen> createState() => _AccessibilityScreenState();
}

class _AccessibilityScreenState extends State<AccessibilityScreen> {
  late AccessibilityState draft = context.read<AccessibilityCubit>().state;
  bool saving = false;
  bool? saved;
  bool speechMessage = false;
  void edit(AccessibilityState next) => setState(() {
        draft = next;
        saved = null;
        speechMessage = false;
      });
  Future<void> apply() async {
    if (saving) return;
    setState(() {
      saving = true;
      saved = null;
    });
    final requested = draft;
    var success = true;
    try {
      await context.read<AccessibilityCubit>().update(requested);
    } catch (_) {
      success = false;
    }
    if (!mounted) return;
    setState(() {
      saving = false;
      saved = requested == draft ? success : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final large = context.watch<AccessibilityCubit>().state.largeTargets;
    final size = (100 * draft.textScale).round();

    return SetupPage(
        title: AppLocalizations.of(context).navAccessibility,
        children: [
          SettingsPanel(children: [
            _RangeControl(
                label: t('Text size', 'حجم النص'),
                value: size.toDouble(),
                min: 100,
                max: 125,
                divisions: 5,
                large: large,
                format: (v) => '${v.round()}%',
                change: (v) =>
                    edit(draft.copyWith(textScale: v.round() / 100))),
            _RangeControl(
                label: t('Speech speed', 'سرعة النطق'),
                value: draft.speechSpeed,
                min: .6,
                max: 1.4,
                divisions: 8,
                large: large,
                format: (v) => '${v.toStringAsFixed(1)}×',
                change: (v) =>
                    edit(draft.copyWith(speechSpeed: (v * 10).round() / 10))),
            Column(children: [
              PreferenceCheck(
                  t('High contrast', 'تباين عالٍ'),
                  draft.highContrast,
                  (v) => edit(draft.copyWith(highContrast: v))),
              PreferenceCheck(
                  t('Reduce motion', 'تقليل الحركة'),
                  draft.reduceMotion,
                  (v) => edit(draft.copyWith(reduceMotion: v))),
              PreferenceCheck(
                  t('Read page titles aloud', 'قراءة عناوين الصفحات بصوت عالٍ'),
                  draft.voiceReadTitles,
                  (v) => edit(draft.copyWith(voiceReadTitles: v))),
              PreferenceCheck(t('Simplified navigation', 'تنقّل مبسّط'),
                  draft.simpleNav, (v) => edit(draft.copyWith(simpleNav: v))),
              PreferenceCheck(
                  t('Large buttons', 'أزرار كبيرة'),
                  draft.largeTargets,
                  (v) => edit(draft.copyWith(largeTargets: v)))
            ]),
            Text(
                t('Speech preferences are saved, but voice playback is unavailable.',
                    'تُحفظ تفضيلات النطق، لكن التشغيل الصوتي غير متاح.'),
                style: TextStyle(color: context.curaMuted, fontSize: 13)),
            _Preview(
                draft: draft,
                onSample: () => setState(() => speechMessage = true)),
            if (speechMessage)
              Semantics(
                  liveRegion: true,
                  child: Text(t('Speech is unavailable.', 'النطق غير متاح.'))),
            Wrap(spacing: 8, runSpacing: 8, children: [
              AppButton(
                  label: t('Apply settings', 'تطبيق الإعدادات'),
                  isLoading: saving,
                  onPressed: apply),
              AppButton(
                  label: t('Reset draft', 'إعادة ضبط المسودة'),
                  kind: ButtonKind.secondary,
                  onPressed:
                      saving ? null : () => edit(const AccessibilityState()))
            ]),
            if (saved != null)
              Semantics(
                  liveRegion: true,
                  child: Text(
                      saved!
                          ? t('Settings applied.', 'تم تطبيق الإعدادات.')
                          : t('Could not save. Please try again.',
                              'تعذر الحفظ. حاول مرة أخرى.'),
                      style: TextStyle(
                          color:
                              saved! ? context.curaMint : context.curaDanger)))
          ])
        ]);
  }
}

class _RangeControl extends StatelessWidget {
  const _RangeControl(
      {required this.label,
      required this.value,
      required this.min,
      required this.max,
      required this.divisions,
      required this.format,
      required this.change,
      required this.large});
  final String label;
  final double value, min, max;
  final int divisions;
  final bool large;
  final ValueChanged<double> change;
  final String Function(double) format;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ExcludeSemantics(
            child: Text('$label · ${format(value)}',
                style: const TextStyle(fontWeight: FontWeight.w600))),
        Semantics(
            label: label,
            child: SizedBox(
                height: large ? 56 : 48,
                child: Slider(
                    min: min,
                    max: max,
                    value: value,
                    divisions: divisions,
                    semanticFormatterCallback: format,
                    label: format(value),
                    onChanged: change)))
      ]);
}

class _Preview extends StatelessWidget {
  const _Preview({required this.draft, required this.onSample});
  final AccessibilityState draft;
  final VoidCallback onSample;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Preview a smaller draft without overriding the device's own text scale.
    final system = MediaQueryData.fromView(View.of(context));
    final contrast = draft.highContrast || system.highContrast;
    return MediaQuery(
        data: media.copyWith(
          textScaler: system.textScaler.clamp(minScaleFactor: draft.textScale),
          disableAnimations: media.disableAnimations || draft.reduceMotion,
        ),
        child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            decoration: BoxDecoration(
                color: context.curaSurface2,
                borderRadius: BorderRadius.circular(10),
                border: contrast
                    ? Border.all(color: context.curaText, width: 2)
                    : BorderDirectional(
                        start: BorderSide(color: context.curaCyan, width: 3))),
            child: Material(
                type: MaterialType.transparency,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(
                          context.t('This is how your text will look.',
                              'هكذا سيظهر النص.'),
                          style:
                              TextStyle(fontSize: 16, color: context.curaText)),
                      Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            AppButton(
                                label: context.t(
                                    'Hear a sample', 'استمع إلى عينة'),
                                kind: ButtonKind.secondary,
                                largeTargets: draft.largeTargets,
                                onPressed: onSample),
                            const CuraOrb(78)
                          ])
                    ]))));
  }
}
