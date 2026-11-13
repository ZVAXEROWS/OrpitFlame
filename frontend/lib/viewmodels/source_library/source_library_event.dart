import 'package:equatable/equatable.dart';

abstract class SourceLibraryEvent extends Equatable {
  const SourceLibraryEvent();

  @override
  List<Object?> get props => [];
}

class LoadDocuments extends SourceLibraryEvent {
  const LoadDocuments();
}

