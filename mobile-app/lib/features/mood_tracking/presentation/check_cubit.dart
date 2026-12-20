import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/check_ins.dart';

class CheckState {
  const CheckState(
      {this.entries, this.busy = false, this.failed = false, this.saved});
  final List<CheckIn>? entries;
  final bool busy, failed;
  final CheckKind? saved;
  Iterable<CheckIn> history(CheckKind kind) =>
      (entries ?? const <CheckIn>[]).where((e) => e.kind == kind);
}

class CheckCubit extends Cubit<CheckState> {
  CheckCubit(this.actions, this.account, this.authorized)
      : super(const CheckState());
  final ManageChecks actions;
  final String account;
  final bool Function() authorized;
  bool get active => !isClosed && authorized();
  Future<bool> load() => _apply(null, null, '');
  Future<bool> save(CheckKind kind, int? value, String note) =>
      _apply(kind, value, note);
  Future<bool> _apply(CheckKind? kind, int? value, String note) async {
    if (!active ||
        state.busy ||
        kind != null && (value == null || state.entries == null)) {
      return false;
    }
    final old = state.entries;
    emit(CheckState(entries: old, busy: true));
    try {
      final entries = kind == null
          ? await actions.load(account, () => active)
          : await actions.save(account, () => active, kind, value, note);
      if (!active) return false;
      emit(CheckState(entries: entries, saved: kind));
      return true;
    } catch (_) {
      if (active) emit(CheckState(entries: old, failed: true));
      return false;
    }
  }
}
