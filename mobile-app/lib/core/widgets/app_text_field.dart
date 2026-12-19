import 'package:flutter/material.dart';
import 'cura_panel.dart';

class AppTextField extends StatefulWidget {
  const AppTextField(
      {required this.controller,
      required this.label,
      required this.validator,
      this.obscureText = false,
      this.keyboardType,
      this.enabled = true,
      this.submit,
      super.key});
  final TextEditingController controller;
  final String label;
  final bool obscureText, enabled;
  final TextInputType? keyboardType;
  final FormFieldValidator<String> validator;
  final VoidCallback? submit;
  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool visible = false;
  @override
  Widget build(BuildContext context) {
    final email = widget.keyboardType == TextInputType.emailAddress;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          ExcludeSemantics(
              child: Text(widget.label,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Semantics(
              label: widget.label,
              child: TextFormField(
                  controller: widget.controller,
                  validator: widget.validator,
                  enabled: widget.enabled,
                  obscureText: widget.obscureText && !visible,
                  autocorrect: false,
                  enableSuggestions: !widget.obscureText,
                  keyboardType: widget.keyboardType,
                  textDirection:
                      email || widget.obscureText ? TextDirection.ltr : null,
                  textInputAction: widget.submit == null
                      ? TextInputAction.next
                      : TextInputAction.done,
                  onFieldSubmitted:
                      widget.submit == null ? null : (_) => widget.submit!(),
                  decoration: InputDecoration(
                      hintText: email ? 'alex@example.com' : null,
                      suffixIcon: widget.obscureText
                          ? IconButton(
                              tooltip: visible
                                  ? context.t(
                                      'Hide password', 'إخفاء كلمة المرور')
                                  : context.t(
                                      'Show password', 'إظهار كلمة المرور'),
                              onPressed: widget.enabled
                                  ? () => setState(() => visible = !visible)
                                  : null,
                              icon: Icon(
                                  visible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 18))
                          : null)))
        ]);
  }
}
