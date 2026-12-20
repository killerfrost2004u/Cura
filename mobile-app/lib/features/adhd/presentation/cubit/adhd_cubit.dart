import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/auth_session_service.dart';
import '../../domain/entities/adhd_workspace.dart';
import '../../domain/repositories/adhd_repository.dart';
import '../../domain/usecases/manage_adhd.dart';

class AdhdState {
  const AdhdState(
      {this.workspace,
      this.running,
      this.busy = false,
      this.failed = false,
      this.temporary = false});
  final AdhdWorkspace? workspace;
  final String? running;
  final bool busy, failed, temporary;
}

class AdhdCubit extends Cubit<AdhdState> {
  AdhdCubit(this.actions, this.account, this.sessions, this.authorized)
      : snapshot = sessions.capture(),
        super(const AdhdState());
  final ManageAdhd actions;
  final String account;
  final AuthSessionService sessions;
  final AuthSessionSnapshot snapshot;
  final bool Function() authorized;
  bool get active => !isClosed && sessions.isCurrent(snapshot) && authorized();

  void toggleRunning() {
    final id = state.workspace?.current?.id;
    if (!active || state.busy || id == null) return;
    emit(AdhdState(
        workspace: state.workspace,
        running: state.running == id ? null : id,
        temporary: state.temporary));
  }

  Future<bool> load() => _apply(null);
  Future<bool> submit(WorkspaceChange change) => _apply(change);
  Future<bool> _apply(WorkspaceChange? change) async {
    if (!active || state.busy || (change != null && state.workspace == null)) {
      return false;
    }
    final old = state;
    emit(AdhdState(
        workspace: old.workspace,
        running: old.running,
        busy: true,
        temporary: old.temporary));
    try {
      final data = await actions.repository
          .transact(account, actions.today, () => active, change);
      if (!active) return false;
      emit(AdhdState(
          workspace: data,
          running: data.current?.id == old.running ? old.running : null,
          temporary: actions.repository.temporary));
      return true;
    } catch (_) {
      if (active) {
        emit(AdhdState(
            workspace: old.workspace,
            running: old.running,
            failed: true,
            temporary: old.temporary));
      }
      return false;
    }
  }
}
