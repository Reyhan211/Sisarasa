import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../auth/otp_screen.dart';
import '../profile/profile_state.dart';
import '../profile/profile_widgets.dart';
import 'photo_field.dart';
import 'vendor_state.dart';
import 'vendor_validators.dart';

/// Pendaftaran penjual dalam 6 langkah dengan verifikasi identitas & legalitas.
/// Dipakai juga untuk mengirim ulang pendaftaran yang ditolak (data terisi otomatis).
class VendorRegisterScreen extends ConsumerStatefulWidget {
  const VendorRegisterScreen({super.key});

  @override
  ConsumerState<VendorRegisterScreen> createState() => _VendorRegisterScreenState();
}

class _VendorRegisterScreenState extends ConsumerState<VendorRegisterScreen> {
  static const _titles = [
    'Before you start',
    'Store details',
    'Owner identity',
    'Business documents',
    'Payout account',
    'Review & submit',
  ];

  final _storeForm = GlobalKey<FormState>();
  final _ownerForm = GlobalKey<FormState>();
  final _bizForm = GlobalKey<FormState>();
  final _bankForm = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _phone;
  late final TextEditingController _description;
  late final TextEditingController _ownerName;
  late final TextEditingController _nik;
  late final TextEditingController _nib;
  late final TextEditingController _npwp;
  late final TextEditingController _permit;
  late final TextEditingController _halal;
  late final TextEditingController _account;
  late final TextEditingController _holder;

  String? _category;
  String? _bank;
  String? _ktp;
  String? _selfie;
  String? _storefront;
  late Set<String> _diets;
  bool _agree = false;
  bool _attempted = false;
  late final bool _resubmit;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    final p = ref.read(vendorProvider).profile;
    final v = p?.verification ?? const VendorVerification();
    _resubmit = p != null;

