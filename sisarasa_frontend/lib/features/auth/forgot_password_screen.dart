import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api.dart';
import '../../core/theme.dart';
import '../profile/profile_widgets.dart';
import 'auth_widgets.dart';

/// Lupa password dalam dua langkah di satu layar:
/// 1) masukkan email -> server mengirim kode 6 digit,
/// 2) masukkan kode + password baru -> password diganti, lalu kembali ke login.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  final String initialEmail;
  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  static const _cooldownSeconds = 30;

  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  late final TextEditingController _email;
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _codeSent = false;
  bool _loading = false;
  String? _demoCode; // hanya terisi saat server dalam mode demo (OTP_SHOW_DEMO_CODE)
  int _seconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _seconds = _cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _seconds--);
      if (_seconds <= 0) t.cancel();
    });
  }

  Future<void> _sendCode({bool resend = false}) async {
    if (_loading) return;
    if (!resend && !_emailForm.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await ref
          .read(apiProvider)
          .post('/auth/password/forgot', body: {'email': _email.text.trim()});
      if (!mounted) return;
      setState(() {
        _loading = false;
        _codeSent = true;
        _demoCode = (res['demo_code'] as String?) ?? _demoCode;
      });
      _startCooldown();
      if (resend) showSnack(context, 'If the account exists, a new code was sent');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, e.message);
    }
  }

  Future<void> _reset() async {
    if (_loading || !_resetForm.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(apiProvider).post('/auth/password/reset', body: {
        'email': _email.text.trim(),
        'code': _code.text.trim(),
        'password': _password.text,
        'password_confirmation': _confirm.text,
      });
      if (!mounted) return;
      showSnack(context, 'Password updated. Sign in with your new password.');
      context.go('/login');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, e.message);
    }
  }

  Widget _emailStep() {
    return Form(
      key: _emailForm,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AuthField(
          label: 'Email',
          hint: 'you@email.com',
          icon: Icons.mail_outline,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _sendCode(),
          validator: (v) =>
              emailRegex.hasMatch(v?.trim() ?? '') ? null : 'Enter a valid email',
        ),
        const SizedBox(height: 20),
        AuthButton(label: 'Send code', loading: _loading, onPressed: () => _sendCode()),
        const SizedBox(height: 24),
        AuthFooterLink(
          prefix: 'Remembered it?',
          action: 'Sign in',
          onTap: () => context.go('/login'),
        ),
      ]),
    );
  }

  Widget _resetStep() {
    return Form(
      key: _resetForm,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AuthField(
          label: 'Code',
          hint: '6-digit code',
          icon: Icons.pin_outlined,
          controller: _code,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          validator: (v) =>
              RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '') ? null : 'Enter the 6-digit code',
        ),
        if (_demoCode != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text.rich(TextSpan(
              style: const TextStyle(fontSize: 12.5, color: AppColors.text),
              children: [
                const TextSpan(
                    text:
                        'Demo mode: your code is shown here because email delivery is not set up. Your code is '),
                TextSpan(
                    text: _demoCode,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ],
            )),
          ),
        ],
        const SizedBox(height: 14),
        AuthField(
          label: 'New password',
          hint: 'At least 8 characters',
          icon: Icons.lock_outline,
          isPassword: true,
          controller: _password,
          textInputAction: TextInputAction.next,
          validator: (v) =>
              (v == null || v.length < 8) ? 'Use at least 8 characters' : null,
        ),
        const SizedBox(height: 14),
        AuthField(
          label: 'Confirm new password',
          hint: 'Repeat your new password',
          icon: Icons.lock_outline,
          isPassword: true,
          controller: _confirm,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _reset(),
          validator: (v) => v == _password.text ? null : 'Passwords do not match',
        ),
        const SizedBox(height: 20),
        AuthButton(label: 'Reset password', loading: _loading, onPressed: _reset),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextButton(
            onPressed:
                (_seconds > 0 || _loading) ? null : () => _sendCode(resend: true),
            child: Text(_seconds > 0 ? 'Resend code in ${_seconds}s' : 'Resend code'),
          ),
          TextButton(
            onPressed: _loading ? null : () => setState(() => _codeSent = false),
            child: const Text('Change email'),
          ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: _codeSent ? 'Reset password' : 'Forgot password?',
      subtitle: _codeSent
          ? 'Enter the 6-digit code sent to ${_email.text.trim()} and choose a new password.'
          : "Enter your email and we'll send you a 6-digit code.",
      child: _codeSent ? _resetStep() : _emailStep(),
    );
  }
}
