import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/prefs.dart';
import '../../core/theme.dart';

class _Page {
  final IconData icon;
  final IconData badgeA;
  final IconData badgeB;
  final String title;
  final String body;
  const _Page(this.icon, this.badgeA, this.badgeB, this.title, this.body);
}

const _pages = [
  _Page(
    Icons.restaurant_rounded,
    Icons.local_offer_outlined,
    Icons.eco_outlined,
    'Rescue good food',
    'Discover surplus meals from nearby restaurants, cafes and bakeries at up to 70% off.',
  ),
  _Page(
    Icons.qr_code_2_rounded,
    Icons.place_outlined,
    Icons.schedule,
    'Order, then pick up',
    'Pay in the app, show your QR code at the store, and collect your package during the pickup window.',
  ),
  _Page(
    Icons.eco_rounded,
    Icons.savings_outlined,
    Icons.public,
    'Save money, save the planet',
    'Every meal you rescue keeps good food out of the bin and cuts CO₂. Track your impact in your account.',
  ),
];

/// Tiga layar pengantar yang hanya tampil saat pertama kali membuka aplikasi.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _last => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish(String route) async {
    await markOnboardingSeen();
    if (mounted) context.go(route);
  }

  void _next() {
    if (_last) {
      _finish('/register');
    } else {
      _controller.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 0),
              child: TextButton(
                onPressed: () => _finish('/login'),
                child: Text(_last ? '' : 'Skip',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _PageView(page: _pages[i]),
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _pages.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _index ? 26 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _index ? AppColors.primary : AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
            child: ElevatedButton(
              onPressed: _next,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: const StadiumBorder(),
              ),
              child: Text(_last ? 'Get started' : 'Next'),
            ),
          ),
          SizedBox(
            height: 48,
            child: _last
                ? TextButton(
                    onPressed: () => _finish('/login'),
                    child: const Text('I already have an account',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  )
                : null,
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

class _PageView extends StatelessWidget {
  final _Page page;
  const _PageView({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(
          width: 260,
          height: 260,
          child: Stack(alignment: Alignment.center, children: [
            Container(
              width: 230,
              height: 230,
              decoration: const BoxDecoration(
                  color: AppColors.primaryTint, shape: BoxShape.circle),
            ),
            Container(
              width: 150,
              height: 150,
              decoration: const BoxDecoration(
                  color: AppColors.primary, shape: BoxShape.circle),
              child: Icon(page.icon, size: 78, color: Colors.white),
            ),
            Positioned(top: 18, right: 12, child: _Badge(page.badgeA, AppColors.accent)),
            Positioned(
                bottom: 22, left: 8, child: _Badge(page.badgeB, const Color(0xFF2563EB))),
          ]),
        ),
        const SizedBox(height: 36),
        Text(page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
        const SizedBox(height: 12),
        Text(page.body,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 15, height: 1.5, color: AppColors.textSecondary)),
      ]),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _Badge(this.icon, this.color);

  @override
  Widget build(BuildContext context) => Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 28, color: color),
      );
}
