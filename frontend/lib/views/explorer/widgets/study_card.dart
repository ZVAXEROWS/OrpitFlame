import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/research_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/research_repository.dart';
import '../../../viewmodels/viewmodels.dart';
import '../../widgets/evidence_dialog.dart';
import '../../../viewmodels/library/library_cubit.dart';
import '../../../core/utils/url_launcher_utils.dart';
import '../../../core/widgets/design_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';

class StudyCard extends StatelessWidget {
  final RankedStudy ranked;

  const StudyCard({super.key, required this.ranked});

  @override
  Widget build(BuildContext context) {
    final s = ranked.study;

    return BlocBuilder<SelectionBloc, SelectionState>(
      builder: (context, selectionState) {
        final active = selectionState.isSelected(s.id);

        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Title, Code, and Fuel Family badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.shortName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          s.id,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 95),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2EDED),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        familyLabel(s.fuelFamily),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                  BlocBuilder<LibraryCubit, LibraryState>(
                    builder: (context, library) => IconButton(
                      tooltip: library.saved(s.id)
                          ? 'Remove bookmark'
                          : 'Bookmark paper',
                      onPressed: () =>
                          context.read<LibraryCubit>().toggleBookmark(s),
                      icon: Icon(
                        library.saved(s.id)
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        color: AppColors.terracotta,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Subtitle
              Text(
                s.title,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              // Reference header & excerpt
              const Text(
                'Reference:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ranked.matches.isEmpty ? s.summary : ranked.matches.first.text,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF4B5563),
                  height: 1.55,
                ),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
              if (ranked.matches.isNotEmpty)
                TextButton(
                  onPressed: () => UrlLauncherUtils.openSource(
                    context,
                    ranked.matches.first,
                    context.read<ResearchRepository>().apiClient,
                  ),
                  child: Text(
                    'Best evidence · ${ranked.matches.first.location}',
                  ),
                ),
              ...ranked.reasons
                  .take(2)
                  .map(
                    (reason) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        reason,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.teal,
                        ),
                      ),
                    ),
                  ),
              const SizedBox(height: 16),
              // Category chips
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: s.researchTopics.map((t) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.peachPill,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      researchTopics[t] ?? t,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.terracotta,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: SvgPicture.asset('assets/figma/imgFrame50.svg'),
              ),
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        final api = context
                            .read<ResearchRepository>()
                            .apiClient;
                        EvidenceDialog.show(
                          context,
                          s,
                          api,
                          question: context
                              .read<ExplorerBloc>()
                              .state
                              .searchQuery,
                          matches: ranked.matches,
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F2F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              DesignIcon('imgNewspaper', size: 16),
                              SizedBox(width: 4),
                              Text(
                                'View evidence',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        context.read<SelectionBloc>().add(
                          ToggleStudySelection(s),
                        );
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.orangeLight
                              : const Color(0xFFF1F2F4),
                          borderRadius: BorderRadius.circular(8),
                          border: active
                              ? Border.all(color: AppColors.terracotta)
                              : null,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (active)
                                Icon(
                                  Icons.check,
                                  size: 14,
                                  color: active
                                      ? AppColors.terracotta
                                      : const Color(0xFF1E3A8A),
                                ),
                              const SizedBox(width: 4),
                              Text(
                                active ? 'Selected' : '+ Compare',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: active
                                      ? AppColors.terracotta
                                      : const Color(0xFF1E3A8A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
