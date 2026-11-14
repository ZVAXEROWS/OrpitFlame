import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/models.dart';

class SamplePainter extends CustomPainter {
  final List<FlexRecord> records;

  SamplePainter(this.records);

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTWH(50, 15, size.width - 75, size.height - 60);

    void label(String value, Offset position) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: const TextStyle(fontSize: 10, color: AppColors.muted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, position);
    }

    for (var i = 0; i <= 4; i++) {
      final y = plot.bottom - plot.height * i / 4;
      canvas.drawLine(
        Offset(plot.left, y),
        Offset(plot.right, y),
        Paint()..color = AppColors.line,
      );
      label((i / 4).toStringAsFixed(2), Offset(12, y - 6));
      final x = plot.left + plot.width * i / 4;
      label((1 + i).toString(), Offset(x - 3, plot.bottom + 8));
    }
    label('K [mm²/s]', const Offset(4, 0));
    label(
      'Initial diameter [mm]',
      Offset(math.max(50, plot.center.dx - 40), plot.bottom + 28),
    );

    for (final row in records) {
      final x = row.initialDiameterMm;
      final y = row.burningRateConstantMm2s;
      if (x == null || y == null) continue;

      final point = Offset(
        plot.left + (x - 1) / 4 * plot.width,
        plot.bottom - y * plot.height,
      );

      canvas.drawCircle(
        point,
        5,
        Paint()
          ..color = row.fuel == 'Methanol'
              ? AppColors.orange
              : AppColors.solidFuel,
      );
      canvas.drawCircle(
        point,
        5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant SamplePainter oldDelegate) =>
      oldDelegate.records != records;
}
