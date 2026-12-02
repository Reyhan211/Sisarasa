import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';

/// Satu baris item di keranjang / ringkasan checkout, lengkap dengan stepper jumlah.
class CartItemTile extends ConsumerWidget {
  final CartItem item;
  final bool showDelete;
  final bool outlined;
  const CartItemTile({
    super.key,
    required this.item,
    this.showDelete = false,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);
    final id = item.package.id;
    final max = math.min(item.package.stock, 5);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: outlined
          ? cardDecoration()
          : BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
      child: Row(children: [
        // TODO: replace with Image.network(package photo) when the API is ready
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
              color: Color(item.store.color),
              borderRadius: BorderRadius.circular(12)),
          child: Center(
              child: Text(item.store.emoji, style: const TextStyle(fontSize: 32))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(item.package.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              if (showDelete)
                InkWell(
                  onTap: () => cart.remove(id),
                  child: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.delete_outline,
                        size: 20, color: AppColors.textSecondary),
                  ),
                ),
            ]),
            Text(item.store.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 8),
            Row(children: [
              _QtyButton(
                  icon: Icons.remove,
                  onTap: item.qty > 1 ? () => cart.decrement(id) : null),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('${item.qty}',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              _QtyButton(
                  icon: Icons.add,
                  onTap: item.qty < max ? () => cart.increment(id) : null),
              const Spacer(),
              Text(rupiah(item.total),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon,
            size: 16,
            color: enabled ? AppColors.text : const Color(0xFFD1D5DB)),
      ),
    );
  }
}
