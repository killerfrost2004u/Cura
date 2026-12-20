enum AppCategory { media, messaging, utilities }

enum SupportedApp { spotify, whatsApp, maps, calendar, mini }

enum AppCommandResult { disconnected, schedule, deviceUnavailable }

class AppCommand {
  const AppCommand(this.app, this.category);
  final SupportedApp app;
  final AppCategory category;
}

abstract interface class AppControlRepository {
  List<AppCommand> get catalog;
  AppCommandResult preview(SupportedApp app);
}

class GetSupportedApps {
  const GetSupportedApps(this.repository);
  final AppControlRepository repository;
  List<AppCommand> call(AppCategory? category, String query,
      String Function(SupportedApp) searchText) {
    final term = query.trim().toLowerCase();
    return repository.catalog
        .where((item) =>
            (category == null || item.category == category) &&
            searchText(item.app).toLowerCase().contains(term))
        .toList();
  }
}

class PreviewAppCommand {
  const PreviewAppCommand(this.repository);
  final AppControlRepository repository;
  AppCommandResult call(SupportedApp app) => repository.preview(app);
}
