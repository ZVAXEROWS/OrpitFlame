import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/url_launcher_utils.dart';
import '../../core/widgets/error_box.dart';
import '../../core/widgets/panel.dart';
import '../../data/models/models.dart';
import '../../data/repositories/research_repository.dart';
import '../../viewmodels/viewmodels.dart';
import '../widgets/evidence_dialog.dart';
import '../widgets/footer_text.dart';

class SourceLibraryView extends StatelessWidget {
  const SourceLibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<ResearchRepository>().apiClient;

    return BlocBuilder<SourceLibraryBloc, SourceLibraryState>(
      builder: (context, libraryState) {
        return BlocBuilder<ExplorerBloc, ExplorerState>(
          builder: (context, explorerState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPageTitle(
                  'A source behind every insight.',
                  'Original reports, traceable pages, and clearly stated data availability.',
                ),
                ...libraryState.documents.map(
                  (doc) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Panel(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_outlined,
                            color: AppColors.orange,
                            size: 34,
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  doc.investigationIds.isEmpty ? 'General research context' : doc.investigationIds.join(' · '),
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Open original PDF',
                            onPressed: () => UrlLauncherUtils.openSource(
                              context,
                              Evidence(
                                id: doc.id,
                                title: doc.title,
                                url: doc.sourceUrl,
                                text: '',
                                location: 'Original PDF',
                                documentId: doc.id,
                                pdfPage: 1,
                              ),
                              api,
                            ),
                            icon: const Icon(
                              Icons.open_in_new,
                              color: AppColors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (libraryState.documents.isEmpty && !libraryState.loading)
                  ErrorBox(
                    message:
                        libraryState.error ??
                        'Report library is not available yet.',
                    onRetry: () => context.read<SourceLibraryBloc>().add(
                      const LoadDocuments(),
                    ),
                  ),
                const SizedBox(height: 16),
                ...explorerState.catalog.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                s.shortName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () =>
                                    EvidenceDialog.show(context, s, api),
                                child: const Text('View provenance'),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: () => UrlLauncherUtils.openSource(
                              context,
                              Evidence(
                                id: 'dataset:${s.id}',
                                title: '${s.shortName} source table',
                                url: s.evidence.first.url,
                                location: 'Source table',
                                text: '',
                                datasetId: s.id,
                              ),
                              api,
                            ),
                            icon: const Icon(
                              Icons.table_chart_outlined,
                              size: 18,
                            ),
                            label: const Text('Browse source table'),
                          ),
                          Text(
                            'DOI ${s.doi}',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (s.limitations.isNotEmpty)
                            Text(
                              s.limitations.first,
                              style: const TextStyle(fontSize: 13),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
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
}
