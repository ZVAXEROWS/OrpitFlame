import 'package:equatable/equatable.dart';
import '../../data/models/models.dart';

abstract class SelectionEvent extends Equatable {
  const SelectionEvent();

  @override
  List<Object?> get props => [];
}

class ToggleStudySelection extends SelectionEvent {
  final Study study;

  const ToggleStudySelection(this.study);

  @override
  List<Object?> get props => [study];
}

class RemoveStudySelection extends SelectionEvent {
  final String studyId;

  const RemoveStudySelection(this.studyId);

  @override
  List<Object?> get props => [studyId];
}

class ClearSelection extends SelectionEvent {
  const ClearSelection();
}

class ClearNoticeMessage extends SelectionEvent {
  const ClearNoticeMessage();
}

class SetStudySelection extends SelectionEvent {
  final List<Study> studies;
  const SetStudySelection(this.studies);
  @override
  List<Object?> get props => [studies];
}
