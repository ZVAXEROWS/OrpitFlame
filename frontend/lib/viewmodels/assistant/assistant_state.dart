import 'package:equatable/equatable.dart';
import '../../data/models/models.dart';

class AssistantState extends Equatable {
  final bool answering;
  final Explanation? answer;
  final String? answerError;

  const AssistantState({
    this.answering = false,
    this.answer,
    this.answerError,
  });

  AssistantState copyWith({
    bool? answering,
    Explanation? answer,
    String? answerError,
    bool clearAnswer = false,
    bool clearError = false,
  }) {
    return AssistantState(
      answering: answering ?? this.answering,
      answer: clearAnswer ? null : (answer ?? this.answer),
      answerError: clearError ? null : (answerError ?? this.answerError),
    );
  }

  @override
  List<Object?> get props => [answering, answer, answerError];
}

