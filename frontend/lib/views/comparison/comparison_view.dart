import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_box.dart';
import '../../core/widgets/panel.dart';
import '../../data/repositories/research_repository.dart';
import '../../data/models/models.dart';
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
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _chooseStudies(context),
                    icon: const Icon(Icons.tune),
                    label: const Text('Choose / replace papers'),
                  ),
                ),
                const SizedBox(height: 12),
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
                    _buildExplainButton(
                      context,
                      selectionState,
                      comparisonState,
                    ),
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

  Future<void> _chooseStudies(BuildContext context) async {
    final initial = context.read<SelectionBloc>().state.studiesList;
    final catalog = context.read<ExplorerBloc>().state.catalog;
    final chosen = {for (final s in initial) s.id: s};
    final result = await showDialog<List<Study>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Compare papers (${chosen.length}/3)'),
          content: SizedBox(
            width: 550,
            height: 350,
            child: ListView(
              children: catalog
                  .map(
                    (s) => CheckboxListTile(
                      title: Text(s.shortName),
                      subtitle: Text(s.title),
                      value: chosen.containsKey(s.id),
                      onChanged: chosen.length >= 3 && !chosen.containsKey(s.id)
                          ? null
                          : (checked) => setDialogState(() {
                              if (checked == true) {
                                chosen[s.id] = s;
                              } else {
                                chosen.remove(s.id);
                              }
                            }),
                    ),
                  )
                  .toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, chosen.values.toList()),
              child: const Text('Apply selection'),
            ),
          ],
        ),
      ),
    );
    if (result != null && context.mounted) {
      context.read<SelectionBloc>().add(SetStudySelection(result));
    }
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
            onPressed: () =>
                context.read<SelectionBloc>().add(ToggleStudySelection(s)),
            label: Text(s.shortName),
            onDeleted: () {
              context.read<SelectionBloc>().add(ToggleStudySelection(s));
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
              ...((comparison['rows'] as List? ?? [])
                      .cast<Map<String, dynamic>>())
                  .map(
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
                          ...((r['values'] as List? ?? [])
                                  .cast<List<dynamic>>())
                              .map(
                                (v) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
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
