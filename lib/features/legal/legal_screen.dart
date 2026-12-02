import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'legal_texts.dart';

/// Menampilkan dokumen hukum (Terms / Privacy) per bagian.
class LegalScreen extends StatelessWidget {
  final String title;
  final List<LegalSection> sections;
  const LegalScreen({super.key, required this.title, required this.sections});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 32), children: [
        Text('Last updated: $legalLastUpdated',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFED7AA)),
          ),
          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline, size: 18, color: AppColors.accent),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Draft prepared for a course project. Have a legal professional review it before a public launch.',
                style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        for (final s in sections) ...[
          const SizedBox(height: 16),
          Text(s.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(s.body,
              style: const TextStyle(
                  fontSize: 14, height: 1.55, color: AppColors.textSecondary)),
        ],
      ]),
    );
  }
}
