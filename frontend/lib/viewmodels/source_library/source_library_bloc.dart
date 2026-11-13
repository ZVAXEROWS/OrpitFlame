import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/research_repository.dart';
import 'source_library_event.dart';
import 'source_library_state.dart';

class SourceLibraryBloc extends Bloc<SourceLibraryEvent, SourceLibraryState> {
  final ResearchRepository _repository;

  SourceLibraryBloc({required ResearchRepository repository})
    : _repository = repository,
      super(const SourceLibraryState()) {
    on<LoadDocuments>(_onLoadDocuments);
  }

  Future<void> _onLoadDocuments(
    LoadDocuments event,
    Emitter<SourceLibraryState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final response = await _repository.getDocuments();
      emit(state.copyWith(
        loading: false,
        documents: response.documents,
        passages: response.passages,
      ));
    } catch (failure) {
      emit(state.copyWith(
        loading: false,
        error: '$failure',
      ));
    }
  }
}

