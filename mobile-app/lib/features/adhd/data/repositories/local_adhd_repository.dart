import '../../domain/entities/adhd_workspace.dart';
import '../../domain/repositories/adhd_repository.dart';
import '../datasources/local_adhd_source.dart';
import '../models/adhd_workspace_model.dart';

class MockAdhdSource {
  const MockAdhdSource();
  AdhdWorkspace seed(DateTime day) => AdhdWorkspace([
        AdhdTask(
            id: 't1',
            name: 'Plan the week ahead',
            arabic: 'خطط للأسبوع القادم',
            date: day,
            time: '10:00'),
        AdhdTask(
            id: 't2',
            name: 'Organize desk',
            arabic: 'رتّب المكتب',
            date: day,
            time: '13:00',
            minutes: 15),
      ], [], nextId: 3);
}

class LocalAdhdRepository implements AdhdRepository {
  const LocalAdhdRepository(this.source, this.mock);
  final LocalAdhdSource source;
  final MockAdhdSource mock;
  @override
  bool get temporary => source.temporary;
  @override
  Future<AdhdWorkspace> transact(
          String account, DateTime day, bool Function() active,
          [WorkspaceChange? change]) =>
      source.transact<AdhdWorkspace>(account, active, (data) {
        final current =
            data == null ? mock.seed(day) : AdhdWorkspaceModel.decode(data);
        return change == null ? current : change(current);
      }, AdhdWorkspaceModel.encode, writing: change != null);
}
