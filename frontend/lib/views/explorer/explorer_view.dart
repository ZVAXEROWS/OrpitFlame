import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/research_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_box.dart';
import '../../viewmodels/viewmodels.dart';
import 'widgets/latest_seen_papers_panel.dart';
import 'widgets/study_card.dart';
import 'widgets/top_hero_section.dart';

class ExplorerView extends StatefulWidget {
  final bool isScrolled;

  const ExplorerView({super.key, this.isScrolled = false});

  @override
  State<ExplorerView> createState() => _ExplorerViewState();
}

class _ExplorerViewState extends State<ExplorerView> {
  late final TextEditingController _searchController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<ExplorerBloc>().state.searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<ExplorerBloc>().add(ChangeSearchQuery(query));
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExplorerBloc, ExplorerState>(
      builder: (context, explorerState) {
        return BlocBuilder<SelectionBloc, SelectionState>(
          builder: (context, selectionState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top section (disappears to the top when scrolled)
                AnimatedSize(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeInOutCubic,
                  child: widget.isScrolled
                      ? const SizedBox.shrink()
                      : AnimatedSlide(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeInOutCubic,
                          offset: widget.isScrolled
                              ? const Offset(0, -1)
                              : Offset.zero,
                          child: const Column(
                            children: [
                              TopHeroSection(),
                              SizedBox(height: 24),
                            ],
                          ),
                        ),
                ),

                // Category Tabs with indicator track
                _buildCategoryTabs(context, explorerState.topic),
                const SizedBox(height: 14),

                // Search Bar row with Fuel family and orange badge
                _buildSearchRow(context, explorerState, selectionState),
                const SizedBox(height: 20),

                // Main studies grid with optional right side panel
                if (explorerState.loading)
                  const LinearProgressIndicator(
                    minHeight: 2,
                    color: AppColors.terracotta,
                  ),
                if (explorerState.error != null)
                  ErrorBox(
                    message: explorerState.error!,
                    onRetry: () => context
                        .read<ExplorerBloc>()
                        .add(const LoadInvestigations()),
                  ),

                if (!explorerState.loading &&
                    explorerState.error == null &&
                    explorerState.studies.isEmpty)
                  _buildEmptyState(context, explorerState.topic),

                if (!explorerState.loading &&
                    explorerState.error == null &&
                    explorerState.studies.isNotEmpty)
                  _buildContentGrid(context, explorerState),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCategoryTabs(BuildContext context, String currentTopic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: researchTopics.entries.map((t) {
              final isSelected = currentTopic == t.key;
              final label = t.key == 'all' ? 'All researches' : t.value;

              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  onTap: () {
                    context.read<ExplorerBloc>().add(ChangeTopic(t.key));
                    context.read<ComparisonBloc>().add(const ResetComparison());
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.terracotta : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.terracotta
                            : AppColors.line,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.ink,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        // Subtle track line with indicator
        Container(
          height: 3,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(2),
          ),
          alignment: Alignment.centerLeft,
          child: Container(
            width: 110,
            decoration: BoxDecoration(
              color: AppColors.terracotta,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchRow(
    BuildContext context,
    ExplorerState state,
    SelectionState selectionState,
  ) {
    final badgeCount = selectionState.count > 0
        ? selectionState.count
        : (state.studies.isNotEmpty ? state.studies.length : 3);

    return Row(
      children: [
        // Search Input
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  size: 18,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      hintText: 'Search fuel, material, or investigation...',
                      hintStyle: TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 12,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                      isDense: true,
                    ),
                    onChanged: _onSearchChanged,
                    onSubmitted: (val) {
                      _debounce?.cancel();
                      context.read<ExplorerBloc>().add(ChangeSearchQuery(val));
                    },
                  ),
                ),
                // Fuel family pill inside/beside search
                PopupMenuButton<String>(
                  initialValue: state.fuelFamily,
                  tooltip: 'Filter by fuel family',
                  onSelected: (val) {
                    context.read<ExplorerBloc>().add(ChangeFuelFamily(val));
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: '', child: Text('All fuels')),
                    PopupMenuItem(value: 'solid', child: Text('Solid fuel')),
                    PopupMenuItem(value: 'droplet', child: Text('Liquid droplets')),
                    PopupMenuItem(value: 'gas_jet', child: Text('Gas flames')),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F2F4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.fuelFamily.isEmpty
                              ? 'Fuel family'
                              : familyLabel(state.fuelFamily),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF4B5563),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_drop_down,
                          size: 16,
                          color: Color(0xFF4B5563),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),

        // Orange Circular Badge (3)
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: Color(0xFFFFEEE6),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$badgeCount',
              style: const TextStyle(
                color: AppColors.terracotta,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentGrid(BuildContext context, ExplorerState explorerState) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final showRightPanel = !widget.isScrolled && wide;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Center Studies Grid
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) {
                  final columnWidth = c.maxWidth > 650
                      ? (c.maxWidth - 16) / 2
                      : c.maxWidth;

                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: explorerState.studies
                        .map(
                          (r) => SizedBox(
                            width: columnWidth,
                            child: StudyCard(ranked: r),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ),

            // Right side panel (Latest Seen Papers) - slides right when scrolled
            AnimatedSize(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOutCubic,
              child: showRightPanel
                  ? Row(
                      children: [
                        const SizedBox(width: 18),
                        AnimatedSlide(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeInOutCubic,
                          offset: widget.isScrolled
                              ? const Offset(1.2, 0)
                              : Offset.zero,
                          child: const SizedBox(
                            height: 600,
                            child: LatestSeenPapersPanel(),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String topic) => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.travel_explore, color: AppColors.muted, size: 32),
        const SizedBox(height: 12),
        Text(
          topic == 'detection'
              ? 'A research gap, not a guessed answer.'
              : 'No studies match these filters.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          topic == 'detection'
              ? 'This catalog does not yet include a detector-performance study. SPICE studies smoke formation, which is a different question.'
              : 'Try a broader term or clear a fuel-family filter. Unknown coverage is shown explicitly.',
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      ],
    ),
  );
}
