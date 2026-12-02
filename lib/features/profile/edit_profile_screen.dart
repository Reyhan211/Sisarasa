import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import 'profile_state.dart';
import 'profile_widgets.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    _name = TextEditingController(text: p.name);
    _email = TextEditingController(text: p.email);
    _phone = TextEditingController(text: p.phone);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    ref.read(profileProvider.notifier).save(UserProfile(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
        ));
    context.pop();
    showSnack(context, 'Profile updated');
  }

  Widget _field(String label, TextEditingController c,
      {TextInputType? type,
      String? Function(String?)? validator,
      IconData? icon,
      String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextFormField(
          controller: c,
          keyboardType: type,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null ? null : Icon(icon),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = ref.watch(profileProvider).initial;
    return SubPage(
      title: 'Edit profile',
      bottom: ElevatedButton(onPressed: _save, child: const Text('Save changes')),
      children: [
        const SizedBox(height: 8),
        Center(
          child: Stack(children: [
            Container(
              width: 92,
              height: 92,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF10B981), AppColors.primary],
                ),
              ),
              child: Text(initial,
                  style: const TextStyle(
                      fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: () => showSnack(context, 'Photo upload is coming soon'),
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.camera_alt_outlined,
                      size: 18, color: AppColors.primary),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 28),
        Form(
          key: _form,
          child: Column(children: [
            _field('Full name', _name,
                icon: Icons.person_outline,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null),
            _field('Email', _email,
                icon: Icons.mail_outline,
                type: TextInputType.emailAddress,
                validator: (v) {
                  final s = v?.trim() ?? '';
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)
                      ? null
                      : 'Enter a valid email';
                }),
            _field('Phone number', _phone,
                icon: Icons.phone_outlined,
                type: TextInputType.phone,
                hint: '08xx xxxx xxxx',
                validator: (v) {
                  final s = v?.trim() ?? '';
                  if (s.isEmpty) return null;
                  return RegExp(r'^[0-9+\s-]{8,16}$').hasMatch(s)
                      ? null
                      : 'Enter a valid phone number';
                }),
          ]),
        ),
      ],
    );
  }
}
