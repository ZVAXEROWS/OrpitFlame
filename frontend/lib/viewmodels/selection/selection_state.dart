import 'package:equatable/equatable.dart';
import '../../data/models/models.dart';

class SelectionState extends Equatable {
  final Map<String, Study> selectedStudies;
  final String? noticeMessage;

  const SelectionState({
    this.selectedStudies = const {},
    this.noticeMessage,
  });

  bool isSelected(String studyId) => selectedStudies.containsKey(studyId);
  int get count => selectedStudies.length;
  List<Study> get studiesList => selectedStudies.values.toList();
  List<String> get studyIds => selectedStudies.keys.toList();

  SelectionState copyWith({
    Map<String, Study>? selectedStudies,
    String? noticeMessage,
    bool clearNotice = false,
  }) {
    return SelectionState(
      selectedStudies: selectedStudies ?? this.selectedStudies,
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
    );
  }

  @override
  List<Object?> get props => [selectedStudies, noticeMessage];
}

