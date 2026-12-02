import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Logo SisaRasa: sendok dengan mangkuk berbentuk daun di dalam lingkaran hijau tua.
/// Digambar dengan CustomPaint, jadi tajam di ukuran berapa pun dan tanpa file gambar.
class SisaRasaLogo extends StatelessWidget {
  final double size;
  const SisaRasaLogo({super.key, this.size = 84});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Koordinat dirancang dalam kotak 84x84 dengan pusat di (0, 0).
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 84);

    canvas.drawCircle(Offset.zero, 42, Paint()..color = const Color(0xFF064E3B));

    canvas.rotate(35 * math.pi / 180);

    final leaf = Path()
      ..moveTo(0, -36)
      ..cubicTo(-18, -26, -16, 0, 0, 8)
      ..cubicTo(16, 0, 18, -26, 0, -36)
      ..close();
    canvas.drawPath(leaf, Paint()..color = const Color(0xFFD1FAE5));

    canvas.drawLine(
      const Offset(0, -26),
      const Offset(0, 4),
      Paint()
        ..color = const Color(0xFF10B981)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      const Offset(0, 8),
      const Offset(0, 38),
      Paint()
        ..color = const Color(0xFFD1FAE5)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
