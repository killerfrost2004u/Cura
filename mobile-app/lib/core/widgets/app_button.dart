import '../../features/onboarding/domain/entities/app_mode.dart';
import '../../features/onboarding/presentation/cubit/mode_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../accessibility/accessibility_cubit.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum ButtonKind { primary, secondary, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton(
      {this.largeTargets,
      required this.label,
      required this.onPressed,
      this.kind = ButtonKind.primary,
      this.isLoading = false,
      this.icon,
      super.key});
  final bool? largeTargets;
  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final bool isLoading;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final large = largeTargets ??
        context.watch<AccessibilityCubit?>()?.state.largeTargets ??
        false;
    final simplified =
        context.watch<ModeCubit?>()?.state.selected == AppMode.alz;
    final primary = kind == ButtonKind.primary;
    final danger = kind == ButtonKind.danger;
    final ghost = kind == ButtonKind.ghost;
    final radius = BorderRadius.circular(AppColors.radiusButton);
    return Ink(
        decoration: BoxDecoration(
            borderRadius: radius,
            gradient: primary ? AppColors.primaryGradient : null,
            color: danger
                ? Color.lerp(c.surface, c.error, .07)
                : !primary && !ghost
                    ? c.surfaceContainer
                    : null),
        child: TextButton(
            onPressed: isLoading ? null : onPressed,
            style: TextButton.styleFrom(
                minimumSize: Size.square(large
                    ? 56
                    : simplified
                        ? 54
                        : 48),
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 13),
                foregroundColor: danger
                    ? c.error
                    : primary
                        ? AppColors.ink
                        : ghost
                            ? c.onSurfaceVariant
                            : c.onSurface,
                disabledForegroundColor:
                    primary ? AppColors.ink : c.onSurfaceVariant,
                shape: RoundedRectangleBorder(
                    borderRadius: radius,
                    side: primary || ghost
                        ? BorderSide.none
                        : BorderSide(color: danger ? c.error : c.outline)),
                textStyle: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(fontWeight: FontWeight.w600)),
            child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  if (isLoading)
                    const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.ink)),
                  Text(label, textAlign: TextAlign.center),
                  if (icon != null) Icon(icon, size: 17)
                ])));
  }
}
