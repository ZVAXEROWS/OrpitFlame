import 'package:equatable/equatable.dart';
import '../../data/models/models.dart';

class ComparisonState extends Equatable {
  final bool comparing;
  final Json? comparison;
  final String? comparisonError;
  final bool answering;
  final Explanation? explanation;

  const ComparisonState({
    this.comparing = false,
    this.comparison,
    this.comparisonError,
    this.answering = false,
    this.explanation,
  });

  ComparisonState copyWith({
    bool? comparing,
    Json? comparison,
    String? comparisonError,
    bool? answering,
    Explanation? explanation,
    bool clearComparison = false,
    bool clearComparisonError = false,
    bool clearExplanation = false,
  }) {
    return ComparisonState(
      comparing: comparing ?? this.comparing,
      comparison: clearComparison ? null : (comparison ?? this.comparison),
      comparisonError: clearComparisonError
          ? null
          : (comparisonError ?? this.comparisonError),
      answering: answering ?? this.answering,
      explanation:
          clearExplanation ? null : (explanation ?? this.explanation),
    );
  }

  @override
  List<Object?> get props => [
    comparing,
    comparison,
    comparisonError,
    answering,
    explanation,
  ];
}

