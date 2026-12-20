class RouteNames {
  const RouteNames._();

  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';

  // Phase 1+ planned route constants (handled safely in Phase 0)
  static const onboarding = '/onboarding';
  static const forgot = '/forgot';
  static const forgotPassword = '/forgot-password';
  static const previewModes = '/onboarding/modes';
  static const modes = '/modes';
  static const privacy = '/privacy';
  static const settings = '/settings';
  static const access = '/accessibility';
  static const devices = '/devices';
  static const actions = '/actions';
  static const reminders = '/reminders';
  static const schedule = '/schedule';
  static const voice = '/voice', chat = '/chat', apps = '/apps';
  static const planner = '/planner', brain = '/brain';
  static const timer = '/timer',
      focus = '/focus',
      mood = '/mood',
      progress = '/progress';
  static const adhdOnly = {planner, brain, focus, mood, progress};
  static const normalOnly = {
    voice,
    chat,
    apps,
    actions,
    reminders,
    schedule,
    notifications
  };
  static const notifications = '/notifications';

  static bool isPublicAuthRoute(String location) {
    final path = Uri.tryParse(location)?.path ?? location;
    return const {
      splash,
      onboarding,
      previewModes,
      login,
      register,
      forgot,
      forgotPassword
    }.contains(path);
  }

  static bool isSafeInternalRedirect(String? target) {
    if (target == null || target.isEmpty) return false;
    if (!target.startsWith('/') || target.startsWith('//')) return false;
    // Only registered protected routes may be resumed after sign-in.
    return const {home, timer, settings, access, ...adhdOnly, ...normalOnly}
        .contains(Uri.tryParse(target)?.path);
  }
}
