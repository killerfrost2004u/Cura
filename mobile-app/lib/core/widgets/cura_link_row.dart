import 'package:flutter/material.dart';
import '../theme/app_theme_colors.dart';

class CuraLinkRow extends StatelessWidget {
  const CuraLinkRow(
      {super.key,
      required this.icon,
      required this.title,
      required this.onTap,
      this.description,
      this.color,
      this.selected = false});
  final IconData icon;
  final String title;
  final String? description;
  final Color? color;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final tone = color ?? context.curaMint;
    return Semantics(
        selected: selected,
        button: true,
        child: Material(
            color: context.curaSurface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: selected ? tone : context.curaLine)),
            child: InkWell(
                onTap: onTap,
                child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Row(spacing: 10, children: [
                      Container(
                          width: 39,
                          height: 39,
                          decoration: BoxDecoration(
                              color: Color.lerp(context.curaSurface, tone, .13),
                              border: Border.all(
                                  color:
                                      Color.lerp(context.curaLine, tone, .23)!),
                              borderRadius: BorderRadius.circular(10)),
                          child: Icon(icon, size: 20, color: tone)),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            if (description != null)
                              Text(description!,
                                  style: TextStyle(
                                      color: context.curaMuted, fontSize: 13))
                          ])),
                      Icon(selected ? Icons.check : Icons.chevron_right,
                          size: 17, color: selected ? tone : context.curaMuted)
                    ])))));
  }
}
