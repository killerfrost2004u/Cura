import 'package:flutter/material.dart';
import 'app_button.dart';

class ChoiceButtons extends StatelessWidget {
  const ChoiceButtons(this.labels, this.selected, this.onPick, {super.key});
  final List<String> labels;
  final int? selected;
  final ValueChanged<int>? onPick;
  @override
  Widget build(BuildContext context) => Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final (index, label) in labels.indexed)
              Semantics(
                  selected: index == selected,
                  inMutuallyExclusiveGroup: true,
                  child: AppButton(
                      label: label,
                      kind: index == selected
                          ? ButtonKind.primary
                          : ButtonKind.secondary,
                      icon: index == selected ? Icons.check : null,
                      onPressed: onPick == null ? null : () => onPick!(index)))
          ]);
}
