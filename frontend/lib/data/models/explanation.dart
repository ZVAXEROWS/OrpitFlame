import 'package:equatable/equatable.dart';
import 'evidence.dart';

List<String> _parseStrings(dynamic value) =>
    (value as List<dynamic>? ?? []).cast<String>();

class ExplanationSection extends Equatable {
  final String heading;
  final String text;
  final List<String> evidenceIds;
  final List<String> figureIds;

  const ExplanationSection({
    required this.heading,
    required this.text,
    required this.evidenceIds,
    this.figureIds = const [],
  });

  factory ExplanationSection.fromJson(Json json) => ExplanationSection(
    heading: json['heading'] as String,
    text: json['text'] as String,
    evidenceIds: _parseStrings(json['evidenceIds']),
    figureIds: _parseStrings(json['figureIds']),
  );

  @override
  List<Object?> get props => [heading, text, evidenceIds];
}

class Explanation extends Equatable {
  final String mode;
  final String status;
  final List<ExplanationSection> sections;
  final List<Evidence> sources;

  const Explanation({
    required this.mode,
    required this.status,
    required this.sections,
    required this.sources,
  });

  factory Explanation.fromJson(Json json) => Explanation(
    mode: json['mode'] as String,
    status: json['status'] as String,
    sections: (json['sections'] as List)
        .map((s) => ExplanationSection.fromJson(s as Json))
        .toList(),
    sources: (json['sources'] as List)
        .map((s) => Evidence.fromJson(s as Json))
        .toList(),
  );

  @override
  List<Object?> get props => [mode, status, sections, sources];
}
