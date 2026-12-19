import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/accessibility/accessibility_cubit.dart';
import '../../../../core/theme/app_theme_colors.dart';

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
      color: context.curaSurface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: context.curaLine)),
      child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: children)));
}

class PreferenceCheck extends StatelessWidget {
  const PreferenceCheck(this.title, this.value, this.onChanged, {super.key});
  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => CheckboxListTile(
      value: value,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      minTileHeight:
          context.watch<AccessibilityCubit>().state.largeTargets ? 56 : 48,
      title: Text(title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      onChanged: onChanged == null ? null : (v) => onChanged!(v == true));
}
