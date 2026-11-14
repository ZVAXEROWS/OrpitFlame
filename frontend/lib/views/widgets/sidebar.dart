import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/widgets/design_icon.dart';
import 'library_actions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/orbit_flame_logo.dart';
import '../../viewmodels/viewmodels.dart';

class Sidebar extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggleExpand;

  const Sidebar({
    super.key,
    this.isExpanded = true,
    required this.onToggleExpand,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, int>(
      builder: (context, currentPage) {
        return Container(
          width: isExpanded ? 230 : 76,
          margin: const EdgeInsets.fromLTRB(14, 18, 8, 18),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7F7),
            borderRadius: BorderRadius.circular(19),
          ),
          child: Column(
            crossAxisAlignment: isExpanded
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              // Header
              _buildHeader(),
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 16),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: isExpanded
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          if (isExpanded)
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 6,
                              ),
                              child: Text(
                                'MENU',
                                style: TextStyle(
                                  color: AppColors.espresso,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          for (final item in const [
                            (0, 'Dashboard'),
                            (1, 'Compare'),
                            (3, 'All Papers'),
                            (5, 'Safety Insights'),
                            (2, 'Research Assistant'),
                          ])
                            _buildMenuItem(
                              context: context,
                              index: item.$1,
                              icon: Icons.circle_outlined,
                              title: item.$2,
                              currentPage: currentPage,
                            ),
                          _buildGeneralItem(
                            context: context,
                            icon: Icons.bookmark_border,
                            title: 'Saved Papers',
                            primary: true,
                            onTap: () => showBookmarks(context),
                          ),
                          _buildGeneralItem(
                            context: context,
                            icon: Icons.format_color_text,
                            title: 'Highlights',
                            primary: true,
                            onTap: () => showHighlights(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Divider above General
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 12),

              // General section label
              if (isExpanded)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22, vertical: 6),
                  child: Text(
                    'GENERAL',
                    style: TextStyle(
                      color: AppColors.espresso,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

              _buildGeneralItem(
                context: context,
                icon: Icons.settings_outlined,
                title: 'Settings',
              ),
              _buildGeneralItem(
                context: context,
                icon: Icons.help_outline,
                title: 'Help',
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('About OrbitFlame'),
                    content: const SizedBox(
                      width: 480,
                      child: SingleChildScrollView(
                        child: Text(
                          'Explore NASA research on fire in microgravity. OrbitFlame connects research papers, experiment data, and original figures to help you understand combustion and spacecraft fire safety.\n\n'
                          'Search: ask a research question in English. Results are ranked using semantic and keyword retrieval. Open the evidence to inspect the relevant PDF page, text, and figures.\n\n'
                          'Compare: select papers using Compare, then switch between your selections to explore their findings and limitations.\n\n'
                          'Research Assistant and Safety Insights: get explanations grounded in the indexed documents, with links to their sources. If the evidence is insufficient, the assistant should say so.\n\n'
                          'Your workspace: bookmark papers to read later, save text highlights with their paper and page, and revisit opened papers and searches in History. These are stored on this device.\n\n'
                          'Demo limits: the library contains selected research, not the entire NASA archive. AI uses a free plan, so request limits or temporary delays may apply. Source documents remain available for verification.',
                          style: TextStyle(height: 1.6, fontSize: 13),
                        ),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Got it'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // User profile at bottom
              _buildUserProfile(),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    final toggle = IconButton(
      tooltip: 'Toggle sidebar',
      onPressed: onToggleExpand,
      icon: const DesignIcon('imgGroup12', size: 19),
    );
    if (isExpanded) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        child: Row(
          children: [
            const OrbitFlameLogo(size: 34),
            const SizedBox(width: 7),
            const Expanded(
              child: Text(
                'OrbitFlame',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.espresso,
                ),
              ),
            ),
            toggle,
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          const OrbitFlameLogo(size: 32),
          const Text(
            'OrbitFlame',
            style: TextStyle(fontSize: 8, color: AppColors.espresso),
          ),
          const SizedBox(height: 18),
          toggle,
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String title,
    required int currentPage,
  }) {
    final isSelected = currentPage == index || (index == 5 && currentPage == 4);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        label: isExpanded ? null : title,
        button: true,
        selected: isSelected,
        child: InkWell(
          onTap: () {
            if (MediaQuery.sizeOf(context).width < 1000) {
              Navigator.maybePop(context);
            }
            context.read<NavigationCubit>().setPage(index);

            if (index == 1) {
              final selected = context.read<SelectionBloc>().state.studyIds;
              final topic = context.read<ExplorerBloc>().state.topic;
              if (selected.length >= 2) {
                context.read<ComparisonBloc>().add(
                  CompareStudies(
                    investigationIds: selected,
                    researchTopic: topic,
                  ),
                );
              }
            } else if (index == 4) {
              context.read<FlexBloc>().add(const LoadFlexExperiments());
            }
          },
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height < 760 ? 40 : 48,
            child: Row(
              children: [
                // Active orange pill on the left edge
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.terracotta
                        : Colors.transparent,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                DesignIcon(
                  [
                    'imgGroup',
                    'imgMaterialSymbolsLightTextCompareOutline',
                    'imgGroup3',
                    'imgGroup1',
                    'imgGroup2',
                    'imgGroup2',
                  ][index],
                ),
                if (isExpanded) ...[
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.espresso,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    bool primary = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        label: isExpanded ? null : title,
        button: true,
        enabled: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: primary
                ? (MediaQuery.sizeOf(context).height < 760 ? 40 : 48)
                : 38,
            child: Row(
              children: [
                const SizedBox(width: 18),
                Icon(
                  icon,
                  size: 22,
                  color: primary ? AppColors.espresso : const Color(0xFF6B7280),
                ),
                if (isExpanded) ...[
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: primary ? 15 : 13,
                        fontWeight: FontWeight.w500,
                        color: primary
                            ? AppColors.espresso
                            : const Color(0xFF4B5563),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserProfile() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isExpanded ? 18 : 8),
      child: Row(
        mainAxisAlignment: isExpanded
            ? MainAxisAlignment.start
            : MainAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFE0D2),
              border: Border.all(color: AppColors.line),
            ),
            child: ClipOval(
              child: LayoutBuilder(
                builder: (context, c) => Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: -22.5192 * c.maxWidth,
                      top: -2 * c.maxHeight,
                      width: 28.9231 * c.maxWidth,
                      height: 21.6923 * c.maxHeight,
                      child: Image.asset(
                        'assets/figma/imgTotokMichaelAvatar.png',
                        fit: BoxFit.fill,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Local workspace',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'Saved on this device',
                    style: TextStyle(fontSize: 9.5, color: AppColors.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
