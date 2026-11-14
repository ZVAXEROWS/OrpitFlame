import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_box.dart';
import '../../core/widgets/panel.dart';
import '../../core/widgets/tag.dart';
import '../../data/repositories/research_repository.dart';
import '../../viewmodels/viewmodels.dart';
import '../widgets/explanation_card.dart';
import '../widgets/footer_text.dart';

class AssistantView extends StatefulWidget {
  const AssistantView({super.key});

  @override
  State<AssistantView> createState() => _AssistantViewState();
}

class _AssistantViewState extends State<AssistantView> {
  late final TextEditingController _questionController;
  bool restrictToSelection = true;

  static const List<String> sampleQuestions = [
    'What caused fuel needle contamination in FLEX?',
    'How does airflow affect solid flame extinction?',
    'What is the smoke point in SPICE?',
  ];

  @override
  void initState() {
    super.initState();
    _questionController = TextEditingController();
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _submitQuestion(BuildContext context) {
    final selectionState = context.read<SelectionBloc>().state;
    context.read<AssistantBloc>().add(
      AskQuestion(
        question: _questionController.text,
        investigationIds: restrictToSelection ? selectionState.studyIds : [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = context.read<ResearchRepository>().apiClient;

    return BlocBuilder<SelectionBloc, SelectionState>(
      builder: (context, selectionState) {
        return BlocBuilder<AssistantBloc, AssistantState>(
          builder: (context, assistantState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPageTitle(
                  'Ask the evidence.',
                  'Search NASA report passages and inspect the pages behind an answer.',
                ),
                _buildSearchPanel(context, selectionState, assistantState),
                const SizedBox(height: 20),
                if (assistantState.answerError != null)
                  ErrorBox(
                    message: assistantState.answerError!,
                    onRetry: () => _submitQuestion(context),
                  ),
                if (assistantState.answer != null)
                  ExplanationCard(
                    explanation: assistantState.answer!,
                    api: api,
                  ),
                const SizedBox(height: 24),
                const FooterText(),
              ],
            );
          },
        );
      },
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

  Widget _buildSearchPanel(
    BuildContext context,
    SelectionState selectionState,
    AssistantState assistantState,
  ) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Tag('DOCUMENT-GROUNDED RESEARCH', color: AppColors.teal),
        const SizedBox(height: 18),
        TextField(
          controller: _questionController,
          minLines: 2,
          maxLines: 4,
          maxLength: 1000,
          decoration: const InputDecoration(
            hintText:
                'For example: What limitations affected FLEX droplet measurements?',
          ),
          onSubmitted: (_) {
            if (!assistantState.answering) _submitQuestion(context);
          },
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: sampleQuestions
              .map(
                (q) => ActionChip(
                  label: Text(q, style: const TextStyle(fontSize: 11)),
                  onPressed: () {
                    _questionController.text = q;
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 20),
        Text(
          (!restrictToSelection || selectionState.selectedStudies.isEmpty)
              ? 'Searching indexed reports and source tables · English questions'
              : 'Restricted to selected studies: ${selectionState.studiesList.map((s) => s.shortName).join(', ')}',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        if (selectionState.selectedStudies.isNotEmpty)
          TextButton(
            onPressed: () {
              setState(() => restrictToSelection = !restrictToSelection);
              context.read<AssistantBloc>().add(const ClearAnswer());
            },
            child: Text(
              restrictToSelection
                  ? 'Search all reports instead'
                  : 'Search selected papers instead',
            ),
          ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: assistantState.answering
              ? null
              : () => _submitQuestion(context),
          icon: assistantState.answering
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.manage_search, size: 20),
          label: Text(
            assistantState.answering
                ? 'Retrieving evidence…'
                : 'Search and explain',
          ),
        ),
      ],
    ),
  );
}
