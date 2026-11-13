import 'package:equatable/equatable.dart';

abstract class AssistantEvent extends Equatable {
  const AssistantEvent();

  @override
  List<Object?> get props => [];
}

class AskQuestion extends AssistantEvent {
  final String question;
  final List<String> investigationIds;

  const AskQuestion({
    required this.question,
    required this.investigationIds,
  });

  @override
  List<Object?> get props => [question, investigationIds];
}

class ClearAnswer extends AssistantEvent {
  const ClearAnswer();
}

