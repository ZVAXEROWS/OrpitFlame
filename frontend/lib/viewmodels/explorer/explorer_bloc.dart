import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/research_repository.dart';
import 'explorer_event.dart';
import 'explorer_state.dart';

class ExplorerBloc extends Bloc<ExplorerEvent, ExplorerState> {
  final ResearchRepository _repository;
  int _requestVersion = 0;

  ExplorerBloc({required ResearchRepository repository})
    : _repository = repository,
      super(const ExplorerState()) {
    on<LoadInvestigations>(_onLoadInvestigations);
    on<ChangeTopic>(_onChangeTopic);
    on<ChangeFuelFamily>(_onChangeFuelFamily);
    on<ChangeSearchQuery>(_onChangeSearchQuery);
    on<ResetFilters>(_onResetFilters);
  }

  Future<void> _onLoadInvestigations(
    LoadInvestigations event,
    Emitter<ExplorerState> emit,
  ) async {
    final version = ++_requestVersion;
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final rows = await _repository.getInvestigations(
        topic: state.topic,
        fuelFamily: state.fuelFamily,
        query: state.searchQuery,
        material: state.material,
      );

      if (version != _requestVersion) return;

      final updatedCatalog = state.isDefaultFilter
          ? rows.map((s) => s.study).toList()
          : (state.catalog.isNotEmpty
              ? state.catalog
              : rows.map((s) => s.study).toList());

      emit(state.copyWith(
        loading: false,
        studies: rows,
        catalog: updatedCatalog,
      ));
    } catch (failure) {
      if (version == _requestVersion) {
        emit(state.copyWith(
          loading: false,
          error: '$failure',
        ));
      }
    }
  }

  void _onChangeTopic(
    ChangeTopic event,
    Emitter<ExplorerState> emit,
  ) {
    if (state.topic != event.topic) {
      emit(state.copyWith(topic: event.topic));
      add(const LoadInvestigations());
    }
  }

  void _onChangeFuelFamily(
    ChangeFuelFamily event,
    Emitter<ExplorerState> emit,
  ) {
    if (state.fuelFamily != event.fuelFamily) {
      emit(state.copyWith(fuelFamily: event.fuelFamily));
      add(const LoadInvestigations());
    }
  }

  void _onChangeSearchQuery(
    ChangeSearchQuery event,
    Emitter<ExplorerState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
    add(const LoadInvestigations());
  }

  void _onResetFilters(
    ResetFilters event,
    Emitter<ExplorerState> emit,
  ) {
    emit(state.copyWith(
      topic: 'all',
      fuelFamily: '',
      searchQuery: '',
      material: '',
    ));
    add(const LoadInvestigations());
  }
}

