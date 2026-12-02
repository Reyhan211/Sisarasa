import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../auth/auth_widgets.dart';
import '../auth/otp_screen.dart';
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
    _phone.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// Nomor sudah terisi, tapi belum (atau tidak lagi) terverifikasi.
  bool _needsVerification(UserProfile saved) {
    final phone = _phone.text.trim();
    return phone.isNotEmpty && !(phone == saved.phone && saved.phoneVerified);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final saved = ref.read(profileProvider);
    final phone = _phone.text.trim();
    final verified = !_needsVerification(saved) && phone.isNotEmpty;

    ref.read(profileProvider.notifier).save(UserProfile(
          name: _name.text.trim(),
          email: _email.text.trim(),
          phone: phone,
          phoneVerified: verified,
        ));

    if (phone.isNotEmpty && !verified) {
      // Nomor baru/berubah: lanjut ke kode verifikasi SMS.
      context.pushReplacement('/verify-phone',
          extra: VerifyArgs.phone(phone: phone));
      return;
    }
    context.pop();
    showSnack(context, 'Profile updated');
  }

  Widget _label(String text, {Widget? trailing}) => Row(children: [
        Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const Spacer(),
        if (trailing != null) trailing,
      ]);

  Widget _pill(String text, Color color, {IconData? icon}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(text,
              style: TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
        ]),
      );

  Widget _field(String label, TextEditingController c,
      {TextInputType? type, String? Function(String?)? validator, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(label),
        const SizedBox(height: 8),
        TextFormField(
          controller: c,
          keyboardType: type,
          validator: validator,
          decoration: InputDecoration(prefixIcon: icon == null ? null : Icon(icon)),
        ),
      ]),
    );
  }

  Widget _phoneField(UserProfile saved) {
    final text = _phone.text.trim();
    final Widget status;
    if (text.isEmpty) {
      status = _pill('Required to order', AppColors.accent);
    } else if (!_needsVerification(saved)) {
      status = _pill('Verified', AppColors.success, icon: Icons.check_circle);
    } else {
      status = _pill('Not verified', AppColors.accent);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label('Phone number', trailing: status),
        const SizedBox(height: 8),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          validator: (v) {
            final s = v?.trim() ?? '';
            if (s.isEmpty) return null;
            return isValidPhone(s) ? null : 'Enter a valid mobile number (08xx...)';
          },
          decoration: const InputDecoration(
            hintText: '08xx xxxx xxxx',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            prefixIcon: Icon(Icons.phone_outlined),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "We'll send a 6-digit SMS code to verify it. A verified number is required to place orders.",
          style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(profileProvider);
    return SubPage(
      title: 'Edit profile',
      bottom: ElevatedButton(
        onPressed: _save,
        child: Text(_needsVerification(saved) ? 'Save & verify phone' : 'Save changes'),
      ),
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
                color: AppColors.primary,
              ),
              child: Text(saved.initial,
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
                validator: (v) =>
                    emailRegex.hasMatch(v?.trim() ?? '') ? null : 'Enter a valid email'),
            _phoneField(saved),
          ]),
        ),
      ],
    );
  }
}
