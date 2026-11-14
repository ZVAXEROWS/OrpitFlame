import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/url_launcher_utils.dart';
import '../../core/widgets/panel.dart';
import '../../data/models/models.dart';
import '../../data/services/api_client.dart';
import 'source_card.dart';

class ExplanationCard extends StatelessWidget {
  final Explanation explanation;
  final ApiClient api;

  const ExplanationCard({
    super.key,
    required this.explanation,
    required this.api,
  });

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.auto_awesome_outlined,
              color: AppColors.orange,
              size: 21,
            ),
            const SizedBox(width: 10),
            Text(
              explanation.mode == 'ai_rag'
                  ? 'Evidence-grounded explanation'
                  : explanation.mode == 'retrieved'
                  ? 'Retrieved source excerpts'
                  : explanation.mode == 'insufficient_evidence'
                  ? 'More evidence is needed'
                  : 'Curated research summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
            'AI runs on a free plan. Request limits or temporary delays may apply; source documents remain available.',
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            explanation.status,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ),
        ...explanation.sections.map(
          (section) => Padding(
            padding: const EdgeInsets.only(top: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.heading,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  section.text,
                  style: const TextStyle(height: 1.8, fontSize: 13),
                ),
                ...section.figureIds.map((id) {
                  final figures = explanation.sources
                      .expand((s) => s.figures)
                      .where((f) => f['id'] == id);
                  if (figures.isEmpty) return const SizedBox.shrink();
                  final figure = figures.first;
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.network(
                          api.uri('/api/figures/$id/image').toString(),
                          height: 260,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              const Text('Figure preview unavailable'),
                        ),
                        Text(
                          '${figure['caption']} · PDF p${figure['pdfPage']}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        TextButton(
                          onPressed: () => UrlLauncherUtils.openSource(
                            context,
                            Evidence(
                              id: id,
                              title: figure['caption'],
                              url: explanation.sources
                                  .firstWhere(
                                    (s) => s.documentId == figure['documentId'],
                                  )
                                  .url,
                              location: 'PDF page ${figure['pdfPage']}',
                              text: figure['caption'],
                              documentId: figure['documentId'],
                              pdfPage: figure['pdfPage'],
                              regions: [figure['region'] as Json],
                            ),
                            api,
                          ),
                          child: const Text('Open original figure page'),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: section.evidenceIds
                      .where((id) => explanation.sources.any((s) => s.id == id))
                      .map((id) {
                        final source = explanation.sources.firstWhere(
                          (s) => s.id == id,
                        );
                        return ActionChip(
                          avatar: const Icon(
                            Icons.open_in_new,
                            size: 13,
                            color: AppColors.orange,
                          ),
                          label: Text(
                            source.documentId != null
                                ? '${source.documentId!.toUpperCase()} · p${source.pdfPage}'
                                : source.id,
                            style: const TextStyle(fontSize: 10),
                          ),
                          onPressed: () =>
                              UrlLauncherUtils.openSource(context, source, api),
                        );
                      })
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        if (explanation.sources.isNotEmpty) ...[
          const SizedBox(height: 22),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'Inspect evidence (${explanation.sources.length})',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            children: explanation.sources
                .map((source) => SourceCard(source: source, api: api))
                .toList(),
          ),
        ],
      ],
    ),
  );
}
