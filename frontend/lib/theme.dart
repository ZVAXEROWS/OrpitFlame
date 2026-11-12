import 'package:material_ui/material_ui.dart';

const ink = Color(0xFF182B43);
const muted = Color(0xFF657487);
const orange = Color(0xFFE96335);
const navy = Color(0xFF101D30);
const line = Color(0xFFE3E8EE);
const canvas = Color(0xFFF4F6F9);

ThemeData appTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: orange,
    primary: orange,
    surface: Colors.white,
  ),
  scaffoldBackgroundColor: canvas,
  fontFamily: 'Arial',
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 14, color: ink, height: 1.5),
    bodySmall: TextStyle(fontSize: 12, color: muted, height: 1.5),
    titleLarge: TextStyle(
      fontSize: 24,
      color: ink,
      fontWeight: FontWeight.w700,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      color: ink,
      fontWeight: FontWeight.w700,
    ),
  ),
  dividerTheme: const DividerThemeData(color: line, thickness: 1),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: line),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: orange,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: ink,
      side: const BorderSide(color: line),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    ),
  ),
);

class Tag extends StatelessWidget {
  final String text;
  final Color color;
  const Tag(this.text, {super.key, this.color = muted});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
    ),
  );
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(13),
    ),
    child: child,
  );
}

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
