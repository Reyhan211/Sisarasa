import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../providers.dart';
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

/// Pindai QR pesanan pelanggan untuk menyelesaikan pickup.
class VendorScanScreen extends ConsumerStatefulWidget {
  const VendorScanScreen({super.key});

  @override
  ConsumerState<VendorScanScreen> createState() => _VendorScanScreenState();
}

class _VendorScanScreenState extends ConsumerState<VendorScanScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_busy) return;
    String? value;
    for (final b in capture.barcodes) {
      if (b.rawValue != null && b.rawValue!.isNotEmpty) {
        value = b.rawValue;
        break;
      }
    }
    if (value == null) return;

    _busy = true;
    final order =
        ref.read(ordersProvider.notifier).completeByCode(vendorStoreId, value);
    if (order != null) {
      showSnack(context, '${order.code} completed. Enjoy!');
      if (mounted) context.pop();
      return;
    }
    showSnack(context, 'This QR is not an active order for your store.');
    // Beri jeda supaya kode yang sama tidak langsung terbaca berulang.
    await Future<void>.delayed(const Duration(seconds: 2));
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan order QR'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Flashlight',
            onPressed: _controller.toggleTorch,
            icon: const Icon(Icons.flashlight_on_outlined),
          ),
        ],
      ),
      body: Stack(children: [
        MobileScanner(controller: _controller, onDetect: _onDetect),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
        const Positioned(
          left: 24,
          right: 24,
          bottom: 48,
          child: Text(
            "Point the camera at the customer's QR code",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ]),
    );
  }
}
