import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/design_icon.dart';
import '../../../core/utils/url_launcher_utils.dart';
import '../../../viewmodels/library/library_cubit.dart';
import '../../../data/repositories/research_repository.dart';
import '../../widgets/library_actions.dart';
import '../../widgets/evidence_dialog.dart';

class TopHeroSection extends StatelessWidget {
  const TopHeroSection({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<LibraryCubit, LibraryState>(
    builder: (context, library) => LayoutBuilder(
      builder: (context, c) {
        final api = context.read<ResearchRepository>().apiClient;
        final available = (c.maxWidth - 28).clamp(850.0, 1600.0);
        final savedWidth = available * .21;
        final gap = available * .02;
        final groupWidth = available - savedWidth - gap;
        final firstWidth = groupWidth * .45;
        final smallWidth = groupWidth * .14;
        final restWidth = groupWidth * .27;
        final cards = <Widget>[
          Container(
            width: savedWidth,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF5F1B00), Color(0xFFD5451B)],
              ),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Saved Papers',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Open saved papers',
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => showBookmarks(context),
                      icon: const Icon(
                        Icons.arrow_outward,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${library.bookmarks.length}',
                  style: const TextStyle(
                    fontSize: 42,
                    color: Color(0xFFFFD7CC),
                  ),
                ),
                const SizedBox(height: 8),
                ...library.bookmarks
                    .take(3)
                    .map(
                      (paper) => InkWell(
                        onTap: () => EvidenceDialog.show(context, paper, api),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            '• ${paper.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFC1A2),
                              fontSize: 11,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ),
                if (library.bookmarks.isEmpty)
                  const Text(
                    'Bookmark a paper to read it later.',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFFFFC1A2),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
              ],
            ),
          ),
          ...List.generate(3, (i) {
            final item = library.highlights.length > i
                ? library.highlights[i]
                : null;
            return InkWell(
              onTap: item == null
                  ? () => showHighlights(context)
                  : () => UrlLauncherUtils.openSource(context, item, api),
              borderRadius: BorderRadius.circular(19),
              child: Container(
                width: i == 0 ? firstWidth : smallWidth,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: [
                    const Color(0xFF5F1B00),
                    const Color(0xFF8E2900),
                    const Color(0xFFBA3200),
                  ][i],
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: i == 0
                                ? const Color(0xFFFFD7CC)
                                : const Color(0xFFEA6B39),
                            fontSize: i == 0 ? 38 : 30,
                          ),
                        ),
                        SizedBox(width: i == 0 ? 8 : 4),
                        if (i != 0) ...[
                          const Spacer(),
                          const DesignIcon('imgGroup7', size: 18),
                        ],
                        if (i == 0)
                          Expanded(
                            child: Text(
                              item?.title ??
                                  (i == 0
                                      ? 'Your latest highlight'
                                      : 'Highlight'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFFFD7CC),
                                fontSize: 16,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Text(
                        item?.text ??
                            'Save a line, paragraph or page from a report.',
                        maxLines: i == 0 ? 6 : 5,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFFFD7CC),
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item?.location ?? 'Original sources, exact locations',
                      style: const TextStyle(
                        color: Color(0xFFFFBBA2),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          Container(
            width: restWidth,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Highlights',
                        style: TextStyle(
                          color: AppColors.espresso,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Open all highlights',
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => showHighlights(context),
                      icon: const DesignIcon('imgGroup8', size: 18),
                    ),
                  ],
                ),
                Text(
                  '${library.highlights.length}',
                  style: const TextStyle(
                    fontSize: 36,
                    color: AppColors.espresso,
                  ),
                ),
                Expanded(
                  child: library.highlights.isEmpty
                      ? const Text(
                          'Select text in a report to start your collection.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        )
                      : ListView.builder(
                          itemCount: (library.highlights.length - 3).clamp(
                            0,
                            library.highlights.length,
                          ),
                          itemBuilder: (context, index) {
                            final e = library.highlights[index + 3];
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Text(
                                '${index + 4}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.terracotta,
                                ),
                              ),
                              title: Text(
                                e.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10),
                              ),
                              subtitle: Text(
                                e.location,
                                style: const TextStyle(fontSize: 9),
                              ),
                              onTap: () =>
                                  UrlLauncherUtils.openSource(context, e, api),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7F7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: SizedBox(
            height: 230,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  cards.first,
                  SizedBox(width: gap),
                  SizedBox(
                    width: groupWidth,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        for (var i = 0; i < 4; i++)
                          Positioned(
                            left: i == 0
                                ? 0
                                : groupWidth * (.45 + (i - 1) * .14),
                            top: 0,
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: [
                                  const Color(0xFF5F1B00),
                                  const Color(0xFF8E2900),
                                  const Color(0xFFBA3200),
                                  Colors.white,
                                ][i],
                                borderRadius: BorderRadius.circular(19),
                              ),
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: i == 0
                                    ? firstWidth
                                    : i == 3
                                    ? restWidth
                                    : smallWidth,
                                height: double.infinity,
                                child: cards[i + 1],
                              ),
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
      },
    ),
  );
}
