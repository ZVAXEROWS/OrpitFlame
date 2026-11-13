import 'package:equatable/equatable.dart';
import 'evidence.dart';

List<String> _parseStrings(dynamic value) =>
    (value as List<dynamic>? ?? []).cast<String>();

class ResearchDocument extends Equatable {
  final String id;
  final String title;
  final String sourceUrl;
  final List<String> investigationIds;

  const ResearchDocument({
    required this.id,
    required this.title,
    required this.sourceUrl,
    required this.investigationIds,
  });

  factory ResearchDocument.fromJson(Json json) => ResearchDocument(
    id: json['id'] as String,
    title: json['title'] as String,
    sourceUrl: (json['sourceUrl'] ?? '') as String,
    investigationIds: _parseStrings(json['investigationIds']),
  );

  @override
  List<Object?> get props => [id, title, sourceUrl, investigationIds];
}

class DocumentsResponse extends Equatable {
  final List<ResearchDocument> documents;
  final int passages;

  const DocumentsResponse({
    required this.documents,
    required this.passages,
  });

  factory DocumentsResponse.fromJson(Json json) => DocumentsResponse(
    documents: (json['documents'] as List? ?? [])
        .map((doc) => ResearchDocument.fromJson(doc as Json))
        .toList(),
    passages: (json['passages'] as int?) ?? 0,
  );

  @override
  List<Object?> get props => [documents, passages];
}

