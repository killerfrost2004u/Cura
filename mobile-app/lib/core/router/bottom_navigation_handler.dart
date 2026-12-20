import '../../features/onboarding/domain/entities/app_mode.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';
import 'route_names.dart';

class CuraNavDestination {
  const CuraNavDestination({
    required this.id,
    required this.label,
    required this.icon,
    this.routePath,
  });

  final String id;
  final String label;
  final IconData icon;
  final String? routePath;
}

class BottomNavigationHandler {
  const BottomNavigationHandler._();

  /// Returns at most 4 items following Figma `CuraApp.tsx` adaptive rules:
  /// - Alzheimer's mode: fixed 4 items (Home, Family, Help/SOS, More)
  /// - Other modes: first 2 (simpleNav) or 3 items + More
  static List<CuraNavDestination> primaryDestinations({
    required AppMode mode,
    required bool simpleNav,
    required AppLocalizations l10n,
  }) {
    final List<CuraNavDestination> modeItems;
    switch (mode) {
      case AppMode.alz:
        modeItems = [
          CuraNavDestination(
            id: 'alz-home',
            label: l10n.navHome,
            icon: Icons.home_outlined,
            routePath: RouteNames.home,
          ),
          CuraNavDestination(
            id: 'family',
            label: l10n.navFamily,
            icon: Icons.people_outline,
          ),
          CuraNavDestination(
            id: 'sos',
            label: l10n.navHelp,
            icon: Icons.help_outline,
          ),
        ];
      case AppMode.adhd:
        modeItems = [
          CuraNavDestination(
            id: 'current',
            label: l10n.currentTask,
            icon: Icons.track_changes,
            routePath: RouteNames.home,
          ),
          CuraNavDestination(
            id: 'planner',
            label: l10n.navPlan,
            icon: Icons.checklist,
            routePath: RouteNames.planner,
          ),
          CuraNavDestination(
            id: 'timer',
            label: l10n.navTimer,
            icon: Icons.timer_outlined,
            routePath: RouteNames.timer,
          ),
        ];
      case AppMode.care:
        modeItems = [
          CuraNavDestination(
            id: 'care-home',
            label: l10n.navHome,
            icon: Icons.handshake_outlined,
            routePath: RouteNames.home,
          ),
          CuraNavDestination(
            id: 'tracking',
            label: l10n.navTracking,
            icon: Icons.location_on_outlined,
          ),
          CuraNavDestination(
            id: 'med-manage',
            label: l10n.navMeds,
            icon: Icons.medication_outlined,
          ),
        ];
      case AppMode.normal:
        modeItems = [
          CuraNavDestination(
            id: 'home',
            label: l10n.navHome,
            icon: Icons.home_outlined,
            routePath: RouteNames.home,
          ),
          CuraNavDestination(
            id: 'voice',
            routePath: RouteNames.voice,
            label: l10n.navVoice,
            icon: Icons.mic_none,
          ),
          CuraNavDestination(
            id: 'chat',
            routePath: RouteNames.chat,
            label: l10n.navChat,
            icon: Icons.chat_bubble_outline,
          ),
        ];
    }

    final limit = mode == AppMode.alz ? 3 : (simpleNav ? 2 : 3);
    return [
      ...modeItems.take(limit),
      CuraNavDestination(
        id: 'more',
        label: l10n.more,
        icon: Icons.menu,
      ),
    ];
  }

  static List<CuraNavDestination> moreDestinations(AppLocalizations l10n,
      {bool normal = false, bool simpleNav = false, bool adhd = false}) {
    return [
      if (adhd) ...[
        CuraNavDestination(
            id: 'current',
            label: l10n.currentTask,
            icon: Icons.track_changes,
            routePath: RouteNames.home),
        CuraNavDestination(
            id: 'planner',
            label: l10n.taskPlanner,
            icon: Icons.checklist,
            routePath: RouteNames.planner),
        CuraNavDestination(
            id: 'timer',
            label: l10n.navTimer,
            icon: Icons.timer_outlined,
            routePath: RouteNames.timer),
        CuraNavDestination(
            id: 'progress',
            label: l10n.progressTitle,
            icon: Icons.show_chart,
            routePath: RouteNames.progress),
        CuraNavDestination(
            id: 'focus',
            label: l10n.focusTitle,
            icon: Icons.monitor_heart_outlined,
            routePath: RouteNames.focus),
        CuraNavDestination(
            id: 'mood',
            label: l10n.moodTitle,
            icon: Icons.sentiment_satisfied_alt,
            routePath: RouteNames.mood),
        CuraNavDestination(
            id: 'brain',
            label: l10n.brainDump,
            icon: Icons.psychology_outlined,
            routePath: RouteNames.brain),
      ] else
        CuraNavDestination(
          id: 'home',
          label: l10n.navHome,
          icon: Icons.home_outlined,
          routePath: RouteNames.home,
        ),
      CuraNavDestination(
        id: 'modes',
        routePath: RouteNames.modes,
        label: l10n.navModes,
        icon: Icons.layers_outlined,
      ),
      CuraNavDestination(
        id: 'notifications',
        routePath: normal ? RouteNames.notifications : null,
        label: l10n.navNotifications,
        icon: Icons.notifications_none,
      ),
      CuraNavDestination(
        id: 'devices',
        label: l10n.navDevices,
        icon: Icons.smartphone_outlined,
      ),
      CuraNavDestination(
        id: 'access',
        routePath: RouteNames.access,
        label: l10n.navAccessibility,
        icon: Icons.accessibility_new,
      ),
      CuraNavDestination(
        id: 'privacy',
        routePath: RouteNames.privacy,
        label: l10n.navPrivacy,
        icon: Icons.shield_outlined,
      ),
      CuraNavDestination(
        id: 'settings',
        routePath: RouteNames.settings,
        label: l10n.navProfileSettings,
        icon: Icons.settings_outlined,
      ),
      if (normal) ...[
        if (simpleNav)
          CuraNavDestination(
              id: 'chat',
              routePath: RouteNames.chat,
              label: l10n.navChat,
              icon: Icons.chat_bubble_outline),
        CuraNavDestination(
            id: 'apps',
            routePath: RouteNames.apps,
            label: l10n.appControl,
            icon: Icons.apps),
        CuraNavDestination(
            id: 'reminders',
            label: l10n.localeName.startsWith('ar') ? 'التذكيرات' : 'Reminders',
            icon: Icons.alarm,
            routePath: RouteNames.reminders),
        CuraNavDestination(
            id: 'schedule',
            label: l10n.localeName.startsWith('ar')
                ? 'الجدول اليومي'
                : 'Daily schedule',
            icon: Icons.calendar_today,
            routePath: RouteNames.schedule),
        CuraNavDestination(
            id: 'actions',
            label:
                l10n.localeName.startsWith('ar') ? 'اختصارات' : 'Quick actions',
            icon: Icons.bolt,
            routePath: RouteNames.actions),
      ]
    ];
  }

  static void handleSelect(
    BuildContext context,
    CuraNavDestination destination, {
    required VoidCallback onOpenMore,
  }) {
    if (destination.id == 'more') {
      onOpenMore();
      return;
    }
    if (destination.routePath != null) {
      if (destination.routePath == RouteNames.home) {
        context.go(RouteNames.home);
      } else {
        context.push(destination.routePath!);
      }
      return;
    }
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.plannedFeatureNotice(destination.label))),
    );
  }
}
