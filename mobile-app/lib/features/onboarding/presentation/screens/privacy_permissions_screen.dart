import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/accessibility/accessibility_cubit.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../domain/entities/app_mode.dart';
import '../cubit/mode_cubit.dart';
import '../widgets/setup_page.dart';

class PrivacyPermissionsScreen extends StatelessWidget {
  const PrivacyPermissionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cubit = context.watch<ModeCubit>();
    final state = cubit.state;
    final target =
        context.watch<AccessibilityCubit>().state.largeTargets ? 56.0 : 48.0;
    final labels = {
      ConsentOption.microphone: (
        t('Microphone', 'الميكروفون'),
        t('Voice input', 'الإدخال الصوتي')
      ),
      ConsentOption.notifications: (
        t('Notifications', 'الإشعارات'),
        t('Reminder alerts', 'تنبيهات التذكيرات')
      ),
      ConsentOption.location: (
        t('Location sharing', 'مشاركة الموقع'),
        t('Share location with an authorized caregiver in a connected product',
            'مشاركة الموقع مع مقدّم رعاية مخوّل في منتج متصل')
      ),
      ConsentOption.bluetooth: (
        t('Bluetooth', 'البلوتوث'),
        t('Pair companion hardware', 'إقران الجهاز المرافق')
      ),
      ConsentOption.sharing: (
        t('Data sharing consent', 'الموافقة على مشاركة البيانات'),
        t('Allow only approved sharing', 'السماح بالمشاركة المعتمدة فقط')
      )
    };
    return SetupPage(
        title: t('Permissions & privacy', 'الأذونات والخصوصية'),
        children: [
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                  color: context.curaSurface2,
                  borderRadius: BorderRadius.circular(10),
                  border: BorderDirectional(
                      start: BorderSide(width: 3, color: context.curaCyan))),
              child: Text(t(
                  'Preview preferences only. No device permissions are requested and no data leaves this preview.',
                  'تفضيلات معاينة فقط. لا تُطلب أذونات الجهاز ولا تغادر أي بيانات هذه المعاينة.'))),
          for (final item in labels.entries)
            Material(
                color: context.curaSurface,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: context.curaLine)),
                clipBehavior: Clip.antiAlias,
                child: CheckboxListTile(
                    key: ValueKey(item.key),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding:
                        const EdgeInsetsDirectional.fromSTEB(4, 10, 16, 10),
                    value: state.preferences.allowed.contains(item.key),
                    onChanged: state.saving
                        ? null
                        : (value) => cubit.toggle(item.key, value == true),
                    title: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: target),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.value.$1,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              Text(item.value.$2,
                                  style: TextStyle(
                                      fontSize: 13, color: context.curaMuted))
                            ])))),
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                  label: t('Continue to modes', 'متابعة إلى الأوضاع'),
                  isLoading: state.saving,
                  onPressed: () async {
                    if (await cubit.finishPrivacy() && context.mounted) {
                      SetupPage.proceed(context, toModes: true);
                    }
                  }))
        ]);
  }
}
