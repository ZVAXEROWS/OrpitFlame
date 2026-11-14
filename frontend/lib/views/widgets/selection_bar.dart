import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../viewmodels/viewmodels.dart';

class SelectionBar extends StatelessWidget {
  const SelectionBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectionBloc, SelectionState>(
      builder: (context, selectionState) {
        if (selectionState.selectedStudies.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 20,
            runSpacing: 12,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${selectionState.count}/3 selected',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  ...selectionState.studiesList.map(
                    (s) => InputChip(
                      onPressed: () => context.read<SelectionBloc>().add(
                        ToggleStudySelection(s),
                      ),
                      label: Text(
                        s.shortName,
                        style: const TextStyle(fontSize: 11),
                      ),
                      onDeleted: () {
                        context.read<SelectionBloc>().add(
                          ToggleStudySelection(s),
                        );
                      },
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                onPressed: selectionState.count < 2
                    ? null
                    : () {
                        context.read<NavigationCubit>().setPage(1);
                        final topic = context.read<ExplorerBloc>().state.topic;
                        context.read<ComparisonBloc>().add(
                          CompareStudies(
                            investigationIds: selectionState.studyIds,
                            researchTopic: topic,
                          ),
                        );
                      },
                icon: const Icon(Icons.compare_arrows, size: 18),
                label: const Text('Compare selected'),
              ),
            ],
          ),
        );
      },
    );
  }
}
