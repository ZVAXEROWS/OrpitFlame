typedef Json = Map<String, dynamic>;

List<String> strings(dynamic value) =>
    (value as List<dynamic>? ?? []).cast<String>();

class Evidence {
  final String id, title, url, location, text;
  final String? documentId;
  final int? pdfPage;
  Evidence.fromJson(Json json)
    : id = json['id'] as String,
      title = json['title'] as String,
      url = json['url'] as String,
      location = json['location'] as String,
      text = json['text'] as String,
      documentId = json['documentId'] as String?,
      pdfPage = json['pdfPage'] as int?;
}

class Study {
  final String id, shortName, title, doi, fuelFamily, summary, dataAvailability;
  final List<String> researchTopics,
      materials,
      variables,
      measurementTypes,
      csvFields,
      limitations;
  final List<Evidence> evidence;
  final int csvRowCount;
  Study.fromJson(Json json)
    : id = json['id'] as String,
      shortName = json['shortName'] as String,
      title = json['title'] as String,
      doi = json['doi'] as String,
      fuelFamily = json['fuelFamily'] as String,
      summary = json['summary'] as String,
      dataAvailability = json['dataAvailability'] as String,
      researchTopics = strings(json['researchTopics']),
      materials = strings(json['materials']),
      variables = strings(json['variables']),
      measurementTypes = strings(json['measurementTypes']),
      csvFields = strings(json['csvFields']),
      limitations = strings(json['limitations']),
      evidence = (json['evidence'] as List)
          .map((e) => Evidence.fromJson(e as Json))
          .toList(),
      csvRowCount = json['csvRowCount'] as int;
}

class RankedStudy {
  final Study study;
  final bool topicMatch;
  final List<String> reasons;
  RankedStudy.fromJson(Json json)
    : study = Study.fromJson(json['study'] as Json),
      topicMatch = json['topicMatch'] as bool,
      reasons = strings(json['reasons']);
}

class ExplanationSection {
  final String heading, text;
  final List<String> evidenceIds;
  ExplanationSection.fromJson(Json json)
    : heading = json['heading'] as String,
      text = json['text'] as String,
      evidenceIds = strings(json['evidenceIds']);
}

class Explanation {
  final String mode, status;
  final List<ExplanationSection> sections;
  final List<Evidence> sources;
  Explanation.fromJson(Json json)
    : mode = json['mode'] as String,
      status = json['status'] as String,
      sections = (json['sections'] as List)
          .map((s) => ExplanationSection.fromJson(s as Json))
          .toList(),
      sources = (json['sources'] as List)
          .map((s) => Evidence.fromJson(s as Json))
          .toList();
}

const topics = <String, String>{
  'all': 'All research',
  'material_flammability': 'Material flammability',
  'suppression': 'Fire suppression',
  'smoke_formation': 'Smoke formation',
  'detection': 'Fire detection',
};

String familyLabel(String family) => switch (family) {
  'solid' => 'Solid fuel',
  'droplet' => 'Liquid droplets',
  'gas_jet' => 'Gas diffusion flame',
  _ => family,
};
