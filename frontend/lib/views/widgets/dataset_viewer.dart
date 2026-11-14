import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/url_launcher_utils.dart';
import '../../data/models/models.dart';
import '../../data/services/api_client.dart';
import '../../viewmodels/library/library_cubit.dart';

class DatasetViewer extends StatefulWidget {
  final Evidence source;
  final ApiClient api;
  const DatasetViewer({super.key, required this.source, required this.api});
  @override
  State<DatasetViewer> createState() => _DatasetViewerState();
}

class _DatasetViewerState extends State<DatasetViewer> {
  late Future<Json> _request;
  late int _page;
  static const _pageSize = 20;
  @override
  void initState() {
    super.initState();
    _page = ((widget.source.sourceRow ?? 2) - 2) ~/ _pageSize;
    _request = widget.api.get('/api/datasets/${widget.source.datasetId}');
  }

  void _inspect(Json row, Json dataset) {
    final columns = dataset['column_mapping'] as Json;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Source row ${row['source_row']}'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText('Record: ${row['record_id']}'),
                for (final column in columns.entries)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SelectableText(
                      '${column.value}: ${row[column.key] == '' ? 'Not listed' : row[column.key]}',
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              context.read<LibraryCubit>().highlight(
                Evidence(
                  id: row['record_id'].toString(),
                  title: widget.source.title,
                  url: dataset['source_url'] as String,
                  location: 'Source table · row ${row['source_row']}',
                  text: const JsonEncoder.withIndent('  ').convert(row),
                  datasetId: widget.source.datasetId,
                  sourceRow: row['source_row'] as int,
                ),
              );
              Navigator.pop(context);
            },
            child: const Text('Save this row'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.source.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ),
    body: FutureBuilder<Json>(
      future: _request,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('This dataset could not be loaded.'),
                TextButton(
                  onPressed: () => setState(
                    () => _request = widget.api.get(
                      '/api/datasets/${widget.source.datasetId}',
                    ),
                  ),
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final dataset = snapshot.data!['dataset'] as Json;
        final records = (dataset['records'] as List).cast<Json>();
        final columns = dataset['column_mapping'] as Json;
        final page = _page.clamp(0, (records.length - 1) ~/ _pageSize);
        final start = page * _pageSize;
        final shown = records.skip(start).take(_pageSize);
        final assets = (snapshot.data!['assets'] as List).cast<Json>();
        final visibleAssets = widget.source.assetId == null
            ? assets
            : assets.where((a) => a['id'] == widget.source.assetId).toList();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${dataset['study'].toString().replaceAll('_', '-').toUpperCase()} · ${records.length} source rows',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Original source strings are preserved. Source row numbers include the CSV header; row counts are not independent experiment counts.',
              ),
              for (final note in dataset['notes'] as List)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '• $note',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: page == 0
                        ? null
                        : () => setState(() => _page = page - 1),
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Previous'),
                  ),
                  Text('Rows ${start + 2}–${start + shown.length + 1}'),
                  OutlinedButton.icon(
                    onPressed: start + _pageSize >= records.length
                        ? null
                        : () => setState(() => _page = page + 1),
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('Next'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ScrollConfiguration(
                behavior: ScrollConfiguration.of(
                  context,
                ).copyWith(scrollbars: true),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    dataRowMinHeight: 48,
                    dataRowMaxHeight: 88,
                    columns: [
                      const DataColumn(label: Text('Source row')),
                      for (final label in columns.values)
                        DataColumn(
                          label: SizedBox(
                            width: 170,
                            child: Text(label.toString()),
                          ),
                        ),
                    ],
                    rows: shown
                        .map(
                          (row) => DataRow(
                            selected:
                                row['source_row'] == widget.source.sourceRow,
                            cells: [
                              DataCell(
                                TextButton(
                                  onPressed: () => _inspect(row, dataset),
                                  child: Text(row['source_row'].toString()),
                                ),
                              ),
                              for (final key in columns.keys)
                                DataCell(
                                  SizedBox(
                                    width: 170,
                                    child: Tooltip(
                                      message: row[key].toString(),
                                      child: Text(
                                        row[key] == ''
                                            ? 'Not listed'
                                            : row[key].toString(),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  onTap: () => _inspect(row, dataset),
                                ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              if (visibleAssets.isNotEmpty) ...[
                const SizedBox(height: 24),
                ExpansionTile(
                  initiallyExpanded: widget.source.assetId != null,
                  title: Text(
                    'Original reports and workbooks (${assets.where((a) => a['available'] == true).length}/${assets.length} local)',
                  ),
                  children: [
                    SizedBox(
                      height: 300,
                      child: ListView.builder(
                        itemCount: visibleAssets.length,
                        itemBuilder: (context, i) {
                          final asset = visibleAssets[i];
                          return ListTile(
                            title: Text(
                              asset['file_name'] as String,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${asset['category']} · ${asset['available'] == true ? 'Verified local file' : 'Not downloaded'}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Open original asset',
                              icon: const Icon(Icons.download_outlined),
                              onPressed: () => UrlLauncherUtils.openUri(
                                context,
                                asset['available'] == true
                                    ? widget.api.uri(
                                        '/api/datasets/${widget.source.datasetId}/assets/${asset['id']}',
                                      )
                                    : Uri.parse(asset['url'] as String),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}
