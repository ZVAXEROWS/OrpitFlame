import 'package:equatable/equatable.dart';

typedef Json = Map<String, dynamic>;

class Evidence extends Equatable {
  final String id;
  final String title;
  final String url;
  final String location;
  final String text;
  final String? documentId;
  final int? pdfPage;
  final String? datasetId;
  final int? sourceRow;
  final String? assetId;
  final List<Json> regions;
  final List<Json> figures;

  const Evidence({
    required this.id,
    required this.title,
    required this.url,
    required this.location,
    required this.text,
    this.documentId,
    this.pdfPage,
    this.datasetId,
    this.sourceRow,
    this.assetId,
    this.regions = const [],
    this.figures = const [],
  });

  factory Evidence.fromJson(Json json) => Evidence(
    id: json['id'] as String,
    title: json['title'] as String,
    url: json['url'] as String,
    location: json['location'] as String,
    text: json['text'] as String,
    documentId: json['documentId'] as String?,
    pdfPage: json['pdfPage'] as int?,
    datasetId: json['datasetId'] as String?,
    sourceRow: json['sourceRow'] as int?,
    assetId: json['assetId'] as String?,
    regions: (json['regions'] as List? ?? []).cast<Json>(),
    figures: (json['figures'] as List? ?? []).cast<Json>(),
  );

  Json toJson() => {
    'id': id,
    'title': title,
    'url': url,
    'location': location,
    'text': text,
    'regions': regions,
    'figures': figures,
    if (documentId != null) 'documentId': documentId,
    if (pdfPage != null) 'pdfPage': pdfPage,
    if (datasetId != null) 'datasetId': datasetId,
    if (sourceRow != null) 'sourceRow': sourceRow,
    if (assetId != null) 'assetId': assetId,
  };

  @override
  List<Object?> get props => [
    id,
    title,
    url,
    location,
    text,
    documentId,
    pdfPage,
    datasetId,
    sourceRow,
    assetId,
    regions,
    figures,
  ];
}
