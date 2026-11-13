import '../models/models.dart';
import '../services/api_client.dart';
import 'research_repository.dart';

class ResearchRepositoryImpl implements ResearchRepository {
  final ApiClient _apiClient;

  ResearchRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  @override
  ApiClient get apiClient => _apiClient;

  @override
  Future<List<RankedStudy>> getInvestigations({
    String topic = 'all',
    String fuelFamily = '',
    String query = '',
    String material = '',
  }) async {
    final queryParams = <String, String>{
      'topic': topic,
      'fuelFamily': fuelFamily,
      'q': query.trim(),
      'material': material,
    };

    final result = await _apiClient.get('/api/investigations', queryParams);
    final rawList = result['investigations'] as List? ?? [];
    return rawList
        .map((s) => RankedStudy.fromJson(s as Json))
        .toList();
  }

  @override
  Future<DocumentsResponse> getDocuments() async {
    final result = await _apiClient.get('/api/documents');
    return DocumentsResponse.fromJson(result);
  }

  @override
  Future<Json> compareInvestigations({
    required List<String> investigationIds,
    required String researchTopic,
  }) async {
    return await _apiClient.post('/api/compare', {
      'investigationIds': investigationIds,
      'researchTopic': researchTopic,
    });
  }

  @override
  Future<Explanation> explainComparison({
    required List<String> investigationIds,
    required String researchTopic,
  }) async {
    final result = await _apiClient.post('/api/explain', {
      'investigationIds': investigationIds,
      'researchTopic': researchTopic,
    });
    return Explanation.fromJson(result);
  }

  @override
  Future<Explanation> askQuestion({
    required String question,
    required List<String> investigationIds,
  }) async {
    final result = await _apiClient.post('/api/ask', {
      'question': question.trim(),
      'investigationIds': investigationIds,
    });
    return Explanation.fromJson(result);
  }

  @override
  Future<List<FlexRecord>> getFlexExperiments() async {
    final result = await _apiClient.get('/api/experiments/flex');
    final rawRecords = result['records'] as List? ?? [];
    return rawRecords
        .map((r) => FlexRecord.fromJson(r as Json))
        .toList();
  }
}