    _name = TextEditingController(text: p?.storeName ?? '');
    _address = TextEditingController(text: p?.address ?? '');
    _phone = TextEditingController(text: p?.phone ?? ref.read(profileProvider).phone);
    _description = TextEditingController(text: p?.description ?? '');
    _ownerName = TextEditingController(text: v.ownerName);
    _nik = TextEditingController(text: v.nik);
    _nib = TextEditingController(text: v.nib);
    _npwp = TextEditingController(text: v.npwp);
    _permit = TextEditingController(text: v.foodPermit);
    _halal = TextEditingController(text: v.halalCert);
    _account = TextEditingController(text: v.accountNumber);
    _holder = TextEditingController(text: v.accountHolder);
    _category = p?.category;
    _diets = {...?p?.diets};
    _bank = v.bankName.isEmpty ? null : v.bankName;
    _ktp = v.ktpPath.isEmpty ? null : v.ktpPath;
    _selfie = v.selfiePath.isEmpty ? null : v.selfiePath;
    _storefront = v.storefrontPath.isEmpty ? null : v.storefrontPath;
  }

  @override
  void dispose() {
    for (final c in [
      _name, _address, _phone, _description, _ownerName, _nik,
      _nib, _npwp, _permit, _halal, _account, _holder,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _needsHalal => _diets.contains('Halal');

  void _goTo(int step) => setState(() {
        _step = step;
        _attempted = false;
      });

  /// Memeriksa langkah aktif; true kalau boleh lanjut.
  bool _validateStep() {
    setState(() => _attempted = true);
    switch (_step) {
      case 1:
        final ok = _storeForm.currentState!.validate();
        return ok && _category != null;
      case 2:
        final ok = _ownerForm.currentState!.validate();
        return ok && _ktp != null && _selfie != null;
      case 3:
        final ok = _bizForm.currentState!.validate();
        return ok && _storefront != null;
      case 4:
        final ok = _bankForm.currentState!.validate();
        return ok && _bank != null;
      case 5:
        return _agree;
      default:
        return true;
    }
  }

  void _next() {
    if (!_validateStep()) return;
    if (_step < _titles.length - 1) {
      _goTo(_step + 1);
    } else {
      _submit();
    }
  }

  void _submit() {
    final profile = VendorProfile(
      storeName: _name.text.trim(),
      category: _category!,
      address: _address.text.trim(),
      phone: _phone.text.trim(),
      description: _description.text.trim(),
      diets: _diets,
      verification: VendorVerification(
        ownerName: _ownerName.text.trim(),
        nik: digitsOnly(_nik.text),
        ktpPath: _ktp!,
        selfiePath: _selfie!,
        nib: digitsOnly(_nib.text),
        npwp: _npwp.text.trim(),
        foodPermit: _permit.text.trim(),
        halalCert: _needsHalal ? _halal.text.trim() : '',
        storefrontPath: _storefront!,
        bankName: _bank!,
        accountNumber: _account.text.replaceAll(RegExp(r'\s'), ''),
        accountHolder: _holder.text.trim(),
      ),
    );
    ref.read(vendorProvider.notifier).apply(profile);
    if (_resubmit && context.canPop()) {
      context.pop();
    } else {
      context.pushReplacement('/vendor');
    }
  }

  // ---------- helpers ----------

  Widget _label(String text, {String? hint}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          if (hint != null) ...[
            const SizedBox(width: 6),
            Text(hint,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ]),
      );

  Widget _chip(String label, bool selected, VoidCallback onTap) => FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        backgroundColor: Colors.white,
        selectedColor: AppColors.primaryTint,
        side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? AppColors.primary : AppColors.text,
        ),
      );

  Widget _error(String text) => Padding(
        padding: const EdgeInsets.only(top: 6, left: 4),
        child: Text(text, style: const TextStyle(fontSize: 12.5, color: AppColors.error)),
      );

  Widget _info(IconData icon, String text) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFED7AA)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: AppColors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 12.5, height: 1.4, color: AppColors.textSecondary)),
          ),
        ]),
      );

  // ---------- steps ----------

  List<Widget> _stepIntro() => [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Why we verify every vendor',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            SizedBox(height: 6),
            Text(
              'Customers pay before they pick up, so trust matters. We check who you are and that your business is real before your store goes live. This keeps scammers out and protects you too.',
              style: TextStyle(height: 1.4, color: Color(0xFF065F46)),
            ),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('Please prepare',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        for (final (icon, text) in const [
          (Icons.storefront_outlined, 'Your store name, address and category'),
          (Icons.badge_outlined, 'Your KTP (ID card) and a selfie holding it'),
          (Icons.description_outlined, 'Your NIB (business ID); a halal certificate number if you sell halal food'),
          (Icons.photo_camera_outlined, 'A photo of your storefront'),
          (Icons.account_balance_outlined, 'A bank account in your own name for payouts'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconBadge(icon),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(text, style: const TextStyle(height: 1.35)),
                ),
              ),
            ]),
          ),
        const SizedBox(height: 8),
        _info(Icons.lock_outline,
            'Photos must be taken live with your camera. Your ID data is only used for verification and is never shown to customers.'),
      ];

  List<Widget> _stepStore() => [
        Form(
          key: _storeForm,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _label('Store name'),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  hintText: 'e.g. Roti Kita Bakery',
                  prefixIcon: Icon(Icons.storefront_outlined)),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Enter your store name (min. 3 characters)'
                  : null,
            ),
            const SizedBox(height: 18),
            _label('Category'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in storeCategories)
                _chip('${c.emoji} ${c.name}', _category == c.name,
                    () => setState(() => _category = c.name)),
            ]),
            if (_attempted && _category == null) _error('Choose a category'),
            const SizedBox(height: 18),
            _label('Address', hint: '(must match your storefront)'),
            TextFormField(
              controller: _address,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  hintText: 'Street, number, district, city',
                  prefixIcon: Icon(Icons.place_outlined)),
              validator: (v) => (v == null || v.trim().length < 8)
                  ? 'Enter a complete address'
                  : null,
            ),
            const SizedBox(height: 18),
            _label('Store phone number'),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  hintText: '08xx xxxx xxxx', prefixIcon: Icon(Icons.phone_outlined)),
              validator: (v) =>
                  isValidPhone(v ?? '') ? null : 'Enter a valid mobile number',
            ),
            const SizedBox(height: 18),
            _label('About your store', hint: '(optional)'),
            TextFormField(
              controller: _description,
              maxLines: 3,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  hintText: 'Tell customers what makes your food special'),
            ),
            const SizedBox(height: 10),
            _label('Dietary info', hint: '(what your food satisfies)'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final d in vendorDietOptions)
                _chip(d, _diets.contains(d), () => setState(() {
                      _diets.contains(d) ? _diets.remove(d) : _diets.add(d);
                    })),
            ]),
            if (_needsHalal)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _info(Icons.verified_outlined,
                    'Halal claims need a halal certificate number. You will enter it in the business documents step.'),
              ),
          ]),
        ),
      ];

  List<Widget> _stepOwner() => [
        Form(
          key: _ownerForm,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _label('Full name', hint: '(exactly as on your KTP)'),
            TextFormField(
              controller: _ownerName,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Enter your name as on your KTP'
                  : null,
            ),
            const SizedBox(height: 18),
            _label('NIK', hint: '(16 digits)'),
            TextFormField(
              controller: _nik,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
              ],
              decoration: InputDecoration(
                hintText: '16-digit ID number',
                prefixIcon: const Icon(Icons.badge_outlined),
                helperText: kDebugMode
                    ? 'Debug build: any 16 digits are accepted. Valid example: $sampleNik'
                    : 'Province (2) · area (4) · birth date DDMMYY (+40 on DD for women) · serial (4)',
                helperMaxLines: 2,
              ),
              validator: (v) {
                // Di build debug, 16 digit apa pun diterima supaya mudah diuji.
                if (kDebugMode && digitsOnly(v ?? '').length == 16) return null;
                return nikError(v ?? '');
              },
            ),
            const SizedBox(height: 20),
            PhotoField(
              label: 'Photo of your KTP',
              hint: 'Take a clear photo of your KTP.\nAll four corners and the text must be readable.',
              path: _ktp,
              errorText: _attempted && _ktp == null ? 'Take a photo of your KTP' : null,
              onChanged: (p) => setState(() => _ktp = p),
            ),
            const SizedBox(height: 20),
            PhotoField(
              label: 'Selfie holding your KTP',
              hint: 'Hold your KTP next to your face\nso we can confirm it is really you.',
              path: _selfie,
              useFrontCamera: true,
              errorText: _attempted && _selfie == null ? 'Take a selfie with your KTP' : null,
              onChanged: (p) => setState(() => _selfie = p),
            ),
          ]),
        ),
      ];

  List<Widget> _stepBusiness() => [
        Form(
          key: _bizForm,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _label('NIB (Nomor Induk Berusaha)', hint: '(13 digits)'),
            TextFormField(
              controller: _nib,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(13),
              ],
              decoration: const InputDecoration(
                  hintText: 'Your business ID', prefixIcon: Icon(Icons.description_outlined)),
              validator: (v) =>
                  isValidNib(v ?? '') ? null : 'Enter a valid 13-digit NIB',
            ),
            const SizedBox(height: 18),
            _label('NPWP', hint: '(optional)'),
            TextFormField(
              controller: _npwp,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  hintText: '15 or 16 digits', prefixIcon: Icon(Icons.receipt_outlined)),
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.isEmpty) return null;
                return isValidNpwp(s) ? null : 'Enter a valid NPWP';
              },
            ),
            const SizedBox(height: 18),
            _label('Food permit (PIRT / BPOM)', hint: '(optional)'),
            TextFormField(
              controller: _permit,
              decoration: const InputDecoration(
                  hintText: 'Permit number', prefixIcon: Icon(Icons.food_bank_outlined)),
            ),
            if (_needsHalal) ...[
              const SizedBox(height: 18),
              _label('Halal certificate number'),
              TextFormField(
                controller: _halal,
                decoration: const InputDecoration(
                    hintText: 'BPJPH / MUI certificate number',
                    prefixIcon: Icon(Icons.verified_outlined)),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Required because you selected Halal'
                    : null,
              ),
            ],
            const SizedBox(height: 20),
            PhotoField(
              label: 'Storefront photo',
              hint: 'Take a photo of the front of your store,\nshowing the sign or name.',
              path: _storefront,
              errorText:
                  _attempted && _storefront == null ? 'Take a photo of your storefront' : null,
              onChanged: (p) => setState(() => _storefront = p),
            ),
          ]),
        ),
      ];

  List<Widget> _stepBank() => [
        _info(Icons.shield_outlined,
            'Payouts are only sent to an account in your own name, after each pickup is confirmed. This protects both you and your customers.'),
        const SizedBox(height: 20),
        Form(
          key: _bankForm,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _label('Bank'),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final b in vendorBanks)
                _chip(b, _bank == b, () => setState(() => _bank = b)),
            ]),
            if (_attempted && _bank == null) _error('Choose your bank'),
            const SizedBox(height: 18),
            _label('Account number'),
            TextFormField(
              controller: _account,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
              ],
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_outlined)),
              validator: (v) => isValidAccountNumber(v ?? '')
                  ? null
                  : 'Enter a valid account number (8–16 digits)',
            ),
            const SizedBox(height: 18),
            _label('Account holder name'),
            TextFormField(
              controller: _holder,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline)),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter the account holder name';
                if (!namesMatch(v, _ownerName.text)) {
                  return 'Must match the name on your KTP (${_ownerName.text.trim()})';
                }
                return null;
              },
            ),
          ]),
        ),
      ];

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 112,
            child: Text(k,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(v,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
          ),
        ]),
      );

  Widget _thumb(String? path, String label) => Expanded(
        child: Column(children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: path == null
                  ? const ColoredBox(color: Color(0xFFF3F4F6))
                  : Image.file(File(path), fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const ColoredBox(color: Color(0xFFF3F4F6))),
            ),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
        ]),
      );

  Widget _section(String title, List<Widget> rows, int editStep) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: cardDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ),
            TextButton(onPressed: () => _goTo(editStep), child: const Text('Edit')),
          ]),
          ...rows,
        ]),
      );

  List<Widget> _stepReview() => [
        _section('Store', [
          _row('Name', _name.text.trim()),
          _row('Category', _category ?? '-'),
          _row('Address', _address.text.trim()),
          _row('Phone', _phone.text.trim()),
          if (_diets.isNotEmpty) _row('Dietary', (_diets.toList()..sort()).join(', ')),
        ], 1),
        _section('Owner', [
          _row('Name (KTP)', _ownerName.text.trim()),
          _row('NIK', maskNik(_nik.text)),
        ], 2),
        _section('Business', [
          _row('NIB', digitsOnly(_nib.text)),
          if (_npwp.text.trim().isNotEmpty) _row('NPWP', _npwp.text.trim()),
          if (_permit.text.trim().isNotEmpty) _row('Food permit', _permit.text.trim()),
          if (_needsHalal) _row('Halal cert.', _halal.text.trim()),
        ], 3),
        _section('Payout', [
          _row('Bank', _bank ?? '-'),
          _row('Account', maskAccount(_account.text)),
          _row('Holder', _holder.text.trim()),
        ], 4),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Photos',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 10),
            Row(children: [
              _thumb(_ktp, 'KTP'),
              const SizedBox(width: 10),
              _thumb(_selfie, 'Selfie'),
              const SizedBox(width: 10),
              _thumb(_storefront, 'Storefront'),
            ]),
          ]),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _agree = !_agree),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Checkbox(
              value: _agree,
              visualDensity: VisualDensity.compact,
              onChanged: (v) => setState(() => _agree = v ?? false),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 9),
                child: Text(
                  'I confirm all information is true and the documents are mine. I understand false information will lead to rejection or a permanent ban.',
                  style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.textSecondary),
                ),
              ),
            ),
          ]),
        ),
        if (_attempted && !_agree) _error('Please confirm to submit'),
        const SizedBox(height: 12),
        _info(Icons.schedule,
            'We review applications within 1–2 business days. You will get a notification when it is done.'),
      ];

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(profileProvider);
    if (!account.canOrder) return _PhoneGate(account: account);

    final steps = [
      _stepIntro, _stepStore, _stepOwner, _stepBusiness, _stepBank, _stepReview,
    ];
    final last = _step == _titles.length - 1;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_step - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Become a vendor'),
          leading: IconButton(
            icon: Icon(_step == 0 ? Icons.close : Icons.arrow_back),
            onPressed: () => _step == 0 ? context.pop() : _goTo(_step - 1),
          ),
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(_titles[_step],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ),
                Text('Step ${_step + 1} of ${_titles.length}',
                    style: const TextStyle(
                        fontSize: 12.5, color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_step + 1) / _titles.length,
                  minHeight: 6,
                  backgroundColor: AppColors.border,
                  color: AppColors.primary,
                ),
              ),
            ]),
          ),
          Expanded(
            child: ListView(
              key: ValueKey(_step),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: steps[_step](),
            ),
          ),
        ]),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              if (_step > 0) ...[
                OutlinedButton(
                  onPressed: () => _goTo(_step - 1),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(90, 52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  child: const Text('Back'),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(last
                      ? (_resubmit ? 'Resubmit application' : 'Submit application')
                      : _step == 0
                          ? 'Start'
                          : 'Continue'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Penjual wajib punya nomor HP yang sudah diverifikasi sebelum mendaftar.
class _PhoneGate extends StatelessWidget {
  final UserProfile account;
  const _PhoneGate({required this.account});

  @override
  Widget build(BuildContext context) {
    final hasPhone = account.phone.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Become a vendor')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.phone_iphone, size: 56, color: AppColors.accent),
            const SizedBox(height: 16),
            Text(hasPhone ? 'Verify your phone number first' : 'Add your phone number first',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Vendors need a verified phone number so customers and our team can reach you.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.4, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => hasPhone
                  ? context.push('/verify-phone',
                      extra: VerifyArgs.phone(phone: account.phone))
                  : context.push('/profile/edit'),
              child: Text(hasPhone ? 'Verify now' : 'Add phone number'),
            ),
          ]),
        ),
      ),
    );
  }
}
