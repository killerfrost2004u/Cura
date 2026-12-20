import 'normal_dashboard.dart';
import '../../../adhd/presentation/screens/current_task_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../onboarding/domain/entities/app_mode.dart';
import '../../../onboarding/presentation/cubit/mode_cubit.dart';
import '../../../onboarding/presentation/widgets/mode_style.dart';

/// Shared placeholder until each dashboard is implemented.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ModeCubit>().state.selected ?? AppMode.normal;
    if (mode == AppMode.normal) return const NormalDashboard();
    if (mode == AppMode.adhd) return const CurrentTaskScreen();
    final t = context.t;
    return Scaffold(
        appBar: AppBar(title: const Text('CURA'), actions: [
          IconButton(
              tooltip: t('Sign out', 'تسجيل الخروج'),
              onPressed: () => context.read<AuthCubit>().logout(),
              icon: const Icon(Icons.logout))
        ]),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Text(t('Your day, made easier', 'يومك أسهل'),
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          ModeTile(mode,
              selected: true, onTap: () => context.push(RouteNames.modes)),
          if (mode == AppMode.care)
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(t(
                    'This interface does not grant access to patient data.',
                    'لا تتيح هذه الواجهة الوصول إلى بيانات المرضى.'))),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            AppButton(
                label: t('Choose a mode', 'اختيار الوضع'),
                onPressed: () => context.push(RouteNames.modes)),
            AppButton(
                label: t('Permissions & privacy', 'الأذونات والخصوصية'),
                kind: ButtonKind.secondary,
                onPressed: () => context.push(RouteNames.privacy))
          ])
        ]));
  }
}
