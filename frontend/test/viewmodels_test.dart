import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbitflame/data/models/models.dart';
import 'package:orbitflame/data/repositories/research_repository.dart';
import 'package:orbitflame/data/services/api_client.dart';
import 'package:orbitflame/viewmodels/viewmodels.dart';

class MockResearchRepository implements ResearchRepository {
  List<RankedStudy> mockInvestigations = [];
  DocumentsResponse mockDocuments = const DocumentsResponse(
    documents: [],
    passages: 42,
  );
  Json mockComparison = {'rows': []};
  Explanation mockExplanation = const Explanation(
    mode: 'ai_rag',
    status: 'Test status',
    sections: [],
    sources: [],
  );
  List<FlexRecord> mockFlex = [];

  bool throwError = false;

  @override
  ApiClient get apiClient => ApiClient();

  @override
  Future<List<RankedStudy>> getInvestigations({
    String topic = 'all',
    String fuelFamily = '',
    String query = '',
    String material = '',
  }) async {
    if (throwError) throw Exception('Failed to fetch investigations');
    return mockInvestigations;
  }

  @override
  Future<DocumentsResponse> getDocuments() async {
    if (throwError) throw Exception('Failed to fetch documents');
    return mockDocuments;
  }

  @override
  Future<Json> compareInvestigations({
    required List<String> investigationIds,
    required String researchTopic,
  }) async {
    if (throwError) throw Exception('Failed to compare');
    return mockComparison;
  }

  @override
  Future<Explanation> explainComparison({
    required List<String> investigationIds,
    required String researchTopic,
  }) async {
    if (throwError) throw Exception('Failed to explain');
    return mockExplanation;
  }

  @override
  Future<Explanation> askQuestion({
    required String question,
    required List<String> investigationIds,
  }) async {
    if (throwError) throw Exception('Failed to ask question');
    return mockExplanation;
  }

  @override
  Future<List<FlexRecord>> getFlexExperiments() async {
    if (throwError) throw Exception('Failed to fetch flex records');
    return mockFlex;
  }
}

Study createSampleStudy(
  String id,
  String shortName, {
  String fuelFamily = 'solid',
}) {
  return Study(
    id: id,
    shortName: shortName,
    title: '$shortName Title',
    doi: '10.1000/$id',
    fuelFamily: fuelFamily,
    summary: '$shortName summary description',
    dataAvailability: 'Public',
    researchTopics: const ['material_flammability'],
    materials: const ['PMMA'],
    variables: const ['pressure'],
    measurementTypes: const ['flame_spread'],
    csvFields: const ['time', 'spread_rate'],
    limitations: const ['Limited chamber size'],
    evidence: const [
      Evidence(
        id: 'ev-1',
        title: 'Evidence 1',
        url: 'https://example.com/ev1',
        location: 'Page 12',
        text: 'Sample evidence text',
      ),
    ],
    csvRowCount: 10,
  );
}

class DelayedComparisonRepository extends MockResearchRepository {
  final pending = Completer<Explanation>();
  @override
  Future<Explanation> explainComparison({
    required List<String> investigationIds,
    required String researchTopic,
  }) => pending.future;
}

