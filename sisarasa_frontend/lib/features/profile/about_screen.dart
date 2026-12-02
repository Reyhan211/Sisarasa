import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/brand_logo.dart';
import '../../core/theme.dart';
import 'profile_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPage(
      title: 'About',
      children: [
        const SizedBox(height: 16),
        const Center(child: SisaRasaLogo(size: 84)),
        const SizedBox(height: 16),
        const Center(
          child: Text('SisaRasa',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text('Version 1.0.0',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        const SizedBox(height: 16),
        const Text(
          'SisaRasa connects you with nearby stores that have surplus food at the end of the day. Eat well, spend less, and help reduce food waste.',
          textAlign: TextAlign.center,
          style: TextStyle(height: 1.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 28),
        SettingsGroup(children: [
          SettingsTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () => context.push('/legal/terms'),
          ),
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            color: const Color(0xFF2563EB),
            title: 'Privacy Policy',
            onTap: () => context.push('/legal/privacy'),
          ),
          SettingsTile(
            icon: Icons.code,
            color: AppColors.textSecondary,
            title: 'Open-source licenses',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'SisaRasa',
              applicationVersion: '1.0.0',
            ),
          ),
        ]),
      ],
    );
  }
}
