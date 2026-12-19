import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../domain/entities/app_mode.dart';
import '../cubit/mode_cubit.dart';
import '../widgets/mode_style.dart';
import '../widgets/setup_page.dart';

class ModeSelectionScreen extends StatelessWidget {
  const ModeSelectionScreen({super.key, this.preview = false});
  final bool preview;

  Future<void> _confirm(BuildContext context, AppMode mode) async {
    final cubit = context.read<ModeCubit>();
    final t = context.t;
    final confirmed = await showDialog<bool>(
        context: context,
        barrierColor: AppColors.ink.withValues(alpha: .69),
        builder: (dialog) => Dialog(
            insetPadding: const EdgeInsets.all(12),
            backgroundColor: dialog.curaSurface,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: dialog.curaLine)),
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(15),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 13,
                    children: [
                      Row(children: [
                        Expanded(
                            child: Semantics(
                                header: true,
                                child: Text(
                                    t('Confirm interface change',
                                        'تأكيد تغيير الواجهة'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge))),
                        const CloseButton()
                      ]),
                      Row(spacing: 10, children: [
                        Icon(mode.icon, color: mode.color(context)),
                        Expanded(
                            child: Text(mode.title(context),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)))
                      ]),
                      Text(t('Your local demo data will remain available.',
                          'ستظل بيانات المعاينة المحلية متاحة.')),
                      if (mode == AppMode.care)
                        Text(t(
                            'This interface does not grant access to patient data.',
                            'لا تتيح هذه الواجهة الوصول إلى بيانات المرضى.')),
                      if (preview)
                        Text(t('Sign in to save this choice.',
                            'سجّل الدخول لحفظ اختيارك.')),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        AppButton(
                            label: t('Use this mode', 'استخدم هذا الوضع'),
                            onPressed: () => Navigator.pop(dialog, true)),
                        AppButton(
                            label: t('Cancel', 'إلغاء'),
                            kind: ButtonKind.secondary,
                            onPressed: () => Navigator.pop(dialog, false))
                      ])
                    ]))));
    if (confirmed != true || !context.mounted) return;
    if (preview) {
      cubit.preview(mode);
      context.go(RouteNames.login);
    } else if (await cubit.select(mode) && context.mounted) {
      SetupPage.proceed(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ModeCubit>().state;
    return SetupPage(
        title: context.t('Choose a mode', 'اختيار الوضع'),
        preview: preview,
        children: [
          Text(
              context.t(
                  'Pick the interface you prefer. You can change it any time; CURA does not diagnose or assign a mode.',
                  'اختر الواجهة المفضلة. يمكنك تغييرها في أي وقت؛ لا يشخّص CURA الحالات ولا يعيّن وضعًا تلقائيًا.'),
              style: TextStyle(color: context.curaMuted)),
          for (final mode in AppMode.values)
            ModeTile(mode,
                selected: state.selected == mode,
                onTap: state.saving ? null : () => _confirm(context, mode))
        ]);
  }
}
