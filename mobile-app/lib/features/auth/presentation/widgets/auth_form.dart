import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/cura_panel.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

enum AuthFormMode { login, register, forgot }

class AuthForm extends StatefulWidget {
  const AuthForm(this.mode, {super.key});
  final AuthFormMode mode;
  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool submitted = false, biometrics = false;
  bool get register => widget.mode == AuthFormMode.register;
  bool get forgot => widget.mode == AuthFormMode.forgot;

  @override
  void dispose() {
    for (final controller in [name, email, password, confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  void submit() {
    final cubit = context.read<AuthCubit>();
    if (cubit.state.status == AuthStatus.loading) return;
    FocusScope.of(context).unfocus();
    setState(() {
      submitted = true;
      biometrics = false;
    });
    if (!form.currentState!.validate()) return;
    final address = email.text.trim();
    switch (widget.mode) {
      case AuthFormMode.login:
        cubit.login(email: address, password: password.text);
      case AuthFormMode.register:
        cubit.register(
            name: name.text.trim(), email: address, password: password.text);
      case AuthFormMode.forgot:
        cubit.recover(address);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = context.t;
    final status = context.select((AuthCubit auth) => auth.state.status);
    final busy = status == AuthStatus.loading;
    final current = ModalRoute.isCurrentOf(context) ?? true;
    final failed = submitted && current && status == AuthStatus.failure;
    final recovered = forgot && submitted && status == AuthStatus.recovered;
    return PopScope(
        canPop: !busy,
        child: Form(
            key: form,
            autovalidateMode: submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: CuraPanel(children: [
              const CuraBrand(),
              Container(
                  margin: const EdgeInsets.only(top: 9),
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  decoration: BoxDecoration(
                      color: c.surfaceContainer,
                      borderRadius: BorderRadius.circular(10),
                      border: BorderDirectional(
                          start: BorderSide(color: c.secondary, width: 3))),
                  child: Text(t(
                      'Form preview only. Use sample details; no account or recovery email is created.',
                      'معاينة للنموذج فقط. استخدم بيانات تجريبية؛ لن يُنشأ حساب أو يُرسل بريد استعادة.'))),
              if (register)
                AppTextField(
                    controller: name,
                    label: t('Full name', 'الاسم الكامل'),
                    enabled: !busy,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? t('Enter your name.', 'أدخل اسمك.')
                        : null),
              AppTextField(
                  controller: email,
                  label: t('Sample email', 'بريد إلكتروني تجريبي'),
                  keyboardType: TextInputType.emailAddress,
                  enabled: !busy,
                  submit: forgot ? submit : null,
                  validator: (v) => RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$')
                          .hasMatch(v?.trim() ?? '')
                      ? null
                      : t('Enter a valid email address.',
                          'أدخل بريدًا إلكترونيًا صحيحًا.')),
              if (!forgot)
                AppTextField(
                    controller: password,
                    label: t('Sample password', 'كلمة مرور تجريبية'),
                    obscureText: true,
                    enabled: !busy,
                    submit: register ? null : submit,
                    validator: (v) =>
                        v == null || v.trim().isEmpty || v.length < 8
                            ? t('Use at least 8 characters.',
                                'استخدم ٨ أحرف على الأقل.')
                            : null),
              if (register) ...[
                AppTextField(
                    controller: confirm,
                    label: t('Confirm password', 'تأكيد كلمة المرور'),
                    obscureText: true,
                    enabled: !busy,
                    submit: submit,
                    validator: (v) => v != password.text || v!.isEmpty
                        ? t('Passwords must match.',
                            'يجب أن تتطابق كلمتا المرور.')
                        : null),
                FormField<bool>(
                    initialValue: false,
                    validator: (v) => v == true
                        ? null
                        : t('Please confirm before continuing.',
                            'يرجى التأكيد للمتابعة.'),
                    builder: (field) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CheckboxListTile(
                                  value: field.value,
                                  onChanged: busy ? null : field.didChange,
                                  contentPadding: EdgeInsets.zero,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  title: Text(
                                      t('I understand this is a local demo.',
                                          'أفهم أن هذه تجربة محلية.'),
                                      style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600))),
                              if (field.hasError)
                                Semantics(
                                    liveRegion: true,
                                    child: Text(field.errorText!,
                                        style: TextStyle(color: c.error)))
                            ]))
              ],
              AppButton(
                  label: forgot
                      ? t('Preview recovery', 'معاينة الاستعادة')
                      : t('Continue with demo', 'متابعة التجربة'),
                  onPressed: submit,
                  isLoading: busy),
              if (failed || recovered || biometrics)
                Semantics(
                    liveRegion: true,
                    child: Text(
                        failed
                            ? t('Something went wrong. Please try again.',
                                'حدث خطأ. حاول مرة أخرى.')
                            : recovered
                                ? t('Recovery preview complete. No email was sent.',
                                    'اكتملت معاينة الاستعادة. لم يُرسل بريد إلكتروني.')
                                : t('Biometrics are unavailable in this demo.',
                                    'المصادقة الحيوية غير متاحة في هذه التجربة.'),
                        style:
                            TextStyle(color: failed ? c.error : c.onSurface))),
              Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Wrap(spacing: 8, runSpacing: 8, children: [
                    if (widget.mode == AuthFormMode.login) ...[
                      AppButton(
                          kind: ButtonKind.secondary,
                          label: t('Forgot password?', 'نسيت كلمة المرور؟'),
                          onPressed: busy
                              ? null
                              : () => context.push(RouteNames.forgot)),
                      AppButton(
                          kind: ButtonKind.secondary,
                          label: t('Create account', 'إنشاء حساب'),
                          onPressed: busy
                              ? null
                              : () {
                                  final from = GoRouterState.of(context)
                                      .uri
                                      .queryParameters['from'];
                                  context.push(Uri(
                                          path: RouteNames.register,
                                          queryParameters:
                                              RouteNames.isSafeInternalRedirect(
                                                      from)
                                                  ? {'from': from}
                                                  : null)
                                      .toString());
                                }),
                      AppButton(
                          kind: ButtonKind.secondary,
                          label: t('Check biometrics', 'تحقّق من البصمة'),
                          icon: Icons.fingerprint,
                          onPressed: busy
                              ? null
                              : () => setState(() {
                                    submitted = false;
                                    biometrics = true;
                                  }))
                    ] else
                      AppButton(
                          kind: ButtonKind.secondary,
                          label:
                              t('Back to sign in', 'العودة إلى تسجيل الدخول'),
                          onPressed: busy
                              ? null
                              : () {
                                  if (context.canPop()) {
                                    context.pop();
                                  } else {
                                    context.go(RouteNames.login);
                                  }
                                })
                  ]))
            ])));
  }
}
