import '../entities/adhd_workspace.dart';

typedef WorkspaceChange = AdhdWorkspace Function(AdhdWorkspace);

abstract interface class AdhdRepository {
  bool get temporary;
  Future<AdhdWorkspace> transact(
      String account, DateTime day, bool Function() active,
      [WorkspaceChange? change]);
}
