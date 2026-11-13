import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/research_repository.dart';
import 'flex_event.dart';
import 'flex_state.dart';

class FlexBloc extends Bloc<FlexEvent, FlexState> {
  final ResearchRepository _repository;

  FlexBloc({required ResearchRepository repository})
    : _repository = repository,
      super(const FlexState()) {
    on<LoadFlexExperiments>(_onLoadFlexExperiments);
  }

  Future<void> _onLoadFlexExperiments(
    LoadFlexExperiments event,
    Emitter<FlexState> emit,
  ) async {
    if (state.records != null && state.records!.isNotEmpty) return;

    emit(state.copyWith(loading: true, clearError: true));

    try {
      final records = await _repository.getFlexExperiments();
      emit(state.copyWith(
        loading: false,
        records: records,
      ));
    } catch (failure) {
      emit(state.copyWith(
        loading: false,
        error: '$failure',
      ));
    }
  }
}

