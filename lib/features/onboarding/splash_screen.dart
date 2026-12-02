import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/brand_logo.dart';
import '../../core/prefs.dart';

/// Layar pembuka: logo + nama aplikasi, lalu menuju onboarding (pertama kali) atau login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _bg = Color(0xFF064E3B);

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final seen = await hasSeenOnboarding();
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    context.go(seen ? '/login' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: _bg,
        body: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 800),
            curve: Curves.easeOutBack,
            builder: (context, v, child) => Opacity(
              opacity: v.clamp(0.0, 1.0),
              child: Transform.scale(scale: 0.8 + 0.2 * v, child: child),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 3),
                ),
                child: const SisaRasaLogo(size: 104),
              ),
              const SizedBox(height: 22),
              const Text('SisaRasa',
                  style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: Colors.white)),
              const SizedBox(height: 6),
              const Text('Rescue food, save money.',
                  style: TextStyle(fontSize: 15, color: Color(0xFFD1FAE5))),
            ]),
          ),
        ),
      ),
    );
  }
}
