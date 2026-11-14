import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orbitflame/viewmodels/library/library_cubit.dart';
import 'package:orbitflame/data/models/models.dart';
import 'viewmodels_test.dart' show createSampleStudy;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'bookmarks and exact highlight provenance survive a fresh library instance',
    () async {
      final first = LibraryCubit();
      final study = createSampleStudy('PSI-69', 'FLEX');
      await first.toggleBookmark(study);
      const source = Evidence(
        id: 'flex:p26:c1',
        title: 'FLEX',
        url: 'https://ntrs.nasa.gov/citations/20150023456',
        location: 'PDF page 26',
        text: 'Selected sentence.',
        documentId: 'flex',
        pdfPage: 26,
        regions: [
          {'x': 20.0, 'y': 40.0, 'width': 100.0, 'height': 12.0},
        ],
      );
      await first.highlight(source);
      await first.highlight(source);
      await first.search('oxygen and airflow');
      await first.search('oxygen and airflow');
      await first.close();
      final second = LibraryCubit();
      await second.search('next search');
      expect(second.state.saved(study.id), isTrue);
      expect(second.state.highlights.length, 1);
      expect(second.state.highlights.single.regions.single['x'], 20.0);
      expect(second.state.highlights.single.pdfPage, 26);
      expect(second.state.history.length, 2);
      expect(second.state.history.first.title, 'next search');
      await second.toggleBookmark(study);
      expect(second.state.bookmarks, isEmpty);
      await second.close();
    },
  );
}
