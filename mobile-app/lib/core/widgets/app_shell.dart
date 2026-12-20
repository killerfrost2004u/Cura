import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../l10n/app_localizations.dart';
import '../accessibility/accessibility_cubit.dart';
import '../accessibility/accessibility_state.dart';
import '../router/bottom_navigation_handler.dart';

import '../../features/onboarding/domain/entities/app_mode.dart';
import '../../features/onboarding/presentation/cubit/mode_cubit.dart';
import '../../features/onboarding/presentation/widgets/mode_style.dart';
import '../theme/app_theme_colors.dart';
import 'cura_bottom_nav_bar.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    required this.child,
    required this.currentLocation,
    super.key,
  });

  final Widget child;
  final String currentLocation;

  void _openMoreSheet(BuildContext context, AppLocalizations l10n) {
    final items = BottomNavigationHandler.moreDestinations(l10n,
        simpleNav: context.read<AccessibilityCubit>().state.simpleNav,
        adhd: context.read<ModeCubit>().state.selected == AppMode.adhd,
        normal: context.read<ModeCubit>().state.selected == AppMode.normal);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled:
          context.read<ModeCubit>().state.selected == AppMode.adhd,
      useSafeArea: true,
      backgroundColor: context.curaSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      child: Text(
                    l10n.exploreCura,
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  )),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final item = items[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: sheetContext.curaLine),
                      ),
                      leading: Icon(item.icon, color: sheetContext.curaMint),
                      title: Text(item.label),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        BottomNavigationHandler.handleSelect(
                          context,
                          item,
                          onOpenMore: () {},
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mode = context.watch<ModeCubit>().state.selected ?? AppMode.normal;

    return BlocBuilder<AccessibilityCubit, AccessibilityState>(
      builder: (context, access) {
        final destinations = BottomNavigationHandler.primaryDestinations(
          mode: mode,
          simpleNav: access.simpleNav,
          l10n: l10n,
        );
        final minTarget = access.largeTargets
            ? 56.0
            : mode == AppMode.alz
                ? 54.0
                : 48.0;

        return Scaffold(
          body: child,
          bottomNavigationBar: CuraBottomNavBar(
            destinations: destinations,
            currentLocation: currentLocation,
            minTargetHeight: minTarget,
            accent: mode.color(context),
            onSelect: (item) {
              if (item.routePath == currentLocation) return;
              BottomNavigationHandler.handleSelect(
                context,
                item,
                onOpenMore: () => _openMoreSheet(context, l10n),
              );
            },
          ),
        );
      },
    );
  }
}
