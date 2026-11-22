import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Katalog lädt aus dem App-Paket (offline)', () async {
    final catalog = await loadCatalog();
    expect(catalog.version, 1);
    expect(
      catalog.coreQuestions(LifeArea.work, Perspective.situation).first.id,
      'q.work.situation.1',
    );
    expect(catalog.question('q.entry.open'), isNotNull);
  });

  test('fehlerhafter Katalog wird abgewiesen', () {
    expect(
      () => parseCatalog('{"version": 1, "questions": [], "options": []}'),
      throwsA(isA<CatalogLoadException>()),
    );
  });
}
