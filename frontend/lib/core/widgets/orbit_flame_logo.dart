import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OrbitFlameLogo extends StatelessWidget {
  final double size;
  const OrbitFlameLogo({super.key, this.size = 34});
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/figma/imgFrame4.svg',
    width: size,
    height: size * 38 / 39,
  );
}
