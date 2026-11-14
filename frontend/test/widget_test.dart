import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:orbitflame/viewmodels/viewmodels.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orbitflame/data/models/models.dart';
import 'package:orbitflame/data/repositories/research_repository.dart';
import 'package:orbitflame/data/services/api_client.dart';
import 'package:orbitflame/main.dart';
import 'package:orbitflame/views/widgets/evidence_dialog.dart';

class TestResearchRepository implements ResearchRepository {
  @override
  ApiClient get apiClient => ApiClient();

  @override
  Future<List<RankedStudy>> getInvestigations({
    String topic = 'all',
    String fuelFamily = '',
    String query = '',
    String material = '',
  }) async {
    return [
      RankedStudy(
        study: const Study(
          id: 'bass',
          shortName: 'BASS',
          title: 'Burning and Suppression of Solids',
          doi: '10.1000/bass',
          fuelFamily: 'solid',
          summary:
              'BASS investigated the burning and extinction characteristics of solid fuel in microgravity with detailed airflow measurements.',
          dataAvailability: 'Public',
          researchTopics: ['material_flammability', 'suppression'],
          materials: ['PMMA'],
          variables: ['flow duct velocity'],
          measurementTypes: ['flame spread rate'],
          csvFields: ['time_s', 'flame_position_mm'],
          limitations: ['Limited air flow rates'],
          evidence: [],
          csvRowCount: 120,
        ),
        topicMatch: true,
        reasons: ['Direct investigation of solid fuel extinction'],
      ),
      RankedStudy(
        study: const Study(
          id: 'flex',
          shortName: 'FLEX',
          title: 'Flame Extinction Experiment',
          doi: '10.1000/flex',
          fuelFamily: 'droplet',
          summary:
              'FLEX investigated isolated droplet combustion and extinction behavior across diverse fuels in microgravity.',
          dataAvailability: 'Public',
          researchTopics: ['material_flammability', 'suppression'],
          materials: ['Heptane', 'Methanol'],
          variables: ['droplet diameter'],
          measurementTypes: ['burning rate'],
          csvFields: ['time_s', 'diameter_mm'],
          limitations: ['Contamination in needles'],
          evidence: [],
          csvRowCount: 200,
        ),
        topicMatch: true,
        reasons: ['Direct droplet burning measurements'],
      ),
      RankedStudy(
        study: const Study(
          id: 'spice',
          shortName: 'SPICE',
          title: 'Smoke Point In Co-flow Experiment',
          doi: '10.1000/spice',
          fuelFamily: 'gas_jet',
          summary:
              'SPICE studied soot inception and smoke points of laminar gas diffusion flames in microgravity.',
          dataAvailability: 'Public',
          researchTopics: ['smoke_formation'],
          materials: ['Ethylene', 'Methane'],
          variables: ['fuel flow rate'],
          measurementTypes: ['soot emission'],
          csvFields: ['flow_sccm', 'soot_fraction'],
          limitations: ['Radiative loss interference'],
          evidence: [],
          csvRowCount: 80,
        ),
        topicMatch: true,
        reasons: ['Soot and smoke point evaluation'],
      ),
      RankedStudy(
        study: const Study(
          id: 'acme',
          shortName: 'ACME',
          title: 'Advanced Combustion via Microgravity Experiments',
          doi: '10.1000/acme',
          fuelFamily: 'gas_jet',
          summary:
              'ACME focused on flame design, electric field effects, and emission reductions.',
          dataAvailability: 'Public',
          researchTopics: ['material_flammability', 'suppression'],
          materials: ['Methane'],
          variables: ['electric potential'],
          measurementTypes: ['emission spectra'],
          csvFields: ['voltage_kv', 'flame_height_mm'],
          limitations: ['High voltage noise'],
          evidence: [],
          csvRowCount: 150,
        ),
        topicMatch: true,
        reasons: ['Broad gas flame suppression study'],
      ),
    ];
  }

  @override
  Future<DocumentsResponse> getDocuments() async {
    return const DocumentsResponse(
      documents: [
        ResearchDocument(
          id: 'bass_report',
          title: 'BASS Final Report',
          sourceUrl: 'https://example.com/bass.pdf',
          investigationIds: ['bass'],
        ),
      ],
      passages: 150,
    );
  }

