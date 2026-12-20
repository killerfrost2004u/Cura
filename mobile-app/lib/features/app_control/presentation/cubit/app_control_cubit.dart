import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/app_commands.dart';

class AppControlState {
  const AppControlState({this.query = '', this.category, this.result});
  final String query;
  final AppCategory? category;
  final SupportedApp? result;
}

class AppControlCubit extends Cubit<AppControlState> {
  AppControlCubit(this._get, this._preview) : super(const AppControlState());
  final GetSupportedApps _get;
  final PreviewAppCommand _preview;
  List<AppCommand> matches(String Function(SupportedApp) searchText) =>
      _get(state.category, state.query, searchText);
  void search(String query) =>
      emit(AppControlState(query: query, category: state.category));
  void filter(AppCategory? category) =>
      emit(AppControlState(query: state.query, category: category));
  AppCommandResult test(SupportedApp app) {
    final result = _preview(app);
    emit(AppControlState(
        query: state.query,
        category: state.category,
        result: result == AppCommandResult.schedule ? null : app));
    return result;
  }
}
