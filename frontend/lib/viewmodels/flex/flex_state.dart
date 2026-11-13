import 'package:equatable/equatable.dart';
import '../../data/models/models.dart';

class FlexState extends Equatable {
  final bool loading;
  final List<FlexRecord>? records;
  final String? error;

  const FlexState({
    this.loading = false,
    this.records,
    this.error,
  });

  FlexState copyWith({
    bool? loading,
    List<FlexRecord>? records,
    String? error,
    bool clearError = false,
  }) {
    return FlexState(
      loading: loading ?? this.loading,
      records: records ?? this.records,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [loading, records, error];
}

