import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../../providers.dart';
import 'store_card.dart';
import 'store_map.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(filteredStoresProvider);
    final category = ref.watch(selectedCategoryProvider);
    final showMap = ref.watch(showMapProvider);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
            child: Row(children: [
              const Icon(Icons.location_on, color: AppColors.primary),
              const SizedBox(width: 4),
              const Text('Surabaya, Gubeng',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              onChanged: (v) =>
                  ref.read(searchQueryProvider.notifier).state = v,
              decoration: const InputDecoration(
                hintText: 'Cari toko atau makanan',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = categories[i];
                return ChoiceChip(
                  label: Text(c),
                  selected: category == c,
                  showCheckmark: false,
                  selectedColor: AppColors.primaryTint,
                  backgroundColor: Colors.white,
                  onSelected: (_) =>
                      ref.read(selectedCategoryProvider.notifier).state = c,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(children: [
              const Text('Dekat Anda',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const Spacer(),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: const [
                  ButtonSegment(
                      value: false,
                      icon: Icon(Icons.view_agenda_outlined),
                      label: Text('Daftar')),
                  ButtonSegment(
                      value: true,
                      icon: Icon(Icons.map_outlined),
                      label: Text('Peta')),
                ],
                selected: {showMap},
                onSelectionChanged: (s) =>
                    ref.read(showMapProvider.notifier).state = s.first,
              ),
            ]),
          ),
          Expanded(
            child: stores.isEmpty
                ? const Center(
                    child: Text('Tidak ada toko ditemukan',
                        style: TextStyle(color: AppColors.textSecondary)))
                : showMap
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                        child: StoreMap(stores: stores),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                        itemCount: stores.length,
                        itemBuilder: (_, i) => StoreCard(store: stores[i]),
                      ),
          ),
        ],
      ),
    );
  }
}
