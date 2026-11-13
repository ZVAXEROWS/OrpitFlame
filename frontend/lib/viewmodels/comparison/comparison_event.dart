import 'package:equatable/equatable.dart';

abstract class ComparisonEvent extends Equatable {
  const ComparisonEvent();

  @override
  List<Object?> get props => [];
}

class CompareStudies extends ComparisonEvent {
  final List<String> investigationIds;
  final String researchTopic;

  const CompareStudies({
    required this.investigationIds,
    required this.researchTopic,
  });

  @override
  List<Object?> get props => [investigationIds, researchTopic];
}

class ExplainComparison extends ComparisonEvent {
  final List<String> investigationIds;
  final String researchTopic;

  const ExplainComparison({
    required this.investigationIds,
    required this.researchTopic,
  });

  @override
  List<Object?> get props => [investigationIds, researchTopic];
}

class ResetComparison extends ComparisonEvent {
  const ResetComparison();
}

