import 'features/onboarding/domain/entities/app_mode.dart';
import 'features/onboarding/presentation/cubit/mode_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/accessibility/accessibility_cubit.dart';
import 'core/di/injection_container.dart';
import 'core/localization/locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/services/prefs_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'l10n/app_localizations.dart';

class CuraApp extends StatefulWidget {
  const CuraApp({super.key});
  @override
  State<CuraApp> createState() => _CuraAppState();
}

class _CuraAppState extends State<CuraApp> {
  @override
  void initState() {
    super.initState();
    final auth = sl<AuthCubit>();
    if (auth.state.status == AuthStatus.initial) {
      auth.checkSession();
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(providers: [
        BlocProvider.value(value: sl<AuthCubit>()),
        BlocProvider.value(value: sl<ModeCubit>()),
        BlocProvider.value(value: sl<ThemeCubit>()),
        BlocProvider.value(value: sl<LocaleCubit>()),
        BlocProvider.value(value: sl<AccessibilityCubit>()),
      ], child: const _CuraMaterialApp());
}

class _CuraMaterialApp extends StatelessWidget {
  const _CuraMaterialApp();
  @override
  Widget build(BuildContext context) {
    final simplified = context
        .select((ModeCubit cubit) => cubit.state.selected == AppMode.alz);
    final locale = context.watch<LocaleCubit>().state;
    final access = context.watch<AccessibilityCubit>().state;
    return MaterialApp.router(
        title: 'CURA',
        debugShowCheckedModeBanner: false,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        locale: PrefsService.isLanguageSelected ? locale : null,
        themeMode: context.watch<ThemeCubit>().state,
        themeAnimationDuration:
            access.reduceMotion ? Duration.zero : kThemeAnimationDuration,
        theme: AppTheme.build(Brightness.light, false,
            highContrast: access.highContrast),
        darkTheme: AppTheme.build(Brightness.dark, false,
            highContrast: access.highContrast),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          final arabic = Localizations.localeOf(context).languageCode == 'ar';
          final contrast = media.highContrast || access.highContrast;
          final theme = AppTheme.build(Theme.of(context).brightness, arabic,
              highContrast: contrast);
          return MediaQuery(
              data: media.copyWith(
                textScaler: media.textScaler.clamp(
                    minScaleFactor: simplified && access.textScale < 1.14
                        ? 1.14
                        : access.textScale),
                disableAnimations:
                    media.disableAnimations || access.reduceMotion,
                highContrast: contrast,
              ),
              child: Theme(data: theme, child: child!));
        },
        routerConfig: appRouter);
  }
}
