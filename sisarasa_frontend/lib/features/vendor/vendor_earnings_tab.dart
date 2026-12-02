import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

class VendorEarningsTab extends ConsumerWidget {
  const VendorEarningsTab({super.key});

  Widget _row(String k, String v, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Text(k, style: const TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(v,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600, color: color)),
        ]),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(earningsProvider);
    final vendor = ref.watch(vendorProvider);
    final canWithdraw = e.available >= minWithdrawal;
    final now = DateTime.now();
    final maxDay = e.last7Days.fold<int>(0, (m, v) => v > m ? v : m);

    return ListView(padding: const EdgeInsets.all(20), children: [
      // Saldo
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Available balance',
              style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 13)),
          const SizedBox(height: 4),
          Text(rupiah(e.available),
              style: const TextStyle(
                  color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('${rupiah(e.held)} on hold until pickup',
              style: const TextStyle(color: Color(0xFFD1FAE5), fontSize: 12.5)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: canWithdraw ? () => _withdrawSheet(context, ref, e.available) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                disabledBackgroundColor: Colors.white.withValues(alpha: 0.35),
                disabledForegroundColor: Colors.white70,
              ),
              child: const Text('Withdraw'),
            ),
          ),
          if (!canWithdraw)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Minimum withdrawal is ${rupiah(minWithdrawal)}',
                  style: const TextStyle(color: Color(0xFFD1FAE5), fontSize: 12)),
            ),
        ]),
      ),
      const SizedBox(height: 16),

      // Rincian
      Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Sales summary',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 6),
          _row('Gross sales', rupiah(e.gross)),
          _row('Platform fee (${(platformFeeRate * 100).round()}%)', '-${rupiah(e.fee)}'),
          const Divider(height: 20),
          _row('Total earned', rupiah(e.net), bold: true, color: AppColors.primary),
          if (e.noShows > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  '${e.noShows} no-show order${e.noShows > 1 ? 's' : ''} included (you are paid even when customers do not come).',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
            ),
        ]),
      ),
      const SizedBox(height: 16),

      // Grafik 7 hari
      Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Last 7 days',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 16),
          SizedBox(
            height: 130,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text(e.last7Days[i] > 0 ? '${(e.last7Days[i] / 1000).round()}k' : '',
                        style: const TextStyle(
                            fontSize: 10.5, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      height: maxDay == 0 ? 4 : 4 + 80 * e.last7Days[i] / maxDay,
                      decoration: BoxDecoration(
                        color: i == 6 ? AppColors.primary : AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                        _weekdays[now.subtract(Duration(days: 6 - i)).weekday - 1],
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),

      // Dampak
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primaryTint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your impact',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 12),
          Row(children: [
            _Impact('${e.mealsRescued}', 'Meals rescued'),
            _Impact('${e.co2Kg.toStringAsFixed(e.co2Kg % 1 == 0 ? 0 : 1)} kg', 'CO₂ avoided'),
            _Impact(rupiah(e.customerSavings), 'Customers saved'),
          ]),
        ]),
      ),
      const SizedBox(height: 20),

      // Riwayat penarikan
      const Text('Withdrawal history',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      if (vendor.payouts.isEmpty)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: cardDecoration(),
          child: const Text('No withdrawals yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary)),
        )
      else
        for (final p in vendor.payouts)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: cardDecoration(),
            child: Row(children: [
              const IconBadge(Icons.account_balance_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(rupiah(p.amount),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('${p.destination} · ${p.date.day} ${_months[p.date.month - 1]}',
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.textSecondary)),
                ]),
              ),
              const Text('Processing',
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accent)),
            ]),
          ),
      const SizedBox(height: 4),
      TextButton.icon(
        onPressed: () => context.push('/vendor/help'),
        icon: const Icon(Icons.help_outline, size: 18),
        label: const Text('How payouts work'),
      ),
    ]);
  }

  void _withdrawSheet(BuildContext context, WidgetRef ref, int available) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _WithdrawSheet(available: available),
    );
  }
}

/// Sheet penarikan dana. Controller dimiliki dan di-dispose oleh State-nya sendiri.
class _WithdrawSheet extends ConsumerStatefulWidget {
  final int available;
  const _WithdrawSheet({required this.available});

  @override
  ConsumerState<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends ConsumerState<_WithdrawSheet> {
  late final TextEditingController _amount;
  String? _error;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(text: '${widget.available}');
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _confirm() {
    final value = int.tryParse(_amount.text) ?? 0;
    if (value < minWithdrawal) {
      setState(() => _error = 'Minimum is ${rupiah(minWithdrawal)}');
      return;
    }
    if (value > widget.available) {
      setState(() => _error = 'More than your available balance');
      return;
    }
    final ok = ref.read(vendorProvider.notifier).withdraw(value);
    showSnack(
        context,
        ok
            ? 'Withdrawal requested. It arrives in 1–2 business days.'
            : 'Could not process the withdrawal.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final v = ref.watch(vendorProvider).profile?.verification;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Withdraw',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
              v == null
                  ? 'To your registered bank account'
                  : 'To ${v.bankName} ${v.maskedAccount} · ${v.accountHolder}',
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(prefixText: 'Rp ', errorText: _error),
          ),
          const SizedBox(height: 6),
          Text('Available ${rupiah(widget.available)} · minimum ${rupiah(minWithdrawal)}',
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _confirm, child: const Text('Confirm withdrawal')),
        ],
      ),
    );
  }
}

class _Impact extends StatelessWidget {
  final String value;
  final String label;
  const _Impact(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF065F46))),
          ),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF065F46))),
        ]),
      );
}
