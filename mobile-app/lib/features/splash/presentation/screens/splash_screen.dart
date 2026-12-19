import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../../core/widgets/cura_orb.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.preview = false});
  final bool preview;
  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) => CuraPanel(centered: true, children: [
            const CuraBrand(),
            const CuraOrb(260),
            TourCopy(
                context.t('Adaptive AI Healthcare Assistant',
                    'مساعد رعاية صحية ذكي وتكيّفي'),
                context.t('A little more support for everyday life.',
                    'دعم إضافي لحياتك اليومية.')),
            if (preview)
              AppButton(
                  label: context.t('Back to settings', 'العودة إلى الإعدادات'),
                  onPressed: () => Navigator.pop(context))
            else if (state.status == AuthStatus.loading ||
                state.status == AuthStatus.initial)
              const CircularProgressIndicator()
            else ...[
              if (state.status == AuthStatus.failure)
                Text(context.t(
                    'Could not restore your session. Please sign in.',
                    'تعذّر استعادة الجلسة. يُرجى تسجيل الدخول.')),
              AppButton(
                  label: context.t('Get started', 'ابدأ'),
                  icon: Icons.arrow_forward,
                  onPressed: () => context.push(RouteNames.onboarding)),
              AppButton(
                  label: context.t('Sign in demo', 'تجربة تسجيل الدخول'),
                  kind: ButtonKind.secondary,
                  onPressed: () => context.push(RouteNames.login))
            ]
          ]));
}
