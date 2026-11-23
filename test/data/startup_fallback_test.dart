// Die App startet auch, wenn die Reflexionsdatenbank nicht geöffnet werden
// kann (S3: die bisherigen Funktionen hängen noch nicht von ihr ab).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/data/repositories/reflection_repository.dart';
import 'package:mein_lebensplan/app_bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'ohne Speicherort (Plattformkanal fehlt) → Platzhalter-Repository',
    () async {
      final repo = await openReflectionRepository(
        () async => throw const FileSystemException('kein Speicherort'),
      );
      expect(repo, isA<UnavailableReflectionRepository>());
      // Löschen bleibt gefahrlos möglich (Profil „Alle Angaben zurücksetzen“).
      await repo.deleteAll();
    },
  );
}
