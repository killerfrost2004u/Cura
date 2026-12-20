import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_orb.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../reminders/domain/entities/plan.dart';
import '../../../reminders/presentation/cubit/planner_cubit.dart';
import '../../../reminders/presentation/widgets/plan_widgets.dart';
import '../../../settings/presentation/widgets/settings_panel.dart';
import 'quick_actions_screen.dart';

class NormalDashboard extends StatelessWidget {
  const NormalDashboard({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final userName = context.watch<AuthCubit>().state.user?.name.trim() ?? '';
    final name = userName.isEmpty ? t('Alex', 'أليكس') : userName;
    Widget footnote(IconData icon, String label) =>
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: context.curaMuted),
          const SizedBox(width: 6),
          Flexible(
              child: Text(label,
                  style: TextStyle(color: context.curaMuted, fontSize: 13)))
        ]);
    return PlanPage(content: (state, plan) {
      final now = state.now;
      final greeting = now.hour < 12
          ? t('Good morning', 'صباح الخير')
          : now.hour < 18
              ? t('Good afternoon', 'نهارك سعيد')
              : t('Good evening', 'مساء الخير');
      final pending = plan
          .items(EntryKind.reminder, day: now)
          .where((e) => !e.done)
          .toList();
      final events = plan.items(EntryKind.event, day: now);
      final today = _Today(pending, events.length, state.busy);
      final quick = _QuickGrid(plan.favorites);
      return [
        Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Row(spacing: 8, children: [
                Icon(Icons.circle, color: context.curaMint, size: 7),
                Expanded(
                    child: Text(
                        t('YOUR PERSONAL CARE SPACE', 'مساحتك الشخصية للرعاية'),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.curaMint)))
              ]),
              Semantics(
                  header: true,
                  child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '$greeting${t(", ", "، ")}$name'),
                        TextSpan(
                            text: '.',
                            style: TextStyle(color: context.curaMint))
                      ]),
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall!
                          .copyWith(fontSize: 30))),
              Text(
                  t('Here’s what’s happening with your care today.',
                      'إليك ما يخص رعايتك اليوم.'),
                  style: TextStyle(color: context.curaMuted)),
              AppButton(
                  label: context.dateLabel(now),
                  icon: Icons.calendar_month_outlined,
                  kind: ButtonKind.secondary,
                  onPressed: () => context.push(RouteNames.schedule))
            ]),
        LayoutBuilder(builder: (context, box) {
          if (box.maxWidth < MediaQuery.textScalerOf(context).scale(850)) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20,
                children: [
                  const _AssistantHero(),
                  today,
                  quick,
                  const _Device()
                ]);
          }
          return Column(spacing: 23, children: [
            Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 20,
                children: [
                  const Expanded(flex: 19, child: _AssistantHero()),
                  Expanded(flex: 10, child: today)
                ]),
            Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 20,
                children: [
                  Expanded(flex: 19, child: quick),
                  const Expanded(flex: 10, child: _Device())
                ])
          ]);
        }),
        Divider(color: context.curaLine, height: 1),
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 8,
            children: [
              footnote(
                  Icons.air,
                  t('Designed to support, not diagnose.',
                      'صُمم للدعم لا للتشخيص.')),
              footnote(
                  Icons.access_time,
                  t('Local preview · Simulated data',
                      'معاينة محلية · بيانات محاكاة'))
            ]),
        Text(t('Your day, made easier', 'يومك أسهل'),
            style: Theme.of(context).textTheme.titleMedium),
        Wrap(spacing: 8, runSpacing: 8, children: [
          AppButton(
              label: t('Choose a mode', 'اختيار الوضع'),
              kind: ButtonKind.secondary,
              onPressed: () => context.push(RouteNames.modes)),
          AppButton(
              label: t('Permissions & privacy', 'الأذونات والخصوصية'),
              kind: ButtonKind.secondary,
              onPressed: () => context.push(RouteNames.privacy))
        ])
      ];
    });
  }
}

