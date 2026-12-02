import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../profile/profile_state.dart';
import '../profile/profile_widgets.dart';
import 'auth_state.dart';
import 'auth_widgets.dart';

/// Tampilkan kode di layar supaya bisa dites tanpa backend.
/// Ubah ke false saat email sungguhan sudah dikirim oleh server.
const kShowDemoCode = true;

class VerifyArgs {
  final String target; // email atau nomor HP yang dituju
  final bool isPhone;
  final String name; // dipakai saat verifikasi email setelah register

  const VerifyArgs.email({required this.name, required String email})
      : target = email,
        isPhone = false;

  const VerifyArgs.phone({required String phone})
      : target = phone,
        isPhone = true,
        name = '';
}

class OtpScreen extends ConsumerStatefulWidget {
  final VerifyArgs args;
  const OtpScreen({super.key, required this.args});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const _length = 6;
  static const _cooldown = 30;

  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = _cooldown;
  late String _code;
  bool _error = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _sendCode();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _sendCode() {
    // TODO: panggil API untuk mengirim kode ke widget.args.target
    // (email: POST /api/email/send-code, HP: POST /api/phone/send-code). Sementara kode dibuat di sini.
    _code = (100000 + math.Random().nextInt(900000)).toString();
    _seconds = _cooldown;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _seconds--;
        if (_seconds <= 0) {
          _seconds = 0;
          t.cancel();
        }
      });
    });
  }

  void _onChanged(String v) {
    setState(() => _error = false);
    if (v.length == _length) _verify();
  }

  Future<void> _verify() async {
    if (_loading) return;
    if (_ctrl.text.length < _length) {
      showSnack(context, 'Enter the 6-digit code');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    // TODO: kirim _ctrl.text ke API untuk diverifikasi (mis. POST /api/email/verify).
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    if (_ctrl.text == _code) {
      final notifier = ref.read(profileProvider.notifier);
      if (widget.args.isPhone) {
        notifier.save(ref.read(profileProvider).copyWith(
              phone: widget.args.target,
              phoneVerified: true,
            ));
        showSnack(context, 'Phone number verified');
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      } else {
        notifier.save(
            UserProfile(name: widget.args.name, email: widget.args.target));
        ref.read(authProvider.notifier).signIn();
        context.go('/home');
      }
    } else {
      setState(() {
        _loading = false;
        _error = true;
      });
      _focus.requestFocus();
    }
  }

  void _resend() {
    _ctrl.clear();
    setState(() {
      _error = false;
      _sendCode();
    });
    _focus.requestFocus();
    showSnack(context, 'A new code has been sent');
  }

  Widget _box(int i) {
    final text = _ctrl.text;
    final filled = i < text.length;
    final active = _focus.hasFocus && i == math.min(text.length, _length - 1);
    final borderColor = _error
        ? AppColors.error
        : (active || filled)
            ? AppColors.primary
            : AppColors.border;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: active ? 2 : 1.2),
          ),
          child: Text(filled ? text[i] : '',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: widget.args.isPhone ? 'Verify your phone' : 'Check your email',
      subtitle: widget.args.isPhone
          ? 'We sent a 6-digit code via SMS to ${widget.args.target}'
          : 'We sent a 6-digit code to ${widget.args.target}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          height: 56,
          child: Stack(children: [
            Row(children: [for (var i = 0; i < _length; i++) _box(i)]),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focus,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(_length),
                  ],
                  enableInteractiveSelection: false,
                  showCursor: false,
                  onChanged: _onChanged,
                ),
              ),
            ),
          ]),
        ),
        if (_error)
          const Padding(
            padding: EdgeInsets.only(top: 10, left: 4),
            child: Text('Incorrect code. Please try again.',
                style: TextStyle(fontSize: 13, color: AppColors.error)),
          ),
        if (kShowDemoCode) ...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text.rich(TextSpan(
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF065F46)),
              children: [
                TextSpan(
                    text:
                        'Demo mode: no ${widget.args.isPhone ? 'SMS' : 'email'} is actually sent. Your code is '),
                TextSpan(
                    text: _code,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ],
            )),
          ),
        ],
        const SizedBox(height: 24),
        AuthButton(label: 'Verify', loading: _loading, onPressed: _verify),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text("Didn't get the code?",
              style: TextStyle(color: AppColors.textSecondary)),
          TextButton(
            onPressed: _seconds == 0 ? _resend : null,
            child: Text(_seconds == 0 ? 'Resend' : 'Resend in ${_seconds}s',
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 16),
        Center(
          child: TextButton.icon(
            onPressed: () => widget.args.isPhone
                ? context.pushReplacement('/profile/edit')
                : context.go('/register'),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(widget.args.isPhone
                ? 'Change phone number'
                : 'Use a different email'),
          ),
        ),
      ]),
    );
  }
}
