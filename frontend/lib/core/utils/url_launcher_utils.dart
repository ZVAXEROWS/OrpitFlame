import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodels/library/library_cubit.dart';
import '../../views/widgets/document_viewer.dart';
import '../../views/widgets/dataset_viewer.dart';
import '../../data/models/evidence.dart';
import '../../data/services/api_client.dart';

class UrlLauncherUtils {
  UrlLauncherUtils._();

  static Future<void> openSource(
    BuildContext context,
    Evidence source,
    ApiClient api,
  ) async {
    final library = context.read<LibraryCubit>();
    if (source.datasetId != null) {
      library.record(
        HistoryEntry(
          key:
              'dataset:${source.datasetId}:${source.sourceRow ?? source.assetId ?? "table"}',
          title: source.title,
          kind: 'paper',
          evidence: source,
        ),
      );
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DatasetViewer(source: source, api: api),
        ),
      );
      return;
    }
    if (source.documentId != null) {
      library.record(
        HistoryEntry(
          key: 'document:${source.documentId}',
          title: source.title,
          kind: 'paper',
          evidence: source,
        ),
      );
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider.value(
            value: library,
            child: DocumentViewer(source: source, api: api),
          ),
        ),
      );
      return;
    }
    final launched = await launchUrl(
      api.evidenceUri(source),
      mode: LaunchMode.externalApplication,
    );
    if (launched) {
      library.record(
        HistoryEntry(
          key: 'source:${source.url}',
          title: source.title,
          kind: 'paper',
          evidence: source,
        ),
      );
    }
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open ${source.url}')));
    }
  }

  static Future<void> openUri(BuildContext context, Uri uri) async {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not open $uri')));
    }
  }
}
