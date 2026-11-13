import 'package:equatable/equatable.dart';
import 'evidence.dart';
import 'study.dart';

List<String> _parseStrings(dynamic value) =>
    (value as List<dynamic>? ?? []).cast<String>();

class RankedStudy extends Equatable {
  final Study study;
  final bool topicMatch;
  final List<String> reasons;

  const RankedStudy({
    required this.study,
    required this.topicMatch,
    required this.reasons,
  });

  factory RankedStudy.fromJson(Json json) => RankedStudy(
    study: Study.fromJson(json['study'] as Json),
    topicMatch: json['topicMatch'] as bool,
    reasons: _parseStrings(json['reasons']),
  );

  @override
  List<Object?> get props => [study, topicMatch, reasons];
}

