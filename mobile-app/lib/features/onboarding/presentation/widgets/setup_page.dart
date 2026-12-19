import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/mode_cubit.dart';

class SetupPage extends StatelessWidget {
  const SetupPage(
      {super.key,
      required this.title,
      required this.children,
      this.preview = false});
  final String title;
  final List<Widget> children;
  final bool preview;
  static void proceed(BuildContext context, {bool toModes = false}) {
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    final safe = RouteNames.isSafeInternalRedirect(from);
    if (toModes) {
      context.go(Uri(
              path: RouteNames.modes,
              queryParameters: safe ? {'from': from} : null)
          .toString());
    } else {
      context.go(safe ? from! : RouteNames.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ModeCubit>().state;
    final back = context.canPop();

    return Scaffold(
        body: SafeArea(
            child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 592),
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 12,
                            children: [
                              Row(children: [
                                if (back)
                                  BackButton(onPressed: () => context.pop())
                                else if (!preview && state.selected != null)
                                  BackButton(
                                      onPressed: () =>
                                          context.go(RouteNames.home)),
                                Expanded(
                                    child: Semantics(
                                        header: true,
                                        child: Text(title,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall))),
                                if (!preview && !back && state.selected == null)
                                  IconButton(
                                      tooltip:
                                          context.t('Sign out', 'تسجيل الخروج'),
                                      onPressed: state.saving
                                          ? null
                                          : () => context
                                              .read<AuthCubit>()
                                              .logout(),
                                      icon: const Icon(Icons.logout))
                              ]),
                              if (state.saving)
                                LinearProgressIndicator(
                                    semanticsLabel:
                                        context.t('Saving', 'جارٍ الحفظ')),
                              if (state.failed)
                                Semantics(
                                    liveRegion: true,
                                    child: Text(
                                        context.t(
                                            'Could not save. Please try again.',
                                            'تعذر الحفظ. حاول مرة أخرى.'),
                                        style: TextStyle(
                                            color: context.curaDanger))),
                              ...children
                            ]))))));
  }
}
