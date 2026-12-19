import '../../../../core/widgets/cura_link_row.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../../domain/entities/app_mode.dart';

extension ModeStyle on AppMode {
  Color color(BuildContext context) => switch (this) {
        AppMode.normal => context.curaMint,
        AppMode.alz => context.curaCyan,
        AppMode.adhd => context.curaViolet,
        AppMode.care => context.curaBlue
      };
  IconData get icon => switch (this) {
        AppMode.normal => Icons.auto_awesome_outlined,
        AppMode.alz => Icons.monitor_heart_outlined,
        AppMode.adhd => Icons.track_changes,
        AppMode.care => Icons.volunteer_activism_outlined
      };
  String title(BuildContext context) => switch (this) {
        AppMode.normal => context.t('Normal', 'عادي'),
        AppMode.alz => context.t('Alzheimer’s', 'ألزهايمر'),
        AppMode.adhd => context.t('ADHD', 'تشتت الانتباه'),
        AppMode.care => context.t('Caregiver', 'مقدّم الرعاية')
      };
  String description(BuildContext context) => switch (this) {
        AppMode.normal => context.t('Everyday assistance', 'مساعدة يومية'),
        AppMode.alz =>
          context.t('Simple, reassuring guidance', 'إرشادات بسيطة ومطمئنة'),
        AppMode.adhd => context.t('One step at a time', 'خطوة واحدة في كل مرة'),
        AppMode.care =>
          context.t('Connected care overview', 'نظرة عامة على الرعاية')
      };
}

class ModeTile extends StatelessWidget {
  const ModeTile(this.mode,
      {super.key, required this.onTap, this.selected = false});
  final AppMode mode;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return CuraLinkRow(
        icon: mode.icon,
        title: mode.title(context),
        description: mode.description(context),
        color: mode.color(context),
        selected: selected,
        onTap: onTap);
  }
}
