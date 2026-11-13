import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(right: BorderSide(color: AppColors.line)),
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

              // Menu section label
              if (isExpanded)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 22, vertical: 6),
                  child: Text(
                    'MENU',
                    style: TextStyle(
                      color: AppColors.mutedLight,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

              // Menu Items
              _buildMenuItem(
                context: context,
                index: 0,
                icon: Icons.grid_view_rounded,
                title: 'Dashboard',
                currentPage: currentPage,
              ),
              _buildMenuItem(
                context: context,
                index: 1,
                icon: Icons.calendar_today_outlined,
                title: 'Calendar',
                currentPage: currentPage,
              ),
              _buildMenuItem(
                context: context,
                index: 2,
                icon: Icons.assignment_outlined,
                title: 'Tasks',
                currentPage: currentPage,
              ),
              _buildMenuItem(
                context: context,
                index: 3,
                icon: Icons.bar_chart_rounded,
                title: 'Analytics',
                currentPage: currentPage,
              ),
              _buildMenuItem(
                context: context,
                index: 4,
                icon: Icons.group_outlined,
                title: 'Team',
                currentPage: currentPage,
              ),

              const Spacer(),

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
                      color: AppColors.mutedLight,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

              _buildGeneralItem(
                icon: Icons.settings_outlined,
                title: 'Settings',
              ),
              _buildGeneralItem(
                icon: Icons.support_outlined,
                title: 'Help',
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
    if (isExpanded) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 12, 16),
        child: Row(
          children: [
            const OrbitFlameLogo(size: 26),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'OrbitFlame',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                  letterSpacing: -0.4,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            InkWell(
              onTap: onToggleExpand,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.line),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.view_sidebar_outlined,
                  size: 16,
                  color: AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            const OrbitFlameLogo(size: 28),
            const SizedBox(height: 4),
            const Text(
              'OrbitFlame',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: onToggleExpand,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.line),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.view_sidebar_outlined,
                  size: 16,
                  color: AppColors.muted,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String title,
    required int currentPage,
  }) {
    final isSelected = currentPage == index;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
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
          height: 42,
          child: Row(
            children: [
              // Active orange pill on the left edge
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.terracotta : Colors.transparent,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.terracotta : const Color(0xFF4B5563),
              ),
              if (isExpanded) ...[
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.ink : const Color(0xFF4B5563),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralItem({
    required IconData icon,
    required String title,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: SizedBox(
        height: 38,
        child: Row(
          children: [
            const SizedBox(width: 18),
            Icon(icon, size: 20, color: const Color(0xFF6B7280)),
            if (isExpanded) ...[
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfile() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isExpanded ? 18 : 12),
      child: Row(
        mainAxisAlignment:
            isExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFE0D2),
              border: Border.all(color: AppColors.line),
            ),
            child: const Center(
              child: Text(
                'TM',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkTerracotta,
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
                    'Totok Michael',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'tmichael20@mail.com',
                    style: TextStyle(
                      fontSize: 9.5,
                      color: AppColors.muted,
                    ),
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
