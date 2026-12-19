import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/services/auth_session_service.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/cura_link_row.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../onboarding/domain/entities/app_mode.dart';
import '../../../onboarding/presentation/cubit/mode_cubit.dart';
import '../../../onboarding/presentation/widgets/mode_style.dart';
import '../../../onboarding/presentation/widgets/setup_page.dart';
import '../../../splash/presentation/screens/splash_screen.dart';
import '../widgets/settings_panel.dart';
import '../widgets/profile_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final form = GlobalKey<FormState>();
  late final name =
      TextEditingController(text: context.read<AuthCubit>().state.user!.name);
  final session = sl<AuthSessionService>();
  bool saving = false;
  bool? saved;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving || !session.isMock || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      saving = true;
      saved = null;
    });
    final ok = await context.read<AuthCubit>().updateDisplayName(name.text);
    if (!mounted) return;
    if (ok) name.text = name.text.trim();
    setState(() {
      saving = false;
      saved = ok;
    });
  }

  void unavailable(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> confirmLogout() async {
    final snapshot = session.capture();
    final t = context.t;
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
                scrollable: true,
                title: Text(session.isMock
                    ? t('End demo session?', 'إنهاء الجلسة التجريبية؟')
                    : t('Sign out?', 'تسجيل الخروج؟')),
                content: Text(t(
                    'You will return to sign in. Your mode and privacy preferences stay on this device.',
                    'ستعود إلى تسجيل الدخول. تبقى تفضيلات الوضع والخصوصية على هذا الجهاز.')),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialog, false),
                      child: Text(t('Cancel', 'إلغاء'))),
                  TextButton(
                      style: TextButton.styleFrom(
                          foregroundColor: context.curaDanger),
                      onPressed: () => Navigator.pop(dialog, true),
                      child: Text(t('Sign out', 'تسجيل الخروج')))
                ]));
    if (confirmed == true && mounted && session.isCurrent(snapshot)) {
      await context.read<AuthCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    if (user == null) return const SizedBox.shrink();
    final t = context.t;
    final l = AppLocalizations.of(context);
    final modes = context.watch<ModeCubit>();
    final mode = modes.state.selected;
    return SetupPage(title: l.navProfileSettings, children: [
      Form(
          key: form,
          child: SettingsPanel(children: [
            Row(spacing: 10, children: [
              Icon(Icons.account_circle_outlined,
                  color: context.curaMint, size: 36),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(user.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(user.email,
                        textDirection: TextDirection.ltr,
                        style:
                            TextStyle(color: context.curaMuted, fontSize: 14))
                  ]))
            ]),
            AppTextField(
                controller: name,
                label: t('Display name', 'الاسم المعروض'),
                enabled: session.isMock && !saving,
                submit: save,
                validator: (text) => text == null || text.trim().isEmpty
                    ? t('Enter your name.', 'أدخل اسمك.')
                    : null),
            ProfilePreferences(
                appearance: context.watch<ThemeCubit>().state,
                locale: Localizations.localeOf(context).languageCode,
                onTheme: context.read<ThemeCubit>().setThemeMode,
                onLanguage: context.read<LocaleCubit>().changeLanguage),
            if (session.isMock)
              AppButton(
                  label: t('Save profile', 'حفظ الملف'),
                  isLoading: saving,
                  onPressed: save)
            else
              Text(t(
                  'Display name editing is unavailable until the profile service is connected.',
                  'تعديل الاسم غير متاح حتى يتم ربط خدمة الملف الشخصي.')),
            if (saved != null)
              Semantics(
                  liveRegion: true,
                  child: Text(
                      saved!
                          ? t('Profile updated for this session.',
                              'تم تحديث الملف لهذه الجلسة.')
                          : t('Profile update failed. Please try again.',
                              'تعذر تحديث الملف. حاول مرة أخرى.'),
                      style: TextStyle(
                          color:
                              saved! ? context.curaText : context.curaDanger)))
          ])),
      CuraLinkRow(
          icon: Icons.layers_outlined,
          title: l.navModes,
          description: mode?.title(context),
          color: mode?.color(context),
          onTap: () => context.push(RouteNames.modes)),
      CuraLinkRow(
          icon: Icons.shield_outlined,
          title: l.navPrivacy,
          onTap: () => context.push(RouteNames.privacy)),
      CuraLinkRow(
          icon: Icons.accessibility_new,
          title: l.navAccessibility,
          onTap: () => context.push(RouteNames.access)),
      CuraLinkRow(
          icon: Icons.notifications_outlined,
          title: l.navNotifications,
          onTap: mode == AppMode.normal
              ? () => context.push(RouteNames.notifications)
              : () => unavailable(t(
                  'Notification delivery is unavailable. The demo choice is saved locally.',
                  'إرسال الإشعارات غير متاح. يُحفظ التفضيل التجريبي محليًا.'))),
      CuraLinkRow(
          icon: Icons.smartphone,
          title: t('Device management', 'إدارة الأجهزة'),
          onTap: () => unavailable(t(
              'Device pairing and biometric sign-in are unavailable.',
              'إقران الأجهزة وتسجيل الدخول بالبصمة غير متاحين.'))),
      CuraLinkRow(
          icon: Icons.auto_awesome_outlined,
          title: t('Splash screen', 'شاشة الترحيب'),
          onTap: () => showDialog<void>(
              context: context,
              builder: (_) =>
                  const Dialog.fullscreen(child: SplashScreen(preview: true)))),
      SettingsPanel(children: [
        Row(spacing: 8, children: [
          Icon(Icons.shield_outlined, size: 18, color: context.curaMint),
          Expanded(
              child: Text(t('Session data', 'بيانات الجلسة'),
                  style: Theme.of(context).textTheme.titleMedium))
        ]),
        Text(session.isMock
            ? t('This demo session is saved on this device. Signing out clears the session and display name.',
                'تُحفظ الجلسة التجريبية على هذا الجهاز. يمسح تسجيل الخروج الجلسة والاسم المعروض.')
            : t('Signed in on this device.',
                'تم تسجيل الدخول على هذا الجهاز.')),
        PreferenceCheck(
            t('Demo notification preference', 'تفضيل الإشعارات التجريبي'),
            modes.state.preferences.allowed
                .contains(ConsentOption.notifications),
            modes.state.saving
                ? null
                : (value) => modes.toggle(ConsentOption.notifications, value)),
        Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
                kind: ButtonKind.danger,
                label: session.isMock
                    ? t('End demo session', 'إنهاء الجلسة التجريبية')
                    : t('Sign out', 'تسجيل الخروج'),
                onPressed: saving ? null : confirmLogout))
      ])
    ]);
  }
}
