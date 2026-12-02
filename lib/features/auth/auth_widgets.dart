import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/brand_logo.dart';
import '../../core/theme.dart';

/// Kerangka layar auth: latar putih, dekorasi mangkuk di pojok kanan atas,
/// logo di tengah, judul, lalu konten. Tanpa gradasi.
class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Stack(children: [
            const Positioned(
              top: 0,
              right: 0,
              width: 190,
              height: 170,
              child: CustomPaint(painter: _CornerPainter()),
            ),
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    24, MediaQuery.paddingOf(context).top + 32, 24, 32),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration:
                      reduceMotion ? Duration.zero : const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, child) => Opacity(
                    opacity: v,
                    child: Transform.translate(
                        offset: Offset(0, 20 * (1 - v)), child: child),
                  ),
                  child: Column(children: [
                    const SisaRasaLogo(size: 64),
                    const SizedBox(height: 10),
                    const Text('SisaRasa',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF065F46))),
                    const SizedBox(height: 24),
                    Text(title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 26,
                            height: 1.2,
                            letterSpacing: -0.4,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text)),
                    const SizedBox(height: 6),
                    Text(subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 28),
                    Align(
                      alignment: Alignment.center,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: child,
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Lingkaran mint dengan mangkuk berisi daun, di pojok kanan atas.
class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawCircle(Offset(s.width, 0), 90, Paint()..color = const Color(0xFFD1FAE5));

    void leaf(double deg, double scale, Color color) {
      canvas.save();
      canvas.translate(138, 60);
      canvas.rotate(deg * math.pi / 180);
      canvas.scale(scale);
      final p = Path()
        ..moveTo(0, 0)
        ..cubicTo(-18, -10, -16, -36, 0, -44)
        ..cubicTo(16, -36, 18, -10, 0, 0)
        ..close();
      canvas.drawPath(p, Paint()..color = color);
      canvas.restore();
    }

    leaf(-38, 0.7, const Color(0xFF059669));
    leaf(38, 0.7, const Color(0xFF047857));
    leaf(0, 0.85, const Color(0xFF34D399));

    final bowl = Path()
      ..moveTo(108, 60)
      ..lineTo(168, 60)
      ..arcToPoint(const Offset(108, 60),
          radius: const Radius.circular(30), clockwise: true)
      ..close();
    canvas.drawPath(bowl, Paint()..color = Colors.white);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          const Rect.fromLTWH(128, 89, 20, 5), const Radius.circular(2.5)),
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Field dengan label yang naik ke atas (floating label).
class AuthField extends StatefulWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  late bool _obscure = widget.isPassword;

  OutlineInputBorder _border(Color color, [double width = 1.2]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscure,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        labelStyle: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        floatingLabelStyle: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary),
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        prefixIcon: Icon(widget.icon, size: 20),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                ),
              )
            : null,
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, 2),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 2),
      ),
    );
  }
}

/// Tombol utama berbentuk kapsul dengan indikator loading.
class AuthButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;
  const AuthButton(
      {super.key, required this.label, required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      // Tetap aktif saat loading supaya warna tidak pudar; tap diabaikan.
      onPressed: loading ? () {} : onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
            fontFamily: appFontFamily, fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
            )
          : Text(label),
    );
  }
}

/// Pemisah dengan teks di tengah, mis. "or continue with".
class OrDivider extends StatelessWidget {
  final String label;
  const OrDivider(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      const Expanded(child: Divider(color: AppColors.border)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ),
      const Expanded(child: Divider(color: AppColors.border)),
    ]);
  }
}

/// Tiga tombol sosial bulat: Google, Facebook, Apple.
/// TODO: ganti huruf "G" dan "f" dengan logo resmi (aset SVG / paket ikon brand).
class SocialButtons extends StatelessWidget {
  final void Function(String provider) onTap;
  const SocialButtons({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      _SocialCircle(
        label: 'Continue with Google',
        fill: Colors.white,
        bordered: true,
        onTap: () => onTap('Google'),
        child: const Text('G',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF4285F4))),
      ),
      const SizedBox(width: 16),
      _SocialCircle(
        label: 'Continue with Facebook',
        fill: const Color(0xFF1877F2),
        onTap: () => onTap('Facebook'),
        child: const Text('f',
            style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
      const SizedBox(width: 16),
      _SocialCircle(
        label: 'Continue with Apple',
        fill: const Color(0xFF111827),
        onTap: () => onTap('Apple'),
        child: const Icon(Icons.apple, size: 26, color: Colors.white),
      ),
    ]);
  }
}

class _SocialCircle extends StatelessWidget {
  final String label;
  final Color fill;
  final bool bordered;
  final VoidCallback onTap;
  final Widget child;
  const _SocialCircle({
    required this.label,
    required this.fill,
    required this.onTap,
    required this.child,
    this.bordered = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: fill,
        shape: CircleBorder(
          side: bordered
              ? const BorderSide(color: AppColors.border, width: 1.2)
              : BorderSide.none,
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 52, height: 52, child: Center(child: child)),
        ),
      ),
    );
  }
}

/// Baris "pertanyaan + tautan", mis. "New to SisaRasa? Sign up".
class AuthFooterLink extends StatelessWidget {
  final String prefix;
  final String action;
  final VoidCallback onTap;
  const AuthFooterLink(
      {super.key, required this.prefix, required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(prefix,
          style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary)),
      TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        child: Text(action,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
      ),
    ]);
  }
}

final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
