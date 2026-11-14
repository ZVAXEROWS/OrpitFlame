import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/tag.dart';

class WorkspaceHeader extends StatelessWidget {
  final bool isWide;
  final int pageIndex;

  const WorkspaceHeader({
    super.key,
    required this.isWide,
    required this.pageIndex,
  });

  static const List<String> pageTitles = [
    'Explore research',
    'Compare investigations',
    'Research assistant',
    'Source library',
    'FLEX measurements',
    'Safety Insights',
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Container(
        height: 72,
        color: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: isWide ? 36 : 16),
        child: Row(
          children: [
            if (!isWide)
              IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                tooltip: 'Open navigation',
                icon: const Icon(Icons.menu),
              ),
            const Text(
              'Workspace',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                Icons.chevron_right,
                size: 16,
                color: AppColors.muted,
              ),
            ),
            Expanded(
              child: Text(
                pageTitles[pageIndex.clamp(0, pageTitles.length - 1)],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (constraints.maxWidth > 700)
              const Tag('NASA OPEN DATA', color: AppColors.teal),
          ],
        ),
      ),
    );
  }
}
