import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../../core/widgets/cura_orb.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final c = Theme.of(context).colorScheme;
    final slides = [
      TourCopy(
          t("Care that adapts", "رعاية تتكيّف معك"),
          t("Choose an interface for everyday help, simpler guidance, focus, or caregiving.",
              "اختر واجهة للمساعدة اليومية أو الإرشاد المبسّط أو التركيز أو تقديم الرعاية.")),
      TourCopy(
          t("Make time for what matters", "خصص وقتًا لما يهمك"),
          t("Try reminders, routines, and focus sessions at your own pace.",
              "جرّب التذكيرات والروتين وجلسات التركيز بوتيرتك الخاصة.")),
      TourCopy(
          t("Stay connected on your terms", "ابقَ على اتصال وفق تفضيلاتك"),
          t("Preview safe zones, device pairing, and privacy settings without sharing personal data.",
              "عاين المناطق الآمنة وإقران الأجهزة وإعدادات الخصوصية دون مشاركة بيانات شخصية.")),
    ];
    final last = step == slides.length - 1;
    void signIn() => context.push(RouteNames.login);
    return CuraPanel(centered: true, children: [
      Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
              color: Color.lerp(c.surface, c.primary, .09),
              borderRadius: BorderRadius.circular(99),
              border:
                  Border.all(color: Color.lerp(c.outline, c.primary, .28)!)),
          child: Row(mainAxisSize: MainAxisSize.min, spacing: 7, children: [
            Icon(Icons.circle, size: 7, color: c.primary),
            Text('${step + 1} / ${slides.length}',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                    color: c.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600))
          ])),
      const CuraOrb(170),
      slides[step],
      Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                AppButton(
                    label: t('Previous', 'السابق'),
                    kind: ButtonKind.secondary,
                    onPressed: step == 0 ? null : () => setState(() => step--)),
                AppButton(
                    label: last
                        ? t('Choose a mode', 'اختر وضعًا')
                        : t('Continue', 'متابعة'),
                    onPressed: last
                        ? () => context.push(RouteNames.previewModes)
                        : () => setState(() => step++))
              ])),
      AppButton(
          label: last
              ? t('Sign in', 'تسجيل الدخول')
              : t('Go to sign in', 'انتقل لتسجيل الدخول'),
          kind: ButtonKind.ghost,
          onPressed: signIn)
    ]);
  }
}
