import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/research_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_box.dart';
import '../../core/widgets/panel.dart';
import '../../data/models/models.dart';
import '../../data/repositories/research_repository.dart';
import '../../viewmodels/viewmodels.dart';
import '../widgets/evidence_dialog.dart';
import '../widgets/explanation_card.dart';

class SafetyInsightsView extends StatefulWidget {
  const SafetyInsightsView({super.key});
  @override
  State<SafetyInsightsView> createState() => _SafetyInsightsViewState();
}

class _SafetyInsightsViewState extends State<SafetyInsightsView> {
  String _topic = 'material_flammability';
  Explanation? _answer;
  String? _error;
  bool _loading = false;
  int _request = 0;

  Future<void> _summarize(List<Study> studies) async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      _answer = null;
    });
    try {
      final answer = await context.read<ResearchRepository>().askQuestion(
        question:
            'Summarize the reported findings relevant to ${researchTopics[_topic]} in these investigations. Explain the experimental conditions and limitations. Distinguish observations from implications. Do not infer safe operating thresholds, real-world fire risk scores or detector performance.',
        investigationIds: studies.map((s) => s.id).toList(),
      );
      if (mounted && request == _request) {
        setState(() {
          _answer = answer;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted && request == _request) {
        setState(() {
          _loading = false;
          _error =
              'The evidence summary could not be loaded. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ExplorerBloc, ExplorerState>(
    builder: (context, state) {
      final studies = state.catalog
          .where((s) => s.researchTopics.contains(_topic))
          .toList();
      final api = context.read<ResearchRepository>().apiClient;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Safety Insights',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore combustion evidence, the conditions it describes, and the questions still unanswered.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: researchTopics.entries
                .where((t) => t.key != 'all')
                .map(
                  (t) => ChoiceChip(
                    label: Text(t.value),
                    selected: _topic == t.key,
                    onSelected: (_) => setState(() {
                      _topic = t.key;
                      _request++;
                      _answer = null;
                      _error = null;
                      _loading = false;
                    }),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          if (state.loading && state.catalog.isEmpty)
            const LinearProgressIndicator(),
          if (state.error != null && state.catalog.isEmpty)
            ErrorBox(
              message: state.error!,
              onRetry: () =>
                  context.read<ExplorerBloc>().add(const LoadInvestigations()),
            ),
          if (!state.loading && studies.isEmpty)
            const Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.search_off, color: AppColors.terracotta),
                  SizedBox(height: 12),
                  Text(
                    'Detector-performance evidence is missing',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'The current catalog has no detector-performance investigation. SPICE describes smoke formation; it does not establish detection thresholds, sensitivity or response time. Add detection studies to answer those questions.',
                  ),
                ],
              ),
            ),
          for (final study in studies)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          study.shortName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          familyLabel(study.fuelFamily),
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(study.summary),
                    const SizedBox(height: 14),
                    const Text(
                      'What the study measures',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(study.measurementTypes.join(' · ')),
                    if (study.limitations.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Limits of interpretation',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      for (final limit in study.limitations)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            '• $limit',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ),
                    ],
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () => EvidenceDialog.show(context, study, api),
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('Inspect supporting sources'),
                    ),
                  ],
                ),
              ),
            ),
          if (studies.isNotEmpty) ...[
            FilledButton.icon(
              onPressed: _loading ? null : () => _summarize(studies),
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: Text(
                _loading ? 'Reading the evidence…' : 'Summarize this evidence',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Summaries stay within the cited experiments; study relevance is not a fire-risk rating.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: LinearProgressIndicator(),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ErrorBox(
                message: _error!,
                onRetry: () => _summarize(studies),
              ),
            ),
          if (_answer != null)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ExplanationCard(explanation: _answer!, api: api),
            ),
          const SizedBox(height: 24),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Explore the measurements',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Inspect the reviewed FLEX table records and their source locations.',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<FlexBloc>().add(const LoadFlexExperiments());
                    context.read<NavigationCubit>().setPage(4);
                  },
                  icon: const Icon(Icons.table_chart_outlined, size: 18),
                  label: const Text('Open FLEX data'),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
