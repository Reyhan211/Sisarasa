import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../profile/profile_state.dart';
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

/// Ubah info toko yang aman setelah disetujui. Nama, kategori, dan alamat dikunci
/// (hasil verifikasi) supaya toko tidak bisa diganti menjadi usaha lain.
class VendorEditScreen extends ConsumerStatefulWidget {
  const VendorEditScreen({super.key});

  @override
  ConsumerState<VendorEditScreen> createState() => _VendorEditScreenState();
}

class _VendorEditScreenState extends ConsumerState<VendorEditScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _phone;
  late final TextEditingController _description;
  late Set<String> _diets;

  @override
  void initState() {
    super.initState();
    final p = ref.read(vendorProvider).profile;
    _phone = TextEditingController(text: p?.phone ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _diets = {...?p?.diets};
  }

  @override
  void dispose() {
    _phone.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    ref.read(vendorProvider.notifier).updateEditable(
          phone: _phone.text.trim(),
          description: _description.text.trim(),
          diets: _diets,
        );
    context.pop();
    showSnack(context, 'Store info updated');
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      );

  Widget _locked(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label(label),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
              const Icon(Icons.lock_outline, size: 18, color: AppColors.textSecondary),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(vendorProvider).profile;
    if (p == null) return const SizedBox.shrink();
    final hasHalalCert = p.verification.halalCert.isNotEmpty;

    return SubPage(
      title: 'Edit store info',
      bottom: ElevatedButton(onPressed: _save, child: const Text('Save changes')),
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _locked('Store name', p.storeName),
            _locked('Category', p.category),
            _locked('Address', p.address),
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.verified_user_outlined, size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'These details were verified. To change them, contact support so we can re-verify your store and keep customers safe.',
                    style: TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF065F46)),
                  ),
                ),
              ]),
            ),
            _label('Store phone number'),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.phone_outlined)),
              validator: (v) =>
                  isValidPhone(v ?? '') ? null : 'Enter a valid mobile number',
            ),
            const SizedBox(height: 18),
            _label('About your store'),
            TextFormField(
              controller: _description,
              maxLines: 3,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  hintText: 'Tell customers what makes your food special'),
            ),
            const SizedBox(height: 10),
            _label('Dietary info'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final d in vendorDietOptions)
                FilterChip(
                  label: Text(d),
                  selected: _diets.contains(d),
                  showCheckmark: false,
                  // Klaim Halal hanya boleh kalau ada nomor sertifikat halal yang terverifikasi.
                  onSelected: (d == 'Halal' && !hasHalalCert)
                      ? null
                      : (_) => setState(() {
                            _diets.contains(d) ? _diets.remove(d) : _diets.add(d);
                          }),
                  backgroundColor: Colors.white,
                  selectedColor: AppColors.primaryTint,
                  side: BorderSide(
                      color: _diets.contains(d) ? AppColors.primary : AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _diets.contains(d) ? AppColors.primary : AppColors.text,
                  ),
                ),
            ]),
            if (!hasHalalCert)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                    'Halal can only be shown with a verified halal certificate.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
              ),
          ]),
        ),
      ],
    );
  }
}