  @override
  Future<Json> compareInvestigations({
    required List<String> investigationIds,
    required String researchTopic,
  }) async {
    return {
      'rows': [
        {
          'label': 'Fuel Family',
          'values': [
            ['Solid fuel'],
            ['Liquid droplets'],
          ],
        },
      ],
    };
  }

  @override
  Future<Explanation> explainComparison({
    required List<String> investigationIds,
    required String researchTopic,
  }) async {
    return const Explanation(
      mode: 'curated',
      status: 'Curated synthesis',
      sections: [
        ExplanationSection(
          heading: 'Overview',
          text: 'Comparison of solid vs droplet burning in microgravity.',
          evidenceIds: [],
        ),
      ],
      sources: [],
    );
  }

  @override
  Future<Explanation> askQuestion({
    required String question,
    required List<String> investigationIds,
  }) async {
    return const Explanation(
      mode: 'ai_rag',
      status: 'Document-grounded answer',
      sections: [
        ExplanationSection(
          heading: 'Findings',
          text: 'The findings indicate distinct soot generation regimes.',
          evidenceIds: [],
        ),
      ],
      sources: [],
    );
  }

  @override
  Future<List<FlexRecord>> getFlexExperiments() async {
    return const [
      FlexRecord(
        recordId: 'flex-01',
        reportTestId: 'Test 1',
        fuel: 'Methanol',
        pressureMmhg: 760,
        initialDiameterMm: 2.5,
        burningRateConstantMm2s: 0.45,
        testEndRaw: 'Extinction',
        sourceReportUrl: 'https://example.com/flex.pdf',
        pdfPage: 25,
        raw: {},
      ),
    ];
  }
}

