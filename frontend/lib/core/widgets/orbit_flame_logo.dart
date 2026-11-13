import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class OrbitFlameLogo extends StatelessWidget {
  final double size;

  const OrbitFlameLogo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SunburstFlamePainter()),
    );
  }
}

class _SunburstFlamePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const petalCount = 12;

    for (int i = 0; i < petalCount; i++) {
      final angle = (i * 2 * math.pi) / petalCount;
      final paint = Paint()
        ..color = (i % 2 == 0)
            ? AppColors.terracotta
            : const Color(0xFFE27238)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      final path = Path()
        ..moveTo(0, -radius * 0.25)
        ..quadraticBezierTo(radius * 0.22, -radius * 0.65, 0, -radius * 0.95)
        ..quadraticBezierTo(-radius * 0.22, -radius * 0.65, 0, -radius * 0.25)
        ..close();

      canvas.drawPath(path, paint);
      canvas.restore();
    }

    // Small dark central core
    canvas.drawCircle(
      center,
      radius * 0.16,
      Paint()..color = AppColors.espresso,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

