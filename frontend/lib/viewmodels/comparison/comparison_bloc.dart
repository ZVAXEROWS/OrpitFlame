import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/research_repository.dart';
import 'comparison_event.dart';
import 'comparison_state.dart';

class ComparisonBloc extends Bloc<ComparisonEvent, ComparisonState> {
  final ResearchRepository _repository;
  int _comparisonVersion = 0;
  int _explanationVersion = 0;

  ComparisonBloc({required ResearchRepository repository})
    : _repository = repository,
      super(const ComparisonState()) {
    on<CompareStudies>(_onCompareStudies);
    on<ExplainComparison>(_onExplainComparison);
    on<ResetComparison>(_onResetComparison);
  }

  Future<void> _onCompareStudies(
    CompareStudies event,
    Emitter<ComparisonState> emit,
  ) async {
    if (event.investigationIds.length < 2) return;

    final version = ++_comparisonVersion;
    _explanationVersion++;
    emit(
      state.copyWith(
        comparing: true,
        answering: false,
        clearComparison: true,
        clearComparisonError: true,
        clearExplanation: true,
      ),
    );

    try {
      final result = await _repository.compareInvestigations(
        investigationIds: event.investigationIds,
        researchTopic: event.researchTopic,
      );

      if (version == _comparisonVersion) {
        emit(state.copyWith(comparison: result, comparing: false));
      }
    } catch (failure) {
      if (version == _comparisonVersion) {
        emit(state.copyWith(comparisonError: '$failure', comparing: false));
      }
    }
  }

  Future<void> _onExplainComparison(
    ExplainComparison event,
    Emitter<ComparisonState> emit,
  ) async {
    final version = ++_explanationVersion;
    emit(state.copyWith(answering: true, clearComparisonError: true));

    try {
      final result = await _repository.explainComparison(
        investigationIds: event.investigationIds,
        researchTopic: event.researchTopic,
      );

      if (version == _explanationVersion) {
        emit(state.copyWith(explanation: result, answering: false));
      }
    } catch (failure) {
      if (version == _explanationVersion) {
        emit(state.copyWith(comparisonError: '$failure', answering: false));
      }
    }
  }

  void _onResetComparison(
    ResetComparison event,
    Emitter<ComparisonState> emit,
  ) {
    _comparisonVersion++;
    _explanationVersion++;
    emit(const ComparisonState());
  }
}
