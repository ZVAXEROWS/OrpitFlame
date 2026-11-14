import 'package:equatable/equatable.dart';
import 'evidence.dart';

List<String> _parseStrings(dynamic value) =>
    (value as List<dynamic>? ?? []).cast<String>();

class Study extends Equatable {
  final String id;
  final String shortName;
  final String title;
  final String doi;
  final String fuelFamily;
  final String summary;
  final String dataAvailability;
  final List<String> researchTopics;
  final List<String> materials;
  final List<String> variables;
  final List<String> measurementTypes;
  final List<String> csvFields;
  final List<String> limitations;
  final List<Evidence> evidence;
  final int csvRowCount;

  const Study({
    required this.id,
    required this.shortName,
    required this.title,
    required this.doi,
    required this.fuelFamily,
    required this.summary,
    required this.dataAvailability,
    required this.researchTopics,
    required this.materials,
    required this.variables,
    required this.measurementTypes,
    required this.csvFields,
    required this.limitations,
    required this.evidence,
    required this.csvRowCount,
  });

  factory Study.fromJson(Json json) => Study(
    id: json['id'] as String,
    shortName: json['shortName'] as String,
    title: json['title'] as String,
    doi: json['doi'] as String,
    fuelFamily: json['fuelFamily'] as String,
    summary: json['summary'] as String,
    dataAvailability: json['dataAvailability'] as String,
    researchTopics: _parseStrings(json['researchTopics']),
    materials: _parseStrings(json['materials']),
    variables: _parseStrings(json['variables']),
    measurementTypes: _parseStrings(json['measurementTypes']),
    csvFields: _parseStrings(json['csvFields']),
    limitations: _parseStrings(json['limitations']),
    evidence: (json['evidence'] as List)
        .map((e) => Evidence.fromJson(e as Json))
        .toList(),
    csvRowCount: json['csvRowCount'] as int,
  );

  Json toJson() => {
    'id': id,
    'shortName': shortName,
    'title': title,
    'doi': doi,
    'fuelFamily': fuelFamily,
    'summary': summary,
    'dataAvailability': dataAvailability,
    'researchTopics': researchTopics,
    'materials': materials,
    'variables': variables,
    'measurementTypes': measurementTypes,
    'csvFields': csvFields,
    'limitations': limitations,
    'evidence': evidence.map((e) => e.toJson()).toList(),
    'csvRowCount': csvRowCount,
  };

  @override
  List<Object?> get props => [
    id,
    shortName,
    title,
    doi,
    fuelFamily,
    summary,
    dataAvailability,
    researchTopics,
    materials,
    variables,
    measurementTypes,
    csvFields,
    limitations,
    evidence,
    csvRowCount,
  ];
}