class _AssistantHero extends StatelessWidget {
  const _AssistantHero();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          PlanBadge(t('ASSISTANT PREVIEW', 'معاينة المساعد')),
          Text(t('Your care,\nin sync.', 'رعايتك،\nبتناغم.'),
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontSize: 34,
                  height: 1.08,
                  letterSpacing: context.language == 'ar' ? 0 : -1.6)),
          Text(
              t('Plan your day, set reminders, or just talk. CURA adapts to what you need, when you need it.',
                  'خطّط ليومك أو اضبط تذكيرًا أو تحدّث مع CURA. المساعد يتكيّف مع احتياجاتك.'),
              style: TextStyle(color: context.curaMuted)),
          AppButton(
              label: t('Talk to CURA', 'تحدّث إلى CURA'),
              icon: Icons.mic_none,
              onPressed: () => context.feedback(t(
                  'Voice and AI are unavailable in this local preview.',
                  'الصوت والذكاء الاصطناعي غير متاحين في هذه المعاينة المحلية.')))
        ]);
    return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: context.curaSurface2,
            border: Border.all(color: context.curaLine),
            borderRadius: BorderRadius.circular(18),
            gradient: context.isDarkMode
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                        AppColors.featureCardDarkStart,
                        AppColors.featureCardDarkEnd
                      ])
                : null),
        child: CustomPaint(
            painter: _HeroGrid(context.curaLine, context.language == 'ar'),
            child: Material(
                type: MaterialType.transparency,
                child: LayoutBuilder(builder: (context, box) {
                  final wide = box.maxWidth > 540;
                  final art = Column(mainAxisSize: MainAxisSize.min, children: [
                    const CuraOrb(320, cycles: 2),
                    if (wide)
                      Wrap(
                          spacing: 3,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final h in const [
                              4,
                              7,
                              12,
                              19,
                              10,
                              26,
                              15,
                              32,
                              22,
                              38,
                              20,
                              29,
                              13,
                              21,
                              10,
                              15,
                              7,
                              4,
                              8,
                              4,
                              2
                            ])
                              Container(
                                  width: 2,
                                  height: h.toDouble(),
                                  decoration: BoxDecoration(
                                      color: context.curaCyan
                                          .withValues(alpha: .65),
                                      borderRadius: BorderRadius.circular(3)))
                          ])
                  ]);
                  final room = box.maxWidth >=
                      MediaQuery.textScalerOf(context).scale(332);
                  final padding = wide ? 24.0 : 14.0;
                  return Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: wide ? 29 : 17, horizontal: padding),
                      child: room
                          ? Row(children: [
                              Expanded(flex: wide ? 56 : 68, child: content),
                              Expanded(flex: wide ? 44 : 32, child: art)
                            ])
                          : content);
                }))));
  }
}

class _HeroGrid extends CustomPainter {
  const _HeroGrid(this.color, this.rtl);
  final Color color;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..shader = RadialGradient(
          center: Alignment(rtl ? -.6 : .6, 0),
          radius: 1.15,
          colors: [
            color.withValues(alpha: .63),
            color.withValues(alpha: 0)
          ]).createShader(Offset.zero & size);
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), brush);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), brush);
    }
  }

  @override
  bool shouldRepaint(_HeroGrid old) => old.color != color || old.rtl != rtl;
}

class _Today extends StatelessWidget {
  const _Today(this.pending, this.events, this.busy);
  final List<PlanEntry> pending;
  final int events;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget count(int n, String label, String route) => Material(
        color: context.curaSurface2,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
            side: BorderSide(color: context.curaLine)),
        child: InkWell(
            onTap: () => context.push(route),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.number(n),
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              height: 1.25)),
                      Text(label, style: TextStyle(color: context.curaMuted))
                    ]))));
    return SettingsPanel(children: [
      Row(spacing: 10, children: [
        PlanIcon(Icons.calendar_month_outlined, context.curaMint, size: 39),
        Expanded(
            child: Text(t('Today at a glance', 'لمحة عن اليوم'),
                style: Theme.of(context).textTheme.titleLarge)),
        IconButton(
            tooltip: t('Open schedule', 'افتح الجدول'),
            onPressed: () => context.push(RouteNames.schedule),
            icon: const Icon(Icons.arrow_outward))
      ]),
      Row(spacing: 9, children: [
        Expanded(
            child: count(pending.length, t('Reminders', 'تذكيرات'),
                RouteNames.reminders)),
        Expanded(
            child: count(events, t('Events', 'أحداث'), RouteNames.schedule))
      ]),
      Text(t('UP NEXT', 'التالي'),
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: context.curaMuted)),
      if (pending.isEmpty)
        Text(t('You’re caught up for today.', 'أكملت تذكيرات اليوم.')),
      for (final item in pending.take(2))
        Row(spacing: 9, children: [
          switch (item.category) {
            Category.personal =>
              PlanIcon(Icons.notifications_outlined, context.curaMint),
            Category.medication =>
              PlanIcon(Icons.medication_outlined, context.curaViolet),
            Category.wellness =>
              PlanIcon(Icons.water_drop_outlined, context.curaCyan)
          },
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(context.entryName(item),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                    [
                      context.timeLabel(item.local),
                      if (item.progress == Progress.snoozed)
                        context.statusLabel(item.progress)
                    ].join(' · '),
                    style: TextStyle(color: context.curaMuted, fontSize: 13))
              ])),
          IconButton(
              tooltip: '${t("Complete", "إكمال")} ${context.entryName(item)}',
              onPressed: busy
                  ? null
                  : () async {
                      final ok =
                          await context.read<PlannerCubit>().complete(item);
                      if (ok && context.mounted) {
                        context.feedback(
                            t('Reminder completed.', 'تم إكمال التذكير.'));
                      }
                    },
              icon: const Icon(Icons.check))
        ])
    ]);
  }
}

