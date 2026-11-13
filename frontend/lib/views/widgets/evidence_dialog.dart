import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/tag.dart';
import '../../data/models/models.dart';
import '../../data/services/api_client.dart';
import 'source_card.dart';

class EvidenceDialog extends StatelessWidget {
  final Study study;
  final ApiClient api;

  const EvidenceDialog({
    super.key,
    required this.study,
    required this.api,
  });

  static Future<void> show(BuildContext context, Study study, ApiClient api) {
    return showDialog<void>(
      context: context,
      builder: (context) => EvidenceDialog(study: study, api: api),
    );
  }

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(20),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760, maxHeight: 740),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Tag(study.id, color: AppColors.orange),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Close evidence',
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              study.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Source evidence · DOI ${study.doi}',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  Text(study.summary),
                  const SizedBox(height: 20),
                  ...study.evidence.map(
                    (source) => SourceCard(source: source, api: api),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'INTERPRETATION LIMITS',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ...study.limitations.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('• $s'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

