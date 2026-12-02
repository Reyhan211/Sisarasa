import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../data/sections.dart';
import '../../providers.dart';
import 'store_card.dart';

/// Halaman "More": semua toko untuk satu section.
class SectionScreen extends ConsumerWidget {
  final StoreSection section;
  const SectionScreen({super.key, required this.section});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = section.apply(ref.watch(visibleStoresProvider));

    return Scaffold(
      appBar: AppBar(title: Text(section.title)),
      body: stores.isEmpty
          ? const Center(
              child: Text('No stores found',
                  style: TextStyle(color: AppColors.textSecondary)))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: stores.length,
              itemBuilder: (_, i) => StoreCard(store: stores[i]),
            ),
    );
  }
}
