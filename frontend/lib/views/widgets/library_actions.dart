import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../viewmodels/library/library_cubit.dart';
import '../../data/repositories/research_repository.dart';
import '../../core/utils/url_launcher_utils.dart';
import 'evidence_dialog.dart';

void showBookmarks(BuildContext context) {
  final library = context.read<LibraryCubit>();
  final api = context.read<ResearchRepository>().apiClient;
  showDialog<void>(
    context: context,
    builder: (dialogContext) => BlocProvider.value(
      value: library,
      child: BlocBuilder<LibraryCubit, LibraryState>(
        builder: (context, s) => AlertDialog(
          title: Text('Saved Papers (${s.bookmarks.length})'),
          content: SizedBox(
            width: 600,
            height: 420,
            child: s.bookmarks.isEmpty
                ? const Center(
                    child: Text('Bookmark a paper from the search results.'),
                  )
                : ListView(
                    children: s.bookmarks
                        .map(
                          (paper) => ListTile(
                            title: Text(paper.shortName),
                            subtitle: Text(paper.title),
                            onTap: () =>
                                EvidenceDialog.show(context, paper, api),
                            trailing: IconButton(
                              tooltip: 'Remove bookmark',
                              icon: const Icon(Icons.bookmark_remove_outlined),
                              onPressed: () => library.toggleBookmark(paper),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    ),
  );
}

void showHighlights(BuildContext context) {
  final library = context.read<LibraryCubit>();
  final api = context.read<ResearchRepository>().apiClient;
  showDialog<void>(
    context: context,
    builder: (dialogContext) => BlocProvider.value(
      value: library,
      child: BlocBuilder<LibraryCubit, LibraryState>(
        builder: (context, s) => AlertDialog(
          title: Text('Highlights (${s.highlights.length})'),
          content: SizedBox(
            width: 650,
            height: 450,
            child: s.highlights.isEmpty
                ? const Center(
                    child: Text(
                      'Save a passage or select text inside a report.',
                    ),
                  )
                : ListView(
                    children: s.highlights
                        .map(
                          (e) => ListTile(
                            title: Text(
                              e.text,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text('${e.title} · ${e.location}'),
                            onTap: () =>
                                UrlLauncherUtils.openSource(context, e, api),
                            trailing: IconButton(
                              tooltip: 'Remove highlight',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => library.removeHighlight(e),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    ),
  );
}
