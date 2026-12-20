import '../../features/focus/presentation/focus_cubit.dart';
import '../../features/focus/presentation/timer_screen.dart';
import '../../features/mood_tracking/domain/check_ins.dart';
import '../../features/mood_tracking/presentation/check_cubit.dart';
import '../../features/mood_tracking/presentation/check_screen.dart';
import '../../features/adhd/presentation/screens/progress_screen.dart';
import '../../features/ai_assistant/presentation/cubit/assistant_cubits.dart';
import '../../features/app_control/presentation/cubit/app_control_cubit.dart';
import '../../features/ai_assistant/presentation/screens/chat_screen.dart';
import '../../features/ai_assistant/presentation/screens/voice_assistant_screen.dart';
import '../../features/app_control/presentation/screens/app_control_screen.dart';
import '../services/auth_session_service.dart';
import '../../features/home/presentation/screens/quick_actions_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/reminders/presentation/screens/planner_screen.dart';
import '../../features/reminders/presentation/cubit/planner_cubit.dart';
import '../../features/adhd/presentation/cubit/adhd_cubit.dart';
import '../../features/adhd/presentation/screens/task_planner_screen.dart';
import '../../features/adhd/presentation/screens/brain_dump_screen.dart';
import '../../features/onboarding/domain/entities/app_mode.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/accessibility_screen.dart';
import '../../features/onboarding/presentation/cubit/mode_cubit.dart';
import '../../features/onboarding/presentation/screens/mode_selection_screen.dart';
import '../../features/onboarding/presentation/screens/privacy_permissions_screen.dart';
import 'package:get_it/get_it.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../widgets/app_shell.dart';
import 'route_names.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<AuthState> stream, Stream<ModeState> modes) {
    _modes = modes.listen((_) => notifyListeners());
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<ModeState> _modes;
  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    _modes.cancel();
    super.dispose();
  }
}

GoRouter get appRouter => GetIt.instance<GoRouter>();