class _QuickGrid extends StatelessWidget {
  const _QuickGrid(this.actions);
  final List<Shortcut> actions;
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(t('Quick actions', 'اختصارات'),
                    style: Theme.of(context).textTheme.titleLarge),
                AppButton(
                    label: t('Customize', 'تخصيص'),
                    icon: Icons.tune,
                    kind: ButtonKind.ghost,
                    onPressed: () => context.push(RouteNames.actions))
              ]),
          Text(
              t('The things you do most, one tap away.',
                  'مهامك المعتادة على بُعد لمسة.'),
              style: TextStyle(color: context.curaMuted)),
          if (actions.isEmpty)
            Text(t('Customize to add a favorite.',
                'أضف اختصارًا من قائمة التخصيص.')),
          LayoutBuilder(builder: (context, box) {
            final columns =
                box.maxWidth < MediaQuery.textScalerOf(context).scale(280)
                    ? 1
                    : 2;
            return Wrap(spacing: 9, runSpacing: 9, children: [
              for (final a in actions)
                SizedBox(
                    width: (box.maxWidth - 9 * (columns - 1)) / columns,
                    child: FavoriteTile(a))
            ]);
          })
        ]);
  }
}

class _Device extends StatelessWidget {
  const _Device();
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(t('Connected device', 'الجهاز المتصل'),
              style: Theme.of(context).textTheme.titleLarge),
          Text(t('Your CURA ecosystem.', 'أجهزتك في منظومة CURA.'),
              style: TextStyle(color: context.curaMuted)),
          SettingsPanel(children: [
            Row(spacing: 12, children: [
              Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                      border: Border.all(color: AppColors.avatarSlateBlue),
                      borderRadius: BorderRadius.circular(15),
                      gradient: const LinearGradient(colors: [
                        AppColors.hardwareDeviceStart,
                        AppColors.hardwareDeviceEnd
                      ])),
                  child: Stack(alignment: Alignment.center, children: [
                    Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                            border:
                                Border.all(color: AppColors.avatarDeviceTeal),
                            borderRadius: BorderRadius.circular(12),
                            gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.deviceFrameStart,
                                  AppColors.deviceFrameEnd
                                ])),
                        child: const CuraOrb(50, cycles: 2)),
                    const Positioned(
                        bottom: 2,
                        child: Icon(Icons.circle,
                            size: 4, color: AppColors.orbMint))
                  ])),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('CURA Mini',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(t('Companion display', 'الشاشة المرافقة'),
                        style: TextStyle(color: context.curaMuted))
                  ])),
              IconButton(
                  tooltip: t('Device management', 'إدارة الأجهزة'),
                  onPressed: () => context.feedback(t(
                      'Simulated status only. No device is paired.',
                      'حالة محاكاة فقط. لا يوجد جهاز مقترن.')),
                  icon: const Icon(Icons.chevron_right))
            ]),
            Divider(height: 1, color: context.curaLine),
            Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  PlanBadge(t('Demo connected', 'اتصال تجريبي')),
                  const Icon(Icons.battery_full, size: 18),
                  Text(context.language == 'ar' ? '٨٢٪' : '82%'),
                  const Icon(Icons.wifi, size: 18)
                ])
          ])
        ]);
  }
}
