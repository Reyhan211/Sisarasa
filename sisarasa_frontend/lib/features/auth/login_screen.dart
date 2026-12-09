import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api.dart';
import '../../core/theme.dart';
import '../profile/profile_widgets.dart';
import 'auth_state.dart';
import 'auth_widgets.dart';
import 'otp_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    final email = _email.text.trim();
    try {
      await loginAccount(ref,
          email: email, password: _password.text, remember: _remember);
      if (!mounted) return;
      setState(() => _loading = false);
      context.go('/home');
    } on EmailUnverifiedException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, 'Please verify your email first.');
      context.go('/verify',
          extra: VerifyArgs.email(name: '', email: e.email, demoCode: e.demoCode));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Welcome back',
      subtitle: 'Sign in to keep rescuing good food.',
      child: Form(
        key: _form,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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
            hint: 'Your password',
            icon: Icons.lock_outline,
            isPassword: true,
            controller: _password,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
          ),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _remember = !_remember),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Checkbox(
                    value: _remember,
                    visualDensity: VisualDensity.compact,
                    onChanged: (v) => setState(() => _remember = v ?? false),
                  ),
                  const Flexible(
                    child: Text('Remember me',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  ),
                ]),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/forgot-password', extra: _email.text.trim()),
              child: const Text('Forgot password?',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 12),
          AuthButton(label: 'Sign in', loading: _loading, onPressed: _submit),
          const SizedBox(height: 28),
          const OrDivider('or continue with'),
          const SizedBox(height: 20),
          SocialButtons(
              onTap: (p) => showSnack(context, '$p sign-in is coming soon')),
          const SizedBox(height: 28),
          AuthFooterLink(
            prefix: 'New to SisaRasa?',
            action: 'Sign up',
            onTap: () => context.go('/register'),
          ),
        ]),
      ),
    );
  }
}
