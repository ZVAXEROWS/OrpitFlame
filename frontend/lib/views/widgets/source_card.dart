import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/url_launcher_utils.dart';
import '../../data/models/models.dart';
import '../../data/services/api_client.dart';

class SourceCard extends StatelessWidget {
  final Evidence source;
  final ApiClient api;

  const SourceCard({
    super.key,
    required this.source,
    required this.api,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          source.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 5),
        Text(
          source.location,
          style: const TextStyle(color: AppColors.orange, fontSize: 11),
        ),
        const SizedBox(height: 9),
        Text(
          source.text,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => UrlLauncherUtils.openSource(context, source, api),
          icon: const Icon(Icons.open_in_new, size: 14),
          label: Text(
            source.documentId != null
                ? 'Open original PDF at page ${source.pdfPage}'
                : 'Open NASA source',
            style: const TextStyle(fontSize: 11),
          ),
        ),
      ],
    ),
  );
}

