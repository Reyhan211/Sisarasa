import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../profile/profile_widgets.dart';
import 'auth_widgets.dart';
import 'otp_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agree = false;
  bool _showAgreeError = false;
  bool _loading = false;
  late final TapGestureRecognizer _termsTap =
      TapGestureRecognizer()..onTap = () => context.push('/legal/terms');
  late final TapGestureRecognizer _privacyTap =
      TapGestureRecognizer()..onTap = () => context.push('/legal/privacy');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  /// 0..4: panjang >= 8, huruf besar & kecil, angka, simbol.
  int get _strength {
    final p = _password.text;
    var score = 0;
    if (p.length >= 8) score++;
    if (RegExp(r'[a-z]').hasMatch(p) && RegExp(r'[A-Z]').hasMatch(p)) score++;
    if (RegExp(r'[0-9]').hasMatch(p)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) score++;
    return score;
  }

  Future<void> _submit() async {
    final valid = _form.currentState!.validate();
    setState(() => _showAgreeError = !_agree);
    if (!valid || !_agree) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    // TODO: sambungkan ke API register (Laravel Sanctum), server mengirim kode ke email.
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    setState(() => _loading = false);
    context.go(
      '/verify',
      extra: VerifyArgs.email(name: _name.text.trim(), email: _email.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Join the food rescue',
      subtitle: 'Create an account to start saving good food and money.',
      child: Form(
        key: _form,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AuthField(
            label: 'Full name',
            hint: 'Your name',
            icon: Icons.person_outline,
            controller: _name,
            textInputAction: TextInputAction.next,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
          ),
          const SizedBox(height: 14),
          AuthField(
            label: 'Email',
            hint: 'you@email.com',
            icon: Icons.mail_outline,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) =>
                emailRegex.hasMatch(v?.trim() ?? '') ? null : 'Enter a valid email',
          ),
          const SizedBox(height: 14),
          AuthField(
            label: 'Password',
            hint: 'At least 8 characters',
            icon: Icons.lock_outline,
            isPassword: true,
            controller: _password,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            validator: (v) =>
                (v == null || v.length < 8) ? 'Use at least 8 characters' : null,
          ),
          if (_password.text.isNotEmpty) ...[
            const SizedBox(height: 10),
            _StrengthMeter(score: _strength),
          ],
          const SizedBox(height: 14),
          AuthField(
            label: 'Confirm password',
            hint: 'Repeat your password',
            icon: Icons.lock_outline,
            isPassword: true,
            controller: _confirm,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            validator: (v) => v == _password.text ? null : 'Passwords do not match',
          ),
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() {
              _agree = !_agree;
              if (_agree) _showAgreeError = false;
            }),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Checkbox(
                value: _agree,
                visualDensity: VisualDensity.compact,
                onChanged: (v) => setState(() {
                  _agree = v ?? false;
                  if (_agree) _showAgreeError = false;
                }),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Text.rich(TextSpan(
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    children: [
                      const TextSpan(text: 'I agree to the '),
                      TextSpan(
                          text: 'Terms of Service',
                          recognizer: _termsTap,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline)),
                      const TextSpan(text: ' and '),
                      TextSpan(
                          text: 'Privacy Policy',
                          recognizer: _privacyTap,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline)),
                    ],
                  )),
                ),
              ),
            ]),
          ),
          if (_showAgreeError)
            const Padding(
              padding: EdgeInsets.only(left: 12, top: 2),
              child: Text('Please accept the terms to continue',
                  style: TextStyle(fontSize: 12.5, color: AppColors.error)),
            ),
          const SizedBox(height: 18),
          AuthButton(label: 'Create account', loading: _loading, onPressed: _submit),
          const SizedBox(height: 28),
          const OrDivider('or sign up with'),
          const SizedBox(height: 20),
          SocialButtons(
              onTap: (p) => showSnack(context, '$p sign-up is coming soon')),
          const SizedBox(height: 28),
          AuthFooterLink(
            prefix: 'Already have an account?',
            action: 'Sign in',
            onTap: () => context.go('/login'),
          ),
        ]),
      ),
    );
  }
}

class _StrengthMeter extends StatelessWidget {
  final int score;
  const _StrengthMeter({required this.score});

  @override
  Widget build(BuildContext context) {
    const labels = ['Too weak', 'Weak', 'Fair', 'Good', 'Strong'];
    const colors = [
      AppColors.error,
      AppColors.error,
      AppColors.accent,
      Color(0xFF65A30D),
      AppColors.success,
    ];
    final color = colors[score];
    return Row(children: [
      for (var i = 0; i < 4; i++)
        Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
            decoration: BoxDecoration(
              color: i < score ? color : AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      const SizedBox(width: 12),
      Text(labels[score],
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    ]);
  }
}