class QuestionResultRepository extends TestResearchRepository {
  @override
  Future<List<RankedStudy>> getInvestigations({
    String topic = 'all',
    String fuelFamily = '',
    String query = '',
    String material = '',
  }) async {
    final catalog = await super.getInvestigations();
    if (query.isEmpty) return catalog;
    final study = catalog.firstWhere((r) => r.study.shortName == 'FLEX').study;
    final foma = query.toLowerCase().contains('foma');
    return [
      RankedStudy(
        study: study,
        topicMatch: true,
        reasons: const ['Relevant evidence'],
        matches: [
          Evidence(
            id: foma ? 'foma' : 'contamination',
            title: 'Original FLEX report',
            url: 'https://example.com/flex.pdf',
            location: foma ? 'PDF page 9' : 'PDF page 22',
            text: foma
                ? 'FOMA is the Fuel and Oxidizer Mixing Apparatus.'
                : 'The fuel needle had contamination from its conformal coating.',
          ),
        ],
      ),
    ];
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'OrbitFlameApp renders design shell, toggles sidebar, and handles scroll visibility',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1300, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final testRepo = TestResearchRepository();

      await tester.pumpWidget(OrbitFlameApp(repository: testRepo));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Design 1: Sidebar expanded
      expect(find.text('OrbitFlame'), findsWidgets);
      expect(find.text('MENU'), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Saved Papers'), findsWidgets);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('All researches'), findsOneWidget);
      expect(find.text('BASS'), findsWidgets);

      // Design 2: Shrink sidebar
      await tester.tap(find.byTooltip('Toggle sidebar'));
      await tester.pumpAndSettle();

      // Verify sidebar is shrunk (MENU label disappears in icon rail)
      expect(find.text('MENU'), findsNothing);

      // Expand sidebar back
      await tester.tap(find.byTooltip('Toggle sidebar'));
      await tester.pumpAndSettle();
      expect(find.text('MENU'), findsOneWidget);

      // Design 3: When screen is scrolled
      await tester.drag(
        find.byKey(const Key('workspace-scroll')),
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();

      // Top section & right panel are hidden when scrolled
      expect(find.text('Your latest highlight'), findsNothing);
      expect(find.text('History'), findsNothing);

      // Reset scroll to top via floating button
      await tester.tap(find.byIcon(Icons.arrow_upward));
      await tester.pumpAndSettle();

      // When scroll resets to top, elements reappear
      expect(find.text('Saved Papers'), findsWidgets);
      expect(find.text('History'), findsOneWidget);
    },
  );
  testWidgets(
    'overview slides upward and history exits right before being removed',
    (tester) async {
      tester.view.physicalSize = const Size(1300, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        OrbitFlameApp(repository: TestResearchRepository()),
      );
      await tester.pumpAndSettle();
      final fullWidth = tester
          .getSize(find.byKey(const Key('history-reveal')))
          .width;
      final context = tester.element(find.byKey(const Key('workspace-scroll')));
      context.read<ExplorerBloc>().add(const ChangeSearchQuery('oxygen'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final translation = tester
          .widget<FractionalTranslation>(
            find.byKey(const Key('overview-slide')),
          )
          .translation;
      expect(translation.dy, lessThan(0));
      expect(translation.dy, greaterThan(-1));
      final width = tester
          .getSize(find.byKey(const Key('history-reveal')))
          .width;
      expect(width, greaterThan(0));
      expect(width, lessThan(fullWidth));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_upward));
      await tester.pumpAndSettle();
      expect(find.text('History'), findsOneWidget);
      expect(
        tester
            .widget<FractionalTranslation>(
              find.byKey(const Key('overview-slide')),
            )
            .translation,
        Offset.zero,
      );
    },
  );

  testWidgets(
    'topics support wheel and mouse drag without scrolling the workspace',
    (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        OrbitFlameApp(repository: TestResearchRepository()),
      );
      await tester.pumpAndSettle();
      final tabs = find.byKey(const Key('research-topic-scroll'));
      final controller = tester.widget<SingleChildScrollView>(tabs).controller!;
      expect(controller.position.maxScrollExtent, greaterThan(0));
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(tabs),
          scrollDelta: const Offset(0, 60),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(find.text('Your latest highlight'), findsOneWidget);
      controller.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.drag(
        tabs,
        const Offset(-100, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(find.text('Your latest highlight'), findsOneWidget);
    },
  );

  testWidgets(
    'Safety Insights has source-backed topics and keeps FLEX as a secondary view',
    (tester) async {
      tester.view.physicalSize = const Size(1300, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        OrbitFlameApp(repository: TestResearchRepository()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Safety Insights'));
      await tester.pumpAndSettle();
      expect(find.text('Inspect supporting sources'), findsWidgets);
      expect(find.text('Summarize this evidence'), findsOneWidget);
      await tester.tap(find.text('Fire detection'));
      await tester.pumpAndSettle();
      expect(
        find.text('Detector-performance evidence is missing'),
        findsOneWidget,
      );
      expect(find.text('Summarize this evidence'), findsNothing);
      await tester.ensureVisible(find.text('Open FLEX data'));
      await tester.tap(find.text('Open FLEX data'));
      await tester.pumpAndSettle();
      expect(find.text('FLEX measurement explorer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'details change with the question even when both results are FLEX',
    (tester) async {
      tester.view.physicalSize = const Size(1300, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        OrbitFlameApp(repository: QuestionResultRepository()),
      );
      await tester.pumpAndSettle();
      for (final item in const [
        (
          'What is FOMA?',
          'FOMA is the Fuel and Oxidizer Mixing Apparatus.',
          'The fuel needle had contamination from its conformal coating.',
        ),
        (
          'What caused fuel needle contamination?',
          'The fuel needle had contamination from its conformal coating.',
          'FOMA is the Fuel and Oxidizer Mixing Apparatus.',
        ),
      ]) {
        await tester.enterText(find.byType(TextField).first, item.$1);
        await tester.tap(find.byTooltip('Search research'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('View evidence').first);
        await tester.tap(find.text('View evidence').first);
        await tester.pumpAndSettle();
        final dialog = find.byType(EvidenceDialog);
        expect(
          find.descendant(of: dialog, matching: find.text(item.$1)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dialog, matching: find.text(item.$2)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dialog, matching: find.text(item.$3)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: dialog,
            matching: find.text('Study overview and general sources'),
          ),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('Close evidence'));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'search enters focused results, bookmarks work, and comparison selection is editable',
    (tester) async {
      tester.view.physicalSize = const Size(1300, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        OrbitFlameApp(repository: TestResearchRepository()),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).first,
        'oxygen and airflow',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('Your latest highlight'), findsNothing);
      await tester.tap(find.byTooltip('Bookmark paper').first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);
      await tester.tap(find.text('+ Compare').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Compare').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Compare selected'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose / replace papers'));
      await tester.pumpAndSettle();
      expect(find.text('Compare papers (2/3)'), findsOneWidget);
      await tester.tap(find.byType(CheckboxListTile).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply selection'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('dashboard and bookmark controls fit a narrow viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      OrbitFlameApp(repository: TestResearchRepository()),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('workspace-scroll')),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Bookmark paper'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
