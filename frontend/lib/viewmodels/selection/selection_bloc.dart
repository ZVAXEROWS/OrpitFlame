import 'package:flutter_bloc/flutter_bloc.dart';
import 'selection_event.dart';
import 'selection_state.dart';

class SelectionBloc extends Bloc<SelectionEvent, SelectionState> {
  static const int maxSelections = 3;

  SelectionBloc() : super(const SelectionState()) {
    on<SetStudySelection>((event, emit) {
      if (event.studies.map((s) => s.id).toSet().length !=
              event.studies.length ||
          event.studies.length > maxSelections) {
        return;
      }
      emit(
        state.copyWith(
          selectedStudies: {for (final s in event.studies) s.id: s},
          clearNotice: true,
        ),
      );
    });
    on<ToggleStudySelection>(_onToggleStudy);
    on<RemoveStudySelection>(_onRemoveStudy);
    on<ClearSelection>(_onClearSelection);
    on<ClearNoticeMessage>(_onClearNoticeMessage);
  }

  void _onToggleStudy(
    ToggleStudySelection event,
    Emitter<SelectionState> emit,
  ) {
    final current = Map<String, dynamic>.from(state.selectedStudies);
    final study = event.study;

    if (current.containsKey(study.id)) {
      current.remove(study.id);
      emit(state.copyWith(selectedStudies: current.cast(), clearNotice: true));
    } else if (current.length < maxSelections) {
      current[study.id] = study;
      emit(state.copyWith(selectedStudies: current.cast(), clearNotice: true));
    } else {
      emit(state.copyWith(noticeMessage: 'Select up to three investigations.'));
    }
  }

  void _onRemoveStudy(
    RemoveStudySelection event,
    Emitter<SelectionState> emit,
  ) {
    final current = Map<String, dynamic>.from(state.selectedStudies);
    current.remove(event.studyId);
    emit(state.copyWith(selectedStudies: current.cast(), clearNotice: true));
  }

  void _onClearSelection(ClearSelection event, Emitter<SelectionState> emit) {
    emit(const SelectionState());
  }

  void _onClearNoticeMessage(
    ClearNoticeMessage event,
    Emitter<SelectionState> emit,
  ) {
    emit(state.copyWith(clearNotice: true));
  }
}