GoRouter createAppRouter(
    AuthCubit authCubit, GoRouterRefreshStream refresh, ModeCubit modes) {
  bool denied(String path, AppMode mode) =>
      (RouteNames.adhdOnly.contains(path) && mode != AppMode.adhd) ||
      (RouteNames.normalOnly.contains(path) && mode != AppMode.normal) ||
      (path == RouteNames.timer &&
          mode != AppMode.normal &&
          mode != AppMode.adhd);
  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final authStatus = authCubit.state.status;
      final location = state.matchedLocation;
      final fullUri = state.uri.toString();

      // Still checking session or submitting auth: keep current route.
      if (authStatus == AuthStatus.initial ||
          authStatus == AuthStatus.loading) {
        return null;
      }

      final isAuthenticated = authStatus == AuthStatus.authenticated;

      if (!isAuthenticated) {
        if (RouteNames.isPublicAuthRoute(location)) {
          return null;
        }
        // Preserve pending deep link if coming from a protected route.
        if (location != RouteNames.splash &&
            RouteNames.isSafeInternalRedirect(fullUri)) {
          return '${RouteNames.login}?from=${Uri.encodeComponent(fullUri)}';
        }
        return RouteNames.login;
      }

      final from = state.uri.queryParameters['from'];
      final resume = RouteNames.isSafeInternalRedirect(from) ? from : null;
      final destination =
          RouteNames.isSafeInternalRedirect(fullUri) ? fullUri : resume;
      String setup(String path) => destination == null
          ? path
          : Uri(path: path, queryParameters: {'from': destination}).toString();
      final mode = modes.state;
      if (mode.needsPrivacy) {
        return location == RouteNames.privacy
            ? null
            : setup(RouteNames.privacy);
      }
      if (location == RouteNames.privacy || location == RouteNames.modes) {
        return null;
      }
      if (mode.selected == null) {
        if (mode.saving && RouteNames.isPublicAuthRoute(location)) return null;
        return setup(RouteNames.modes);
      }
      if (denied(location, mode.selected!)) return RouteNames.home;
      if (RouteNames.isPublicAuthRoute(location)) {
        return resume ?? RouteNames.home;
      }
      return null;
    },
    routes: [
      GoRoute(
          path: RouteNames.settings,
          builder: (_, __) => const _ProtectedSetup(child: SettingsScreen())),
      GoRoute(
          path: RouteNames.access,
          builder: (_, __) =>
              const _ProtectedSetup(child: AccessibilityScreen())),
      GoRoute(
          path: RouteNames.previewModes,
          builder: (_, __) => const ModeSelectionScreen(preview: true)),
      GoRoute(
          path: RouteNames.privacy,
          builder: (_, __) =>
              const _ProtectedSetup(child: PrivacyPermissionsScreen())),
      GoRoute(
          path: RouteNames.modes,
          builder: (_, __) =>
              const _ProtectedSetup(child: ModeSelectionScreen())),
      GoRoute(
          path: RouteNames.onboarding,
          builder: (_, __) => const OnboardingScreen()),
      for (final path in [RouteNames.forgot, RouteNames.forgotPassword])
        GoRoute(path: path, builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => BlocBuilder<AuthCubit, AuthState>(
          bloc: authCubit,
          builder: (context, auth) {
            final selected = context.watch<ModeCubit>().state.selected;
            final path = state.uri.path;
            // A protected deep link can arrive before restoration completes.
            if (auth.status != AuthStatus.authenticated ||
                selected == null ||
                denied(path, selected) ||
                modes.state.needsPrivacy) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final shell = AppShell(
              currentLocation: path,
              child: child,
            );
            if (selected != AppMode.adhd && selected != AppMode.normal) {
              return shell;
            }
            return MultiBlocProvider(
                key: ValueKey((
                  selected,
                  auth.user!.id,
                  auth.user!.email,
                  GetIt.instance<AuthSessionService>().generation
                )),
                providers: [
                  BlocProvider(
                      create: (_) => GetIt.instance<FocusCubit>()..load(),
                      lazy: false),
                  if (selected == AppMode.adhd) ...[
                    BlocProvider(
                        create: (_) => GetIt.instance<AdhdCubit>()..load()),
                    BlocProvider(
                        create: (_) => GetIt.instance<CheckCubit>()..load()),
                  ] else ...[
                    BlocProvider(
                        create: (_) => GetIt.instance<PlannerCubit>()
                          ..watchClock()
                          ..load()),
                    BlocProvider(create: (_) => GetIt.instance<ChatCubit>()),
                  ]
                ],
                child: shell);
          },
        ),
        routes: [
          GoRoute(
              path: RouteNames.timer, builder: (_, __) => const TimerScreen()),
          GoRoute(
              path: RouteNames.progress,
              builder: (_, __) => const ProgressScreen()),
          GoRoute(
              path: RouteNames.focus,
              builder: (_, __) => const CheckScreen(CheckKind.focus)),
          GoRoute(
              path: RouteNames.mood,
              builder: (_, __) => const CheckScreen(CheckKind.mood)),
          GoRoute(
              path: RouteNames.planner,
              builder: (_, __) => const TaskPlannerScreen()),
          GoRoute(
              path: RouteNames.brain,
              builder: (_, __) => const BrainDumpScreen()),
          GoRoute(
              path: RouteNames.chat, builder: (_, __) => const ChatScreen()),
          GoRoute(
              path: RouteNames.voice,
              builder: (_, __) => BlocProvider(
                  create: (_) => GetIt.instance<VoiceAssistantCubit>(),
                  child: const VoiceAssistantScreen())),
          GoRoute(
              path: RouteNames.apps,
              builder: (_, __) => BlocProvider(
                  create: (_) => GetIt.instance<AppControlCubit>(),
                  child: const AppControlScreen())),
          GoRoute(
              path: RouteNames.actions,
              builder: (_, __) => const QuickActionsScreen()),
          GoRoute(
              path: RouteNames.reminders,
              builder: (_, __) => const PlannerScreen()),
          GoRoute(
              path: RouteNames.schedule,
              builder: (_, __) => BlocProvider(
                  create: (_) => GetIt.instance<ScheduleCubit>(),
                  child: const PlannerScreen(schedule: true))),
          GoRoute(
              path: RouteNames.notifications,
              builder: (_, __) => const NotificationsScreen()),
          GoRoute(
            path: RouteNames.home,
            builder: (_, __) => const HomeScreen(),
          ),
        ],
      ),
    ],
  );
}

class _ProtectedSetup extends StatelessWidget {
  const _ProtectedSetup({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      context.watch<AuthCubit>().state.status == AuthStatus.authenticated
          ? child
          : const Scaffold(body: Center(child: CircularProgressIndicator()));
}
