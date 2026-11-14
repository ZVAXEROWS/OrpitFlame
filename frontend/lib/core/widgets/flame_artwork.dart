import 'package:material_ui/material_ui.dart';

class FlameArtwork extends StatelessWidget {
  const FlameArtwork({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 210,
    height: 175,
    child: CustomPaint(painter: _FlamePainter()),
  );
}

class _FlamePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (final radius in [50.0, 70.0, 87.0]) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: .12)
          ..style = PaintingStyle.stroke,
      );
    }
    canvas.drawCircle(
      center,
      48,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x88FFAD70), Color(0x00FFAD70)],
        ).createShader(Rect.fromCircle(center: center, radius: 48)),
    );
    final flame = Path()
      ..moveTo(center.dx, 26)
      ..cubicTo(center.dx + 12, 67, center.dx + 49, 70, center.dx + 27, 117)
      ..cubicTo(center.dx + 5, 147, center.dx - 45, 124, center.dx - 30, 92)
      ..cubicTo(center.dx - 22, 73, center.dx - 9, 59, center.dx, 26);
    canvas.drawPath(
      flame,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFB879), Color(0xFFF36E39)],
        ).createShader(Rect.fromLTWH(65, 26, 80, 120)),
    );
    canvas.drawCircle(
      Offset(center.dx + 66, center.dy - 26),
      4,
      Paint()..color = const Color(0xFF8BD7DD),
    );
    canvas.drawCircle(
      Offset(center.dx - 56, center.dy + 42),
      3,
      Paint()..color = const Color(0xFFF8BC84),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
