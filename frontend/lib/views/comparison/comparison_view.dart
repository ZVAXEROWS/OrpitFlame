import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_box.dart';
import '../../core/widgets/panel.dart';
import '../../data/repositories/research_repository.dart';
import '../../viewmodels/viewmodels.dart';
import '../widgets/explanation_card.dart';

class ComparisonView extends StatelessWidget {
  const ComparisonView({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<ResearchRepository>().apiClient;

    return BlocBuilder<SelectionBloc, SelectionState>(
      builder: (context, selectionState) {
        return BlocBuilder<ComparisonBloc, ComparisonState>(
          builder: (context, comparisonState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPageTitle(
                  'Compare investigations',
                  'Understand differences in research scope before interpreting results.',
                ),
                if (selectionState.count < 2)
                  _buildEmptySelectionPrompt(context)
                else ...[
                  _buildSelectedChips(context, selectionState),
                  const SizedBox(height: 18),
                  if (comparisonState.comparing)
                    const LinearProgressIndicator(),
                  if (comparisonState.comparisonError != null)
                    ErrorBox(
                      message: comparisonState.comparisonError!,
                      onRetry: () => _retryComparison(context, selectionState),
                    ),
                  if (comparisonState.comparison != null) ...[
                    _buildComparisonMatrix(
                      context,
                      selectionState,
                      comparisonState.comparison!,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Scope comparison only. Different measurements and experimental conditions are not pooled.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 22),
                    _buildExplainButton(context, selectionState, comparisonState),
                    const SizedBox(height: 20),
                    if (comparisonState.explanation != null)
                      ExplanationCard(
                        explanation: comparisonState.explanation!,
                        api: api,
                      ),
                  ],
                ],
              ],
            );
          },
        );
      },
    );
  }

  void _retryComparison(BuildContext context, SelectionState selectionState) {
    final topic = context.read<ExplorerBloc>().state.topic;
    context.read<ComparisonBloc>().add(
      CompareStudies(
        investigationIds: selectionState.studyIds,
        researchTopic: topic,
      ),
    );
  }

  Widget _buildPageTitle(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.muted, height: 1.7),
        ),
      ],
    ),
  );

  Widget _buildEmptySelectionPrompt(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.compare_arrows, size: 36, color: AppColors.orange),
        const SizedBox(height: 16),
        const Text('Select two or three studies to begin.'),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            context.read<NavigationCubit>().setPage(0);
          },
          child: const Text('Explore investigations'),
        ),
      ],
    ),
  );

  Widget _buildSelectedChips(
    BuildContext context,
    SelectionState selectionState,
  ) => Wrap(
    spacing: 10,
    runSpacing: 8,
    children: selectionState.studiesList
        .map(
          (s) => InputChip(
            label: Text(s.shortName),
            onDeleted: () {
              context.read<SelectionBloc>().add(ToggleStudySelection(s));
              final updatedIds = List<String>.from(selectionState.studyIds)
                ..remove(s.id);
              if (updatedIds.length >= 2) {
                final topic = context.read<ExplorerBloc>().state.topic;
                context.read<ComparisonBloc>().add(
                  CompareStudies(
                    investigationIds: updatedIds,
                    researchTopic: topic,
                  ),
                );
              }
            },
          ),
        )
        .toList(),
  );

  Widget _buildComparisonMatrix(
    BuildContext context,
    SelectionState selectionState,
    Map<String, dynamic> comparison,
  ) => Panel(
    padding: EdgeInsets.zero,
    child: LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(c.maxWidth, 760),
          child: Column(
            children: [
              Container(
                color: const Color(0xFFF9FAFC),
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      width: 155,
                      child: Text(
                        'RESEARCH ATTRIBUTE',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.muted,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...selectionState.studiesList.map(
                      (s) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.shortName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                s.title,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...((comparison['rows'] as List? ?? []).cast<Map<String, dynamic>>()).map(
                (r) => Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.line)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 155,
                        child: Text(
                          (r['label'] ?? '') as String,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ...((r['values'] as List? ?? []).cast<List<dynamic>>()).map(
                        (v) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              v.join('\n'),
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _buildExplainButton(
    BuildContext context,
    SelectionState selectionState,
    ComparisonState comparisonState,
  ) => FilledButton.icon(
    onPressed: comparisonState.answering
        ? null
        : () {
            final topic = context.read<ExplorerBloc>().state.topic;
            context.read<ComparisonBloc>().add(
              ExplainComparison(
                investigationIds: selectionState.studyIds,
                researchTopic: topic,
              ),
            );
          },
    icon: comparisonState.answering
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.auto_awesome, size: 18),
    label: const Text('Explain this comparison'),
  );
}

