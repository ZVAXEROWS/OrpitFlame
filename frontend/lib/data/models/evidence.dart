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

  const Evidence({
    required this.id,
    required this.title,
    required this.url,
    required this.location,
    required this.text,
    this.documentId,
    this.pdfPage,
  });

  factory Evidence.fromJson(Json json) => Evidence(
    id: json['id'] as String,
    title: json['title'] as String,
    url: json['url'] as String,
    location: json['location'] as String,
    text: json['text'] as String,
    documentId: json['documentId'] as String?,
    pdfPage: json['pdfPage'] as int?,
  );

  Json toJson() => {
    'id': id,
    'title': title,
    'url': url,
    'location': location,
    'text': text,
    if (documentId != null) 'documentId': documentId,
    if (pdfPage != null) 'pdfPage': pdfPage,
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
  ];
}

