import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbitflame/data/models/models.dart';
import 'package:orbitflame/data/repositories/research_repository.dart';
import 'package:orbitflame/data/services/api_client.dart';
import 'package:orbitflame/main.dart';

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
          summary: 'BASS investigated the burning and extinction characteristics of solid fuel in microgravity with detailed airflow measurements.',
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
          summary: 'FLEX investigated isolated droplet combustion and extinction behavior across diverse fuels in microgravity.',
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
          summary: 'SPICE studied soot inception and smoke points of laminar gas diffusion flames in microgravity.',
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
          summary: 'ACME focused on flame design, electric field effects, and emission reductions.',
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

void main() {
  testWidgets('OrbitFlameApp renders design shell, toggles sidebar, and handles scroll visibility',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final testRepo = TestResearchRepository();

    await tester.pumpWidget(
      OrbitFlameApp(repository: testRepo),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Design 1: Sidebar expanded
    expect(find.text('OrbitFlame'), findsWidgets);
    expect(find.text('MENU'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Saved Papers'), findsOneWidget);
    expect(find.text('Latest Seen Papers'), findsOneWidget);
    expect(find.text('All researches'), findsOneWidget);
    expect(find.text('BASS'), findsWidgets);

    // Design 2: Shrink sidebar
    await tester.tap(find.byIcon(Icons.view_sidebar_outlined));
    await tester.pumpAndSettle();

    // Verify sidebar is shrunk (MENU label disappears in icon rail)
    expect(find.text('MENU'), findsNothing);

    // Expand sidebar back
    await tester.tap(find.byIcon(Icons.view_sidebar_outlined));
    await tester.pumpAndSettle();
    expect(find.text('MENU'), findsOneWidget);

    // Design 3: When screen is scrolled
    await tester.drag(find.text('Saved Papers'), const Offset(0, -350));
    await tester.pumpAndSettle();

    // Top section & right panel are hidden when scrolled
    expect(find.text('Saved Papers'), findsNothing);
    expect(find.text('Latest Seen Papers'), findsNothing);

    // Reset scroll to top via floating button
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();

    // When scroll resets to top, elements reappear
    expect(find.text('Saved Papers'), findsOneWidget);
    expect(find.text('Latest Seen Papers'), findsOneWidget);
  });
}
