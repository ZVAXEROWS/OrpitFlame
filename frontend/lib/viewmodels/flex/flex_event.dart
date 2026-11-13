import 'package:equatable/equatable.dart';

abstract class FlexEvent extends Equatable {
  const FlexEvent();

  @override
  List<Object?> get props => [];
}

class LoadFlexExperiments extends FlexEvent {
  const LoadFlexExperiments();
}

