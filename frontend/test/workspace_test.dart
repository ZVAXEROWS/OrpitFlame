import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:orbitflame/main.dart';
import 'package:orbitflame/services/api_client.dart';

void main() {
  final catalog =
      (jsonDecode(File('../data/investigations.json').readAsStringSync())
              as Map<String, dynamic>)['investigations']
          as List;

  ApiClient fixture() => ApiClient(
    baseUrl: 'http://localhost:5050',
    client: MockClient((request) async {
      Object response;
      if (request.url.path == '/api/documents') {
        response = {'documents': [], 'passages': 81};
      } else if (request.url.path == '/api/compare') {
        final ids =
            (jsonDecode(request.body) as Map)['investigationIds'] as List;
        response = {
          'investigations': catalog
              .where((s) => ids.contains(s['id']))
              .toList(),
          'rows': [
            {
              'label': 'Research objective',
              'values': ids.map((id) => ['Reviewed study scope']).toList(),
            },
          ],
        };
      } else {
        final topic = request.url.queryParameters['topic'] ?? 'all';
        response = {
          'investigations': topic == 'detection'
              ? []
              : catalog
                    .map(
                      (s) => {
                        'study': s,
                        'topicMatch': true,
                        'reasons': ['Source-backed study relevance.'],
                      },
                    )
                    .toList(),
        };
      }
      return http.Response(
        jsonEncode(response),
        200,
        headers: {'content-type': 'application/json'},
      );
    }),
  );

  testWidgets('select two real studies and open the backend comparison', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = fixture();
    addTearDown(api.close);
    await tester.pumpWidget(OrbitFlameApp(api: api));
    await tester.pumpAndSettle();
    expect(find.text('Explore investigations'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      final button = find.widgetWithText(OutlinedButton, 'Compare').first;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    final compare = find.widgetWithText(FilledButton, 'Compare selected');
    expect(tester.widget<FilledButton>(compare).onPressed, isNotNull);
    await tester.tap(compare);
    await tester.pumpAndSettle();
    expect(find.text('Compare investigations'), findsWidgets);
    expect(find.text('Research objective'), findsOneWidget);
    expect(find.text('Explain this comparison'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('detection coverage gap is explicit, including at mobile width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = fixture();
    addTearDown(api.close);
    await tester.pumpWidget(OrbitFlameApp(api: api));
    await tester.pumpAndSettle();
    final detection = find.widgetWithText(ChoiceChip, 'Fire detection');
    await tester.ensureVisible(detection);
    await tester.tap(detection);
    await tester.pumpAndSettle();
    expect(find.text('A research gap, not a guessed answer.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
