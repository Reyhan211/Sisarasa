import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../providers.dart';
import 'store_card.dart';

/// Daftar toko untuk satu kategori. category == 'All' menampilkan semua toko.
class CategoryScreen extends ConsumerWidget {
  final String category;
  const CategoryScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(visibleStoresProvider);
    final stores =
        category == 'All' ? all : all.where((s) => s.category == category).toList();

    return Scaffold(
      appBar: AppBar(title: Text(category == 'All' ? 'All Stores' : category)),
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
