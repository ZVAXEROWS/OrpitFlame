import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/research_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_box.dart';
import '../../core/widgets/design_icon.dart';
import '../../viewmodels/viewmodels.dart';
import 'widgets/latest_seen_papers_panel.dart';
import 'widgets/study_card.dart';
import 'widgets/top_hero_section.dart';
import 'widgets/research_topic_tabs.dart';

class ExplorerView extends StatefulWidget {
  final bool isScrolled;

  const ExplorerView({super.key, this.isScrolled = false});

  @override
  State<ExplorerView> createState() => _ExplorerViewState();
}

class _ExplorerViewState extends State<ExplorerView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _overviewController;
  late final Animation<double> _overview;
  late final TextEditingController _searchController;
  late String _lastStateQuery;

  @override
  void initState() {
    super.initState();
    _overviewController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      value: widget.isScrolled ? 0 : 1,
    );
    _overview = CurvedAnimation(
      parent: _overviewController,
      curve: Curves.easeInOutCubic,
    );
    final initialQuery = context.read<ExplorerBloc>().state.searchQuery;
    _searchController = TextEditingController(text: initialQuery);
    _lastStateQuery = initialQuery;
  }

  @override
  void didUpdateWidget(covariant ExplorerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isScrolled != widget.isScrolled) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _overviewController.value = widget.isScrolled ? 0 : 1;
      } else if (widget.isScrolled) {
        _overviewController.reverse();
      } else {
        _overviewController.forward();
      }
    }
  }

  @override
  void dispose() {
    _overviewController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // Submit complete questions; clearing the field restores the unfiltered catalog.
    if (query.isEmpty &&
        context.read<ExplorerBloc>().state.searchQuery.isNotEmpty) {
      context.read<ExplorerBloc>().add(const ChangeSearchQuery(''));
    }
  }

  void _submitSearch() {
    context.read<ExplorerBloc>().add(
      ChangeSearchQuery(_searchController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExplorerBloc, ExplorerState>(
      builder: (context, explorerState) {
        if (_lastStateQuery != explorerState.searchQuery) {
          _lastStateQuery = explorerState.searchQuery;
          _searchController.value = TextEditingValue(
            text: explorerState.searchQuery,
            selection: TextSelection.collapsed(
              offset: explorerState.searchQuery.length,
            ),
          );
        }
        return BlocBuilder<SelectionBloc, SelectionState>(
          builder: (context, selectionState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedBuilder(
                  animation: _overview,
                  child: const Column(
                    children: [TopHeroSection(), SizedBox(height: 24)],
                  ),
                  builder: (context, child) {
                    if (_overview.value == 0) return const SizedBox.shrink();
                    return IgnorePointer(
                      ignoring: widget.isScrolled,
                      child: ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: _overview.value,
                          child: FractionalTranslation(
                            key: const Key('overview-slide'),
                            translation: Offset(0, _overview.value - 1),
                            child: child,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 900;
                    return AnimatedBuilder(
                      animation: _overview,
                      builder: (context, _) => ClipRect(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF7F7F7),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildCategoryTabs(
                                      context,
                                      explorerState.topic,
                                    ),
                                    const SizedBox(height: 24),
                                    _buildSearchRow(
                                      context,
                                      explorerState,
                                      selectionState,
                                    ),
                                    const SizedBox(height: 30),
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
                                        explorerState.error == null)
                                      explorerState.studies.isEmpty
                                          ? _buildEmptyState(
                                              context,
                                              explorerState.topic,
                                            )
                                          : _buildContentGrid(
                                              context,
                                              explorerState,
                                            ),
                                  ],
                                ),
                              ),
                            ),
                            if (wide && _overview.value > 0)
                              SizedBox(
                                key: const Key('history-reveal'),
                                height: 628,
                                width: 286 * _overview.value,
                                child: OverflowBox(
                                  alignment: Alignment.topLeft,
                                  minWidth: 286,
                                  maxWidth: 286,
                                  child: IgnorePointer(
                                    ignoring: widget.isScrolled,
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 20),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF7F7F7),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: const SizedBox(
                                          height: 600,
                                          child: LatestSeenPapersPanel(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCategoryTabs(BuildContext context, String currentTopic) =>
      ResearchTopicTabs(currentTopic: currentTopic);

  Widget _buildSearchRow(
    BuildContext context,
    ExplorerState state,
    SelectionState selectionState,
  ) {
    final badgeCount = selectionState.count;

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
                IconButton(
                  tooltip: 'Search research',
                  onPressed: _submitSearch,
                  constraints: const BoxConstraints.tightFor(
                    width: 30,
                    height: 30,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const DesignIcon('imgGroup9', size: 21),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(fontSize: 12),
                    decoration: const InputDecoration(
                      hintText: 'Ask a research question or search papers…',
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
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _submitSearch(),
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
                    PopupMenuItem(
                      value: 'droplet',
                      child: Text('Liquid droplets'),
                    ),
                    PopupMenuItem(value: 'gas_jet', child: Text('Gas flames')),
                    PopupMenuItem(
                      value: 'heated_materials',
                      child: Text('Overheated materials'),
                    ),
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
        final columnWidth = constraints.maxWidth > 650
            ? (constraints.maxWidth - 16) / 2
            : constraints.maxWidth;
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
          topic == 'detection' &&
                  !context.read<ExplorerBloc>().state.catalog.any(
                    (s) => s.researchTopics.contains('detection'),
                  )
              ? 'A research gap, not a guessed answer.'
              : 'No studies match these filters.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          topic == 'detection' &&
                  !context.read<ExplorerBloc>().state.catalog.any(
                    (s) => s.researchTopics.contains('detection'),
                  )
              ? 'This catalog does not yet include a detector-performance study. SPICE studies smoke formation, which is a different question.'
              : 'Try a broader term or clear a fuel-family filter. Unknown coverage is shown explicitly.',
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
      ],
    ),
  );
}
