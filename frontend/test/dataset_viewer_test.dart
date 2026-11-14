import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orbitflame/data/models/evidence.dart';
import 'package:orbitflame/data/services/api_client.dart';
import 'package:orbitflame/viewmodels/library/library_cubit.dart';
import 'package:orbitflame/views/widgets/dataset_viewer.dart';

void main() {
  test('table and asset provenance survives serialization', () {
    const source = Evidence(
      id: 'row',
      title: 'SAME',
      url: 'https://psi.nasa.gov',
      location: 'Source row 2',
      text: '~2.5',
      datasetId: 'PSI-102',
      sourceRow: 2,
      assetId: 'original',
    );
    expect(Evidence.fromJson(source.toJson()), source);
  });
  testWidgets('source table preserves strings and saves the exact row', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final library = LibraryCubit();
    final api = ApiClient(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({
            'dataset': {
              'study': 'same',
              'source_url': 'https://psi.nasa.gov',
              'column_mapping': {'material': 'Material', 'value': 'Value'},
              'notes': ['Source strings retained'],
              'records': [
                {
                  'record_id': 'PSI-102:csv:2',
                  'source_row': 2,
                  'material': 'Teflon',
                  'value': '~2.5',
                },
                {
                  'record_id': 'PSI-102:csv:3',
                  'source_row': 3,
                  'material': 'Kapton',
                  'value': '',
                },
              ],
            },
            'assets': [],
          }),
          200,
        ),
      ),
    );
    await tester.pumpWidget(
      BlocProvider.value(
        value: library,
        child: MaterialApp(
          home: DatasetViewer(
            source: const Evidence(
              id: 'row',
              title: 'SAME source table',
              url: 'https://psi.nasa.gov',
              location: 'Source row 2',
              text: '',
              datasetId: 'PSI-102',
              sourceRow: 2,
            ),
            api: api,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('~2.5'), findsOneWidget);
    expect(find.text('Not listed'), findsOneWidget);
    await tester.tap(find.text('2').first);
    await tester.pumpAndSettle();
    expect(find.text('Value: ~2.5'), findsOneWidget);
    await tester.tap(find.text('Save this row'));
    await tester.pumpAndSettle();
    expect(library.state.highlights.single.datasetId, 'PSI-102');
    expect(library.state.highlights.single.sourceRow, 2);
    expect(library.state.highlights.single.text, contains('~2.5'));
    expect(tester.takeException(), isNull);
    api.close();
    await library.close();
  });
}
