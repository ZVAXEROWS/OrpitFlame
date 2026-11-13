import '../models/models.dart';
import '../services/api_client.dart';

abstract class ResearchRepository {
  ApiClient get apiClient;

  Future<List<RankedStudy>> getInvestigations({
    String topic = 'all',
    String fuelFamily = '',
    String query = '',
    String material = '',
  });

  Future<DocumentsResponse> getDocuments();

  Future<Json> compareInvestigations({
    required List<String> investigationIds,
    required String researchTopic,
  });

  Future<Explanation> explainComparison({
    required List<String> investigationIds,
    required String researchTopic,
  });

  Future<Explanation> askQuestion({
    required String question,
    required List<String> investigationIds,
  });

  Future<List<FlexRecord>> getFlexExperiments();
}

