import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _client;
  String baseUrl;
  final bool _runtimeConfiguration;
  Future<void>? _configuration;

  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _runtimeConfiguration = baseUrl == null &&
          const bool.fromEnvironment('RUNTIME_API_CONFIG'),
      baseUrl = (baseUrl ?? const String.fromEnvironment('API_BASE_URL'))
          .replaceAll(RegExp(r'/$'), '');

  Future<void> _configure() => _configuration ??= _loadConfiguration();

  Future<void> _loadConfiguration() async {
    if (!_runtimeConfiguration) return;
    try {
      final response = await _client.get(
        Uri.base.resolve('/api-config.json').replace(
          queryParameters: {'v': DateTime.now().millisecondsSinceEpoch.toString()},
        ),
      ).timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return;
      final configured = jsonDecode(response.body);
      if (configured is! Map || configured['apiBaseUrl'] is! String) return;
      final origin = Uri.tryParse(configured['apiBaseUrl'] as String);
      if (origin == null || origin.scheme != 'https' || origin.host.isEmpty ||
          origin.userInfo.isNotEmpty || origin.hasQuery || origin.hasFragment ||
          (origin.path.isNotEmpty && origin.path != '/')) return;
      baseUrl = origin.toString().replaceAll(RegExp(r'/$'), '');
    } catch (_) {
      // Preserve the compiled origin when optional hosting configuration fails.
    }
  }

  Uri uri(String path, [Map<String, String>? query]) =>
      (baseUrl.isEmpty ? Uri.base.resolve(path) : Uri.parse('$baseUrl$path'))
          .replace(queryParameters: query);

  Future<Json> get(String path, [Map<String, String>? query]) =>
      _request(() => _client.get(uri(path, query)));

  Future<Json> post(String path, Json body) => _request(
    () => _client.post(
      uri(path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ),
  );

  Future<Json> _request(Future<http.Response> Function() send) async {
    try {
      await _configure();
      final response = await send().timeout(const Duration(seconds: 90));
      if (response.statusCode == 429) {
        throw ApiException('Too many requests. Please wait a minute.');
      }
      final data = jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          data is Map && data['error'] is String
              ? data['error'] as String
              : response.statusCode == 429
              ? 'Too many requests. Please wait a minute.'
              : 'The request could not be completed.',
        );
      }
      return data as Json;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Cannot reach the research service. Check the connection and try again.',
      );
    }
  }

  Uri evidenceUri(Evidence source) => source.documentId != null
      ? uri(
          '/api/documents/${source.documentId}/file',
        ).replace(fragment: 'page=${source.pdfPage ?? 1}')
      : Uri.parse(source.url);

  void close() => _client.close();
}
