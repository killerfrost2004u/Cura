import '../services/secure_collection.dart';
import '../../features/focus/domain/focus_timer.dart';
import '../../features/focus/data/local_focus_repository.dart';
import '../../features/focus/presentation/focus_cubit.dart';
import '../../features/mood_tracking/domain/check_ins.dart';
import '../../features/mood_tracking/data/local_check_repository.dart';
import '../../features/mood_tracking/presentation/check_cubit.dart';
import '../../features/ai_assistant/presentation/cubit/assistant_cubits.dart';
import '../../features/app_control/presentation/cubit/app_control_cubit.dart';
import '../../features/ai_assistant/domain/repositories/assistant_repository.dart';
import '../../features/ai_assistant/data/assistant_mock_data_source.dart';
import '../../features/ai_assistant/domain/usecases/assistant_actions.dart';
import '../../features/app_control/domain/app_commands.dart';
import '../../features/app_control/data/app_control_mock_data_source.dart';
import '../../features/reminders/data/datasources/local_plan_source.dart';
import '../../features/reminders/data/repositories/local_plan_repository.dart';
import '../../features/reminders/domain/repositories/plan_repository.dart';
import '../../features/reminders/domain/usecases/manage_plan.dart';
import '../../features/reminders/presentation/cubit/planner_cubit.dart';
import '../../features/auth/domain/usecases/update_display_name.dart';
import '../../features/onboarding/presentation/cubit/mode_cubit.dart';
import '../../features/auth/domain/usecases/recover_password.dart';
import '../storage/secure_storage_service.dart';
import '../router/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../features/adhd/data/datasources/local_adhd_source.dart';
import '../../features/adhd/data/repositories/local_adhd_repository.dart';
import '../../features/adhd/domain/repositories/adhd_repository.dart';
import '../../features/adhd/domain/usecases/manage_adhd.dart';
import '../../features/adhd/presentation/cubit/adhd_cubit.dart';
import '../../features/onboarding/domain/entities/app_mode.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_mock_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/login.dart';
import '../../features/auth/domain/usecases/logout.dart';
import '../../features/auth/domain/usecases/register.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../accessibility/accessibility_cubit.dart';
import '../config/app_config.dart';
import '../localization/locale_cubit.dart';
import '../network/api_client_factory.dart';
import '../network/api_interceptors.dart';
import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../services/auth_session_service.dart';
import '../services/prefs_service.dart';
import '../services/token_storage_service.dart';
import '../theme/theme_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initServiceLocator({
  bool? useMockData,
  SharedPreferences? sharedPreferences,
  FlutterSecureStorage? secureStorage,
}) async {
  final mockMode = useMockData ?? AppConfig.useMockData;

  await PrefsService.init(preferences: sharedPreferences);

  sl.registerLazySingleton<FlutterSecureStorage>(
      () => secureStorage ?? const FlutterSecureStorage());
  sl.registerLazySingleton(() => SecureStorageService(sl()));
  sl.registerLazySingleton<TokenStorageService>(
    () => TokenStorageService(secureStorage: secureStorage),
  );

  sl.registerLazySingleton<AuthSessionService>(
    () => mockMode ? AuthSessionService.mock() : AuthSessionService(),
    dispose: (service) => service.dispose(),
  );

  String activeAccount() {
    final user = sl<AuthCubit>().state.user!;
    return mockMode
        ? 'demo.${user.email.trim().toLowerCase()}'
        : 'live.${user.id}';
  }

  bool Function() guard(String account, {required bool shared}) {
    final sessions = sl<AuthSessionService>();
    final snapshot = sessions.capture();
    final modes = sl<ModeCubit>();
    final mode = modes.state.selected;
    return () =>
        sessions.isCurrent(snapshot) &&
        !modes.state.needsPrivacy &&
        modes.state.selected == mode &&
        (mode == AppMode.adhd || shared && mode == AppMode.normal) &&
        sl<AuthCubit>().state.user != null &&
        activeAccount() == account;
  }

  sl.registerLazySingleton<FocusRepository>(() =>
      LocalFocusRepository(SecureCollection(sl(), LocalFocusRepository.key)));
  sl.registerLazySingleton(
      () => ManageTimer(sl(), () => DateTime.now().millisecondsSinceEpoch));
  sl.registerFactory(() {
    final account = activeAccount();
    return FocusCubit(sl(), account, guard(account, shared: true));
  });
  sl.registerLazySingleton<CheckRepository>(() =>
      LocalCheckRepository(SecureCollection(sl(), LocalCheckRepository.key)));
  sl.registerLazySingleton(() => ManageChecks(sl(), DateTime.now));
  sl.registerFactory(() {
    final account = activeAccount();
    return CheckCubit(sl(), account, guard(account, shared: false));
  });

  sl.registerLazySingleton(() => LocalAdhdSource(sl()));
  sl.registerLazySingleton(() => const MockAdhdSource());
  sl.registerLazySingleton<AdhdRepository>(
      () => LocalAdhdRepository(sl(), sl()));
  sl.registerLazySingleton(() => ManageAdhd(sl()));
  sl.registerFactory(() {
    final account = activeAccount();
    final modes = sl<ModeCubit>();
    return AdhdCubit(
        sl(),
        account,
        sl(),
        () =>
            modes.state.selected == AppMode.adhd &&
            !modes.state.needsPrivacy &&
            sl<AuthCubit>().state.user != null &&
            activeAccount() == account);
  });

  sl.registerLazySingleton(() => LocalPlanSource(sl()));
  sl.registerLazySingleton(() => const MockPlanSource());
  sl.registerLazySingleton<PlanRepository>(
      () => LocalPlanRepository(sl(), sl()));
  sl.registerLazySingleton(() => LoadPlan(sl()));
  sl.registerLazySingleton(() => SavePlan(sl()));
  sl.registerFactory(() {
    return PlannerCubit(sl(), sl(), sl(), activeAccount());
  });
  sl.registerFactory(() => ScheduleCubit(DateTime.now()));
  // The assistant and command catalog always run locally, including with live auth.
  sl.registerLazySingleton<AssistantRepository>(AssistantMockDataSource.new);
  sl.registerLazySingleton(() => SendChatMessage(sl()));
  sl.registerLazySingleton(() => AdvanceVoiceDemo(sl()));
  sl.registerFactory(() => ChatCubit(sl(), sl()));
  sl.registerFactory(() => VoiceAssistantCubit(sl(), sl()));
  sl.registerLazySingleton<AppControlRepository>(AppControlMockDataSource.new);
  sl.registerLazySingleton(() => GetSupportedApps(sl()));
  sl.registerLazySingleton(() => PreviewAppCommand(sl()));
  sl.registerFactory(() => AppControlCubit(sl(), sl()));

  sl.registerLazySingleton<NetworkInfo>(() => const NetworkInfoImpl());

  sl.registerLazySingleton<DioClient>(() {
    final dio = ApiClientFactory.create(baseUrl: AppConfig.apiBaseUrl);
    dio.interceptors.addAll([
      if (!mockMode) AuthInterceptor(sl<TokenStorageService>()),
      const SanitizedLogInterceptor(),
    ]);
    return DioClient(dio);
  }, dispose: (client) => client.dio.close(force: true));

  // Auth feature
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => mockMode
        ? const AuthMockDataSource()
        : AuthRemoteDataSourceImpl(sl<DioClient>(), sl<TokenStorageService>()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      sl<AuthRemoteDataSource>(),
      sl<AuthSessionService>(),
    ),
  );

  sl.registerLazySingleton(() => Login(sl<AuthRepository>()));
  sl.registerLazySingleton(() => Register(sl<AuthRepository>()));
  sl.registerLazySingleton(() => Logout(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GetCurrentUser(sl<AuthRepository>()));

  sl.registerLazySingleton(() => UpdateDisplayName(sl()));
  sl.registerLazySingleton(() => RecoverPassword(sl()));
  sl.registerLazySingleton(() => ModeCubit(sl(), mock: mockMode),
      dispose: (cubit) => cubit.close());
  sl.registerLazySingleton(
      () =>
          GoRouterRefreshStream(sl<AuthCubit>().stream, sl<ModeCubit>().stream),
      dispose: (refresh) => refresh.dispose());
  sl.registerLazySingleton<GoRouter>(() => createAppRouter(sl(), sl(), sl()),
      dispose: (router) => router.dispose());

  // Authoritative AuthCubit singleton shared by CuraApp and GoRouter
  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      updateDisplayName: sl(),
      recover: sl(),
      login: sl<Login>(),
      register: sl<Register>(),
      logout: sl<Logout>(),
      getCurrentUser: sl<GetCurrentUser>(),
    ),
    dispose: (cubit) => cubit.close(),
  );

  sl.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(),
    dispose: (cubit) => cubit.close(),
  );

  sl.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(),
    dispose: (cubit) => cubit.close(),
  );

  sl.registerLazySingleton<AccessibilityCubit>(
    () => AccessibilityCubit(),
    dispose: (cubit) => cubit.close(),
  );
}

Future<void> configureDependencies() => initServiceLocator();
