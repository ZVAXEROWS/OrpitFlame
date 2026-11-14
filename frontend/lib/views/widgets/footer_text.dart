import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

class FooterText extends StatelessWidget {
  const FooterText({super.key});

  @override
  Widget build(BuildContext context) => const Text(
    'PUBLIC NASA SOURCES  ·  Source files audited 7 Nov 2026  ·  Research support, with evidence you can inspect.',
    style: TextStyle(color: AppColors.muted, fontSize: 10, height: 1.7),
  );
}
