import 'package:equatable/equatable.dart';
import '../../data/models/models.dart';

class ExplorerState extends Equatable {
  final bool loading;
  final List<RankedStudy> studies;
  final List<Study> catalog;
  final String topic;
  final String fuelFamily;
  final String searchQuery;
  final String material;
  final String? error;

  const ExplorerState({
    this.loading = true,
    this.studies = const [],
    this.catalog = const [],
    this.topic = 'all',
    this.fuelFamily = '',
    this.searchQuery = '',
    this.material = '',
    this.error,
  });

  bool get isDefaultFilter =>
      topic == 'all' &&
      fuelFamily.isEmpty &&
      searchQuery.isEmpty &&
      material.isEmpty;

  ExplorerState copyWith({
    bool? loading,
    List<RankedStudy>? studies,
    List<Study>? catalog,
    String? topic,
    String? fuelFamily,
    String? searchQuery,
    String? material,
    String? error,
    bool clearError = false,
  }) {
    return ExplorerState(
      loading: loading ?? this.loading,
      studies: studies ?? this.studies,
      catalog: catalog ?? this.catalog,
      topic: topic ?? this.topic,
      fuelFamily: fuelFamily ?? this.fuelFamily,
      searchQuery: searchQuery ?? this.searchQuery,
      material: material ?? this.material,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
    loading,
    studies,
    catalog,
    topic,
    fuelFamily,
    searchQuery,
    material,
    error,
  ];
}

