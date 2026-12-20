import 'package:flutter/material.dart';
import '../theme/app_theme_colors.dart';
import '../router/bottom_navigation_handler.dart';

class CuraBottomNavBar extends StatelessWidget {
  const CuraBottomNavBar({
    required this.destinations,
    required this.accent,
    required this.currentLocation,
    required this.minTargetHeight,
    required this.onSelect,
    super.key,
  });

  final List<CuraNavDestination> destinations;
  final String currentLocation;
  final Color accent;
  final double minTargetHeight;
  final ValueChanged<CuraNavDestination> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.curaSurface,
        border: Border(top: BorderSide(color: context.curaLine)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: destinations.map((item) {
              final selected =
                  item.routePath != null && currentLocation == item.routePath;
              final color = selected ? accent : context.curaMuted;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: item.label,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelect(item),
                    child: Container(
                      constraints: BoxConstraints(minHeight: minTargetHeight),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 6,
                      ),
                      decoration: selected
                          ? BoxDecoration(
                              color: accent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            )
                          : null,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.icon, size: 20, color: color),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines:
                                destinations.first.id == 'current' ? null : 1,
                            textAlign: TextAlign.center,
                            overflow: destinations.first.id == 'current'
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
