import 'package:equatable/equatable.dart';
import '../../data/models/models.dart';

class SourceLibraryState extends Equatable {
  final bool loading;
  final List<ResearchDocument> documents;
  final int passages;
  final String? error;

  const SourceLibraryState({
    this.loading = false,
    this.documents = const [],
    this.passages = 0,
    this.error,
  });

  SourceLibraryState copyWith({
    bool? loading,
    List<ResearchDocument>? documents,
    int? passages,
    String? error,
    bool clearError = false,
  }) {
    return SourceLibraryState(
      loading: loading ?? this.loading,
      documents: documents ?? this.documents,
      passages: passages ?? this.passages,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [loading, documents, passages, error];
}

