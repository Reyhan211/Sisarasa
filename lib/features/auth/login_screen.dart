import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 48),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(20)),
              child: const Center(child: Text('🥐', style: TextStyle(fontSize: 36))),
            ),
            const SizedBox(height: 24),
            const Text('SisaRasa',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Rescue food, save money.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
            const SizedBox(height: 40),
            const TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                  hintText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
            ),
            const SizedBox(height: 12),
            const TextField(
              obscureText: true,
              decoration: InputDecoration(
                  hintText: 'Password', prefixIcon: Icon(Icons.lock_outline)),
            ),
            const SizedBox(height: 24),
            // TODO: connect to the login API (Laravel Sanctum)
            ElevatedButton(
                onPressed: () => context.go('/home'), child: const Text('Sign in')),
            const SizedBox(height: 12),
            TextButton(
                onPressed: () => context.go('/home'),
                child: const Text("Don't have an account? Sign up")),
          ],
        ),
      ),
    );
  }
}
