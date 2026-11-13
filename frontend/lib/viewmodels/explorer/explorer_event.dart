import 'package:equatable/equatable.dart';

abstract class ExplorerEvent extends Equatable {
  const ExplorerEvent();

  @override
  List<Object?> get props => [];
}

class LoadInvestigations extends ExplorerEvent {
  const LoadInvestigations();
}

class ChangeTopic extends ExplorerEvent {
  final String topic;

  const ChangeTopic(this.topic);

  @override
  List<Object?> get props => [topic];
}

class ChangeFuelFamily extends ExplorerEvent {
  final String fuelFamily;

  const ChangeFuelFamily(this.fuelFamily);

  @override
  List<Object?> get props => [fuelFamily];
}

class ChangeSearchQuery extends ExplorerEvent {
  final String query;

  const ChangeSearchQuery(this.query);

  @override
  List<Object?> get props => [query];
}

class ResetFilters extends ExplorerEvent {
  const ResetFilters();
}