void main() {
  test('changing comparison invalidates an in-flight explanation', () async {
    final repo = DelayedComparisonRepository();
    final bloc = ComparisonBloc(repository: repo);
    bloc.add(
      const ExplainComparison(
        investigationIds: ['s1', 's2'],
        researchTopic: 'all',
      ),
    );
    await Future<void>.delayed(Duration.zero);
    bloc.add(
      const CompareStudies(
        investigationIds: ['s1', 's3'],
        researchTopic: 'all',
      ),
    );
    await Future<void>.delayed(Duration.zero);
    repo.pending.complete(repo.mockExplanation);
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.explanation, isNull);
    expect(bloc.state.answering, isFalse);
    await bloc.close();
  });

  group('NavigationCubit Tests', () {
    test('initial page is 0', () {
      final cubit = NavigationCubit();
      expect(cubit.state, 0);
      cubit.close();
    });

    test('setPage updates state', () {
      final cubit = NavigationCubit();
      cubit.setPage(2);
      expect(cubit.state, 2);
      cubit.setPage(4);
      expect(cubit.state, 4);
      cubit.close();
    });
  });

  group('SelectionBloc Tests', () {
    late SelectionBloc bloc;

    setUp(() {
      bloc = SelectionBloc();
    });

    tearDown(() {
      bloc.close();
    });

    test('initial state is empty', () {
      expect(bloc.state.count, 0);
      expect(bloc.state.selectedStudies, isEmpty);
    });

    test('ToggleStudySelection adds and removes study', () async {
      final s1 = createSampleStudy('s1', 'BASS');
      bloc.add(ToggleStudySelection(s1));
      await expectLater(
        bloc.stream,
        emits(
          predicate<SelectionState>(
            (state) => state.count == 1 && state.isSelected('s1'),
          ),
        ),
      );

      bloc.add(ToggleStudySelection(s1));
      await expectLater(
        bloc.stream,
        emits(
          predicate<SelectionState>(
            (state) => state.count == 0 && !state.isSelected('s1'),
          ),
        ),
      );
    });

    test('cannot select more than 3 studies', () async {
      final s1 = createSampleStudy('s1', 'BASS');
      final s2 = createSampleStudy('s2', 'FLEX');
      final s3 = createSampleStudy('s3', 'SPICE');
      final s4 = createSampleStudy('s4', 'ACME');

      bloc.add(ToggleStudySelection(s1));
      bloc.add(ToggleStudySelection(s2));
      bloc.add(ToggleStudySelection(s3));
      bloc.add(ToggleStudySelection(s4));

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<SelectionState>(
            (state) =>
                state.count == 3 &&
                state.noticeMessage == 'Select up to three investigations.',
          ),
        ),
      );
    });

    test('ClearSelection resets selected studies', () async {
      final s1 = createSampleStudy('s1', 'BASS');
      bloc.add(ToggleStudySelection(s1));
      bloc.add(const ClearSelection());

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<SelectionState>((state) => state.count == 0)),
      );
    });
  });

  group('ExplorerBloc Tests', () {
    late MockResearchRepository mockRepo;
    late ExplorerBloc bloc;

    setUp(() {
      mockRepo = MockResearchRepository();
      bloc = ExplorerBloc(repository: mockRepo);
    });

    tearDown(() {
      bloc.close();
    });

    test('initial state has loading true', () {
      expect(bloc.state.loading, isTrue);
      expect(bloc.state.topic, 'all');
    });

    test('LoadInvestigations populates studies and catalog', () async {
      final study = createSampleStudy('s1', 'BASS');
      final ranked = RankedStudy(
        study: study,
        topicMatch: true,
        reasons: const ['Matches topic'],
      );
      mockRepo.mockInvestigations = [ranked];

      bloc.add(const LoadInvestigations());

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<ExplorerState>(
            (state) =>
                !state.loading &&
                state.studies.length == 1 &&
                state.catalog.length == 1,
          ),
        ),
      );
    });

    test('ChangeTopic updates topic and reloads', () async {
      bloc.add(const ChangeTopic('suppression'));

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<ExplorerState>((state) => state.topic == 'suppression'),
        ),
      );
    });

    test('ResetFilters resets all filters', () async {
      bloc.add(const ChangeTopic('suppression'));
      bloc.add(const ChangeFuelFamily('solid'));
      bloc.add(const ResetFilters());

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<ExplorerState>(
            (state) =>
                state.topic == 'all' &&
                state.fuelFamily.isEmpty &&
                state.searchQuery.isEmpty,
          ),
        ),
      );
    });
  });

  group('AssistantBloc Tests', () {
    late MockResearchRepository mockRepo;
    late AssistantBloc bloc;

    setUp(() {
      mockRepo = MockResearchRepository();
      bloc = AssistantBloc(repository: mockRepo);
    });

    tearDown(() {
      bloc.close();
    });

    test('short question returns validation error', () async {
      bloc.add(const AskQuestion(question: 'Short', investigationIds: []));

      await expectLater(
        bloc.stream,
        emits(
          predicate<AssistantState>(
            (state) =>
                state.answerError ==
                'Please enter a question of at least eight characters.',
          ),
        ),
      );
    });

    test('valid question gets answered', () async {
      bloc.add(
        const AskQuestion(
          question: 'What is microgravity combustion?',
          investigationIds: ['s1'],
        ),
      );

      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<AssistantState>(
            (state) => !state.answering && state.answer != null,
          ),
        ),
      );
    });
  });
}
