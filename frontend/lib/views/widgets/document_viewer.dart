import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/models.dart';
import '../../data/services/api_client.dart';
import '../../viewmodels/library/library_cubit.dart';
import '../../core/theme/app_colors.dart';

class DocumentViewer extends StatefulWidget {
  final Evidence source;
  final ApiClient api;
  const DocumentViewer({super.key, required this.source, required this.api});
  @override
  State<DocumentViewer> createState() => _DocumentViewerState();
}

class _DocumentViewerState extends State<DocumentViewer> {
  late int page;
  Json? data;
  String? error;
  bool loading = true;
  int version = 0;
  String selected = '';
  Json? selectedBlock;
  int selectedStart = 0, selectedEnd = 0;
  final pageScroll = ScrollController();
  bool anchored = false;
  @override
  void initState() {
    super.initState();
    page = widget.source.pdfPage ?? 1;
    load();
  }

  @override
  void dispose() {
    pageScroll.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final v = ++version;
    anchored = false;
    setState(() {
      loading = true;
      error = null;
      data = null;
      selected = '';
      selectedBlock = null;
    });
    try {
      final d = await widget.api.get(
        '/api/documents/${widget.source.documentId}/pages/$page',
      );
      if (mounted && v == version) {
        setState(() {
          data = d;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted && v == version) {
        setState(() {
          error = '$e';
          loading = false;
        });
      }
    }
  }

  void save({bool fullPage = false}) {
    final text = fullPage
        ? (data?['blocks'] as List? ?? []).map((b) => b['text']).join('\n')
        : selected;
    if (text.trim().isEmpty) return;
    final block = selectedBlock;
    final words = (block?['words'] as List? ?? []).cast<Json>().where(
      (w) =>
          (w['end'] as int) > selectedStart &&
          (w['start'] as int) < selectedEnd,
    );
    final lines = <Object?, List<Json>>{};
    for (final word in words) {
      lines.putIfAbsent(word['line'], () => []).add(word);
    }
    final exactRegions = lines.values.map((ws) {
      final x = ws
              .map((w) => (w['x'] as num).toDouble())
              .reduce((a, b) => a < b ? a : b),
          y = ws
              .map((w) => (w['y'] as num).toDouble())
              .reduce((a, b) => a < b ? a : b);
      final right = ws
              .map((w) => (w['x'] as num).toDouble() + (w['width'] as num))
              .reduce((a, b) => a > b ? a : b),
          bottom = ws
              .map((w) => (w['y'] as num).toDouble() + (w['height'] as num))
              .reduce((a, b) => a > b ? a : b);
      return <String, dynamic>{
        'x': x,
        'y': y,
        'width': right - x,
        'height': bottom - y,
      };
    }).toList();
    final evidence = Evidence(
      id: '${widget.source.documentId}:p$page:${fullPage ? 'page' : block?['id'] ?? 'selection'}',
      title: widget.source.title,
      url: widget.source.url,
      location: 'PDF page $page',
      text: text,
      documentId: widget.source.documentId,
      pdfPage: page,
      regions: fullPage
          ? [
              {
                'x': 0,
                'y': 0,
                'width': data!['width'],
                'height': data!['height'],
              },
            ]
          : block == null
          ? widget.source.regions
          : exactRegions,
    );
    context.read<LibraryCubit>().highlight(evidence);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Highlight saved on this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocks = (data?['blocks'] as List? ?? []).cast<Json>();
    final sourceRegions = page == widget.source.pdfPage
        ? widget.source.regions
        : <Json>[];
    final regions = selectedBlock == null ? sourceRegions : [selectedBlock!];
    final width = (data?['width'] as num? ?? 612).toDouble(),
        height = (data?['height'] as num? ?? 792).toDouble();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.source.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: "Open original PDF",
            onPressed: () => launchUrl(
              widget.api.evidenceUri(widget.source),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new),
          ),
          IconButton(
            tooltip: 'Previous page',
            onPressed: page > 1 && !loading
                ? () {
                    page--;
                    load();
                  }
                : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Center(
            child: Text(
              'Page $page${data == null ? '' : ' / ${data!['pageCount']}'}',
            ),
          ),
          IconButton(
            tooltip: 'Next page',
            onPressed:
                !loading && data != null && page < (data!['pageCount'] as int)
                ? () {
                    page++;
                    load();
                  }
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  TextButton(onPressed: load, child: const Text('Retry')),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, c) {
                final image = InteractiveViewer(
                  minScale: .5,
                  maxScale: 5,
                  child: AspectRatio(
                    aspectRatio: width / height,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.network(
                            widget.api
                                .uri(
                                  '/api/documents/${widget.source.documentId}/pages/$page/image',
                                )
                                .toString(),
                            fit: BoxFit.fill,
                            errorBuilder: (_, _, _) => const Center(
                              child: Text('Page image unavailable'),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _RegionsPainter(regions, width, height),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
                final text = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: selected.trim().isEmpty
                              ? null
                              : () => save(),
                          icon: const Icon(Icons.bookmark_add_outlined),
                          label: const Text('Save selected text'),
                        ),
                        TextButton(
                          onPressed: () => save(fullPage: true),
                          child: const Text('Highlight this page'),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        'Select text to save an exact highlight. Tap a passage to locate it on the page.',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ),
                    ...blocks.map(
                      (b) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: selectedBlock?['id'] == b['id']
                                ? const Color(0xFFFFE5B4)
                                : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextButton(
                                onPressed: () => setState(() {
                                  selectedBlock = b;
                                  anchored = false;
                                  selected = b['text'];
                                  selectedStart = 0;
                                  selectedEnd = selected.length;
                                }),
                                child: const Text('Locate / select passage'),
                              ),
                              SelectableText(
                                b['text'],
                                onSelectionChanged: (selection, cause) {
                                  if (selection.isValid &&
                                      !selection.isCollapsed) {
                                    setState(() {
                                      selectedBlock = b;
                                      anchored = false;
                                      selectedStart = selection.start;
                                      selectedEnd = selection.end;
                                      selected = (b['text'] as String)
                                          .substring(
                                            selection.start,
                                            selection.end,
                                          );
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
                if (!anchored && regions.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && pageScroll.hasClients) {
                      final target =
                          ((regions.first['y'] as num).toDouble() /
                                      width *
                                      (c.maxWidth > 850
                                          ? c.maxWidth * .6
                                          : c.maxWidth - 32) -
                                  80)
                              .clamp(0.0, pageScroll.position.maxScrollExtent);
                      anchored = true;
                      pageScroll.jumpTo(target);
                    }
                  });
                }
                return c.maxWidth > 850
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: SingleChildScrollView(
                              controller: pageScroll,
                              child: image,
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(20),
                              child: text,
                            ),
                          ),
                        ],
                      )
                    : ListView(
                        controller: pageScroll,
                        padding: const EdgeInsets.all(16),
                        children: [image, const SizedBox(height: 16), text],
                      );
              },
            ),
    );
  }
}

class _RegionsPainter extends CustomPainter {
  final List<Json> regions;
  final double w, h;
  _RegionsPainter(this.regions, this.w, this.h);
  @override
  void paint(Canvas canvas, Size size) {
    for (final r in regions) {
      final rect = Rect.fromLTWH(
        (r['x'] as num).toDouble() / w * size.width,
        (r['y'] as num).toDouble() / h * size.height,
        (r['width'] as num).toDouble() / w * size.width,
        (r['height'] as num).toDouble() / h * size.height,
      );
      canvas.drawRect(rect, Paint()..color = const Color(0x55FFC043));
      canvas.drawRect(
        rect,
        Paint()
          ..color = AppColors.terracotta
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RegionsPainter old) => old.regions != regions;
}
