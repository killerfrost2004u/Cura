import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/adhd_workspace.dart';
import '../cubit/adhd_cubit.dart';
import '../../../../core/widgets/normal_page.dart';

export '../../../../core/widgets/task_panel.dart';

class AdhdPage extends StatelessWidget {
  const AdhdPage(
      {required this.title,
      required this.content,
      this.root = false,
      super.key});
  final String title;
  final bool root;
  final List<Widget> Function(AdhdCubit, AdhdState, AdhdWorkspace) content;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cubit = context.watch<AdhdCubit>();
    final state = cubit.state;
    final data = state.workspace;
    return ModePage(adhd: true, root: root, title: title, children: [
      if (state.temporary)
        Semantics(liveRegion: true, child: Text(l.adhdTemporary)),
      if (state.failed)
        Semantics(
            liveRegion: true,
            child: Text(data == null ? l.adhdLoadError : l.adhdSaveError,
                style: TextStyle(color: context.curaDanger))),
      if (data != null)
        ...content(cubit, state, data)
      else if (state.failed)
        AppButton(label: l.adhdRetry, onPressed: cubit.load)
      else
        Center(child: CircularProgressIndicator(semanticsLabel: l.adhdLoading))
    ]);
  }
}

Map<TaskCategory, String> categories(AppLocalizations l) => {
      TaskCategory.personal: l.taskPersonal,
      TaskCategory.medication: l.taskMedication,
      TaskCategory.wellness: l.taskWellness
    };
