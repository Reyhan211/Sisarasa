import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api.dart';
import '../../core/theme.dart';
import 'profile_widgets.dart';

/// Ganti password saat sudah login (PUT /profile/password).
/// Perangkat lain otomatis keluar; perangkat ini tetap masuk.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  bool _showCurrent = false;
  bool _showNew = false;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(apiProvider).put('/profile/password', body: {
        'current_password': _current.text,
        'password': _password.text,
        'password_confirmation': _confirm.text,
      });
      if (!mounted) return;
      context.pop();
      showSnack(context, 'Password changed');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, e.message);
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      );

  Widget _passwordField({
    required String label,
    required TextEditingController controller,
    required bool visible,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(label),
        TextFormField(
          controller: controller,
          obscureText: !visible,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textSecondary),
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(visible ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              onPressed: onToggle,
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'Change password',
      bottom: ElevatedButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? 'Saving...' : 'Change password'),
      ),
      children: [
        const SizedBox(height: 8),
        Form(
          key: _form,
          child: Column(children: [
            _passwordField(
              label: 'Current password',
              controller: _current,
              visible: _showCurrent,
              onToggle: () => setState(() => _showCurrent = !_showCurrent),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Enter your current password' : null,
            ),
            _passwordField(
              label: 'New password',
              hint: 'At least 8 characters',
              controller: _password,
              visible: _showNew,
              onToggle: () => setState(() => _showNew = !_showNew),
              validator: (v) =>
                  (v == null || v.length < 8) ? 'Use at least 8 characters' : null,
            ),
            _passwordField(
              label: 'Confirm new password',
              controller: _confirm,
              visible: _showNew,
              onToggle: () => setState(() => _showNew = !_showNew),
              validator: (v) => v == _password.text ? null : 'Passwords do not match',
            ),
          ]),
        ),
        const Text(
          'You will stay signed in on this device. Other devices will be signed out.',
          style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
