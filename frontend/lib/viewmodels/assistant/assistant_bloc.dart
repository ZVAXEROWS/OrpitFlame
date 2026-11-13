import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/research_repository.dart';
import 'assistant_event.dart';
import 'assistant_state.dart';

class AssistantBloc extends Bloc<AssistantEvent, AssistantState> {
  final ResearchRepository _repository;
  int _requestVersion = 0;

  AssistantBloc({required ResearchRepository repository})
    : _repository = repository,
      super(const AssistantState()) {
    on<AskQuestion>(_onAskQuestion);
    on<ClearAnswer>(_onClearAnswer);
  }

  Future<void> _onAskQuestion(
    AskQuestion event,
    Emitter<AssistantState> emit,
  ) async {
    final trimmed = event.question.trim();
    if (trimmed.length < 8) {
      emit(state.copyWith(
        answerError: 'Please enter a question of at least eight characters.',
      ));
      return;
    }

    final version = ++_requestVersion;
    emit(state.copyWith(
      answering: true,
      clearAnswer: true,
      clearError: true,
    ));

    try {
      final result = await _repository.askQuestion(
        question: trimmed,
        investigationIds: event.investigationIds,
      );

      if (version == _requestVersion) {
        emit(state.copyWith(
          answer: result,
          answering: false,
        ));
      }
    } catch (failure) {
      if (version == _requestVersion) {
        emit(state.copyWith(
          answerError: '$failure',
          answering: false,
        ));
      }
    }
  }

  void _onClearAnswer(
    ClearAnswer event,
    Emitter<AssistantState> emit,
  ) {
    _requestVersion++;
    emit(const AssistantState());
  }
}

