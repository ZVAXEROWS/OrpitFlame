import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../viewmodels/library/library_cubit.dart';
import '../../../viewmodels/viewmodels.dart';
import '../../../data/repositories/research_repository.dart';
import '../../../core/utils/url_launcher_utils.dart';
import '../../widgets/evidence_dialog.dart';

class LatestSeenPapersPanel extends StatelessWidget {
  const LatestSeenPapersPanel({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<LibraryCubit, LibraryState>(
    builder: (context, library) => Container(
      width: 238,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF953013),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'History',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
              IconButton(
                tooltip: 'Clear history',
                onPressed: library.history.isEmpty
                    ? null
                    : () => context.read<LibraryCubit>().clearHistory(),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFFCD8B76)),
          const SizedBox(height: 14),
          if (library.history.isEmpty)
            const Text(
              'Opened papers and submitted searches appear here.',
              style: TextStyle(color: Color(0xFFFFD7CC), fontSize: 12),
            ),
          Expanded(
            child: ListView.separated(
              itemCount: library.history.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final entry = library.history[i];
                return InkWell(
                  onTap: () {
                    if (entry.kind == 'search') {
                      context.read<ExplorerBloc>().add(
                        ChangeSearchQuery(entry.title),
                      );
                      context.read<LibraryCubit>().search(entry.title);
                    } else if (entry.evidence != null) {
                      UrlLauncherUtils.openSource(
                        context,
                        entry.evidence!,
                        context.read<ResearchRepository>().apiClient,
                      );
                    } else if (entry.study != null) {
                      EvidenceDialog.show(
                        context,
                        entry.study!,
                        context.read<ResearchRepository>().apiClient,
                      );
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.kind == 'search' ? 'Search: ' : ''}${entry.title}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${entry.at.toLocal().toString().substring(0, 16)}${entry.evidence?.pdfPage == null ? '' : ' · p${entry.evidence!.pdfPage}'}',
                        style: const TextStyle(
                          color: Color(0xFFE8B6A5),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
