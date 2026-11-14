import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DesignIcon extends StatelessWidget {
  final String asset;
  final double size;
  const DesignIcon(this.asset, {super.key, this.size = 22});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Center(child: SvgPicture.asset('assets/figma/$asset.svg')),
  );
}
