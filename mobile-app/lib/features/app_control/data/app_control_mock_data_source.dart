import '../domain/app_commands.dart';

class AppControlMockDataSource implements AppControlRepository {
  @override
  List<AppCommand> get catalog => const [
        AppCommand(SupportedApp.spotify, AppCategory.media),
        AppCommand(SupportedApp.whatsApp, AppCategory.messaging),
        AppCommand(SupportedApp.maps, AppCategory.utilities),
        AppCommand(SupportedApp.calendar, AppCategory.utilities),
        AppCommand(SupportedApp.mini, AppCategory.utilities)
      ];
  @override
  AppCommandResult preview(SupportedApp app) => switch (app) {
        SupportedApp.calendar => AppCommandResult.schedule,
        SupportedApp.mini => AppCommandResult.deviceUnavailable,
        _ => AppCommandResult.disconnected,
      };
}
