import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import '../viewmodels/library/library_cubit.dart';
import '../core/theme/app_colors.dart';
import '../viewmodels/viewmodels.dart';
import 'assistant/assistant_view.dart';
import 'comparison/comparison_view.dart';
import 'explorer/explorer_view.dart';
import 'flex/flex_view.dart';
import 'source_library/source_library_view.dart';
import 'safety/safety_insights_view.dart';
import 'widgets/selection_bar.dart';
import 'widgets/sidebar.dart';
import 'widgets/workspace_header.dart';

class WorkspacePage extends StatefulWidget {
  const WorkspacePage({super.key});

  @override
  State<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<WorkspacePage> {
  late final ScrollController _scrollController;
  bool _isSidebarExpanded = true;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _onUserScroll(UserScrollNotification notification) {
    if (notification.depth != 0 || context.read<NavigationCubit>().state != 0) {
      return false;
    }
    final direction = notification.direction;
    if (direction == ScrollDirection.reverse && !_isScrolled) {
      setState(() => _isScrolled = true);
    }
    if (direction == ScrollDirection.forward && _isScrolled) {
      setState(() => _isScrolled = false);
    }
    return false;
  }

  void _scrollToTop() {
    setState(() {
      _isScrolled = false;
    });
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _toggleSidebarExpanded() {
    setState(() {
      _isSidebarExpanded = !_isSidebarExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ExplorerBloc, ExplorerState>(
          listenWhen: (a, b) => a.searchQuery != b.searchQuery,
          listener: (context, state) {
            if (state.searchQuery.trim().isNotEmpty) {
              setState(() => _isScrolled = true);
              context.read<LibraryCubit>().search(state.searchQuery);
            }
          },
        ),
        BlocListener<SelectionBloc, SelectionState>(
          listenWhen: (a, b) => a.studyIds.join('|') != b.studyIds.join('|'),
          listener: (context, state) {
            context.read<ComparisonBloc>().add(const ResetComparison());
            context.read<AssistantBloc>().add(const ClearAnswer());
            if (context.read<NavigationCubit>().state == 1 &&
                state.count >= 2) {
              context.read<ComparisonBloc>().add(
                CompareStudies(
                  investigationIds: state.studyIds,
                  researchTopic: context.read<ExplorerBloc>().state.topic,
                ),
              );
            }
          },
        ),
      ],
      child: BlocListener<SelectionBloc, SelectionState>(
        listenWhen: (previous, current) => current.noticeMessage != null,
        listener: (context, state) {
          if (state.noticeMessage != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.noticeMessage!)));
            context.read<SelectionBloc>().add(const ClearNoticeMessage());
          }
        },
        child: BlocBuilder<NavigationCubit, int>(
          builder: (context, currentPage) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 1000;
                final sidebarVisible = wide;

                return Scaffold(
                  backgroundColor: Colors.white,
                  drawer: wide
                      ? null
                      : Drawer(
                          backgroundColor: Colors.white,
                          child: Sidebar(
                            isExpanded: true,
                            onToggleExpand: () => Navigator.maybePop(context),
                          ),
                        ),
                  body: Row(
                    children: [
                      // Left Sidebar: Animated width and slide from the left
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.easeInOutCubic,
                        width: sidebarVisible
                            ? (_isSidebarExpanded ? 230 : 76)
                            : 0,
                        child: AnimatedSlide(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeInOutCubic,
                          offset: sidebarVisible
                              ? Offset.zero
                              : const Offset(-1.2, 0),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const NeverScrollableScrollPhysics(),
                            child: SizedBox(
                              width: _isSidebarExpanded ? 230 : 76,
                              child: Sidebar(
                                isExpanded: _isSidebarExpanded,
                                onToggleExpand: _toggleSidebarExpanded,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Main Content Area
                      Expanded(
                        child: Column(
                          children: [
                            // Workspace Top Header
                            if (!wide)
                              WorkspaceHeader(
                                isWide: wide,
                                pageIndex: currentPage,
                              ),

                            // Scrollable Workspace Content
                            Expanded(
                              child: SelectionArea(
                                child:
                                    NotificationListener<
                                      UserScrollNotification
                                    >(
                                      onNotification: _onUserScroll,
                                      child: SingleChildScrollView(
                                        key: const Key("workspace-scroll"),
                                        controller: _scrollController,
                                        padding: EdgeInsets.all(wide ? 28 : 16),
                                        child: Center(
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: 1300,
                                            ),
                                            child: switch (currentPage) {
                                              0 => ExplorerView(
                                                isScrolled: _isScrolled,
                                              ),
                                              1 => const ComparisonView(),
                                              2 => const AssistantView(),
                                              3 => const SourceLibraryView(),
                                              4 => const FlexView(),
                                              _ => const SafetyInsightsView(),
                                            },
                                          ),
                                        ),
                                      ),
                                    ),
                              ),
                            ),

                            // Selection Bar for Compare
                            if (currentPage == 0) const SelectionBar(),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Floating quick scroll-to-top button when scrolled
                  floatingActionButton: currentPage == 0 && _isScrolled
                      ? FloatingActionButton.small(
                          onPressed: _scrollToTop,
                          backgroundColor: AppColors.terracotta,
                          foregroundColor: Colors.white,
                          tooltip: 'Reset scroll to top',
                          child: const Icon(Icons.arrow_upward, size: 18),
                        )
                      : null,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
