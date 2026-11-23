// Migration der bisherigen Daten (P4), vollständiges Zurücksetzen und
// wiederholter App-Start (Freigabe S3, Punkte 2 und 3).
//
// Ein „App-Start“ ist hier `bootstrapApp` mit derselben SharedPreferences-
// Instanz und derselben Datenbankdatei, also genau der Startpfad aus
// `main.dart` ohne Oberfläche.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/app_bootstrap.dart';
import 'package:mein_lebensplan/data/full_reset.dart';
import 'package:mein_lebensplan/data/reflection/stored_models.dart';
import 'package:mein_lebensplan/main.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bestand einer älteren App-Version.
Map<String, Object> _oldAppData() => {
  'local_state.compass_value': 'Freiheit',
  'local_state.compass_need': 'Ruhe',
  'local_state.compass_wish': 'Mehr Zeit',
  'local_state.interested_paths': <String>['entschleunigung'],
  'local_state.observations': <String>[
    jsonEncode({
      'id': 'obs-1',
      'text': 'Abendspaziergang tat gut',
      'createdAt': '2026-09-01T18:00:00.000',
      'sourceId': null,
      'sourceLabel': null,
    }),
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late String dbPath;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('migration');
    dbPath = '${dir.path}/reflection/reflection.db';
  });
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  Future<AppBootstrap> start() async => bootstrapApp(
    prefs: await SharedPreferences.getInstance(),
    databasePath: () async => dbPath,
  );

  test(
    'Migration → Zurücksetzen → Neustart: keine alten Daten kehren zurück',
    () async {
      SharedPreferences.setMockInitialValues(_oldAppData());

      // 1. Start: alte Daten werden in die Datenbank übernommen.
      var boot = await start();
      var legacy = await boot.reflection.legacy();
      expect(legacy.valueLabel, 'Freiheit');
      expect(legacy.needLabel, 'Ruhe');
      expect(legacy.wishLabel, 'Mehr Zeit');
      expect(legacy.interestedPaths, {'entschleunigung'});
      expect(legacy.observations.single.text, 'Abendspaziergang tat gut');

      // Auch neue Reflexionsdaten sind vorhanden.
      await boot.reflection.setLifeSituation(
        LifeSituationType.care,
        active: true,
      );

      // 2. Nutzer setzt alle Angaben zurück.
      await FullReset(boot.localState, boot.reflection).run();
      await boot.reflection.close();

      // 3. Neustart.
      boot = await start();
      legacy = await boot.reflection.legacy();
      expect(legacy.valueLabel, isNull);
      expect(legacy.observations, isEmpty);
      expect(legacy.interestedPaths, isEmpty);
      expect(await boot.reflection.lifeSituations(), isEmpty);
      expect((await boot.localState.loadOnboarding()).value, isNull);
      expect(await boot.localState.loadObservations(), isEmpty);
      expect(await boot.localState.loadInterestedPaths(), isEmpty);

      // Kein bisheriger Schlüssel ist übrig geblieben.
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((k) => k.startsWith('local_state.')),
        isEmpty,
      );
      await boot.reflection.close();
    },
  );

  test('Abbruch mitten im Zurücksetzen: der nächste Start schließt es ab, '
      'bevor etwas importiert wird', () async {
    SharedPreferences.setMockInitialValues(_oldAppData());
    var boot = await start();
    await boot.reflection.addBringAlong(
      BringAlongItem(
        id: 'b1',
        text: 'Geduld',
        group: 'strengths',
        createdAt: DateTime(2026),
      ),
    );

    // Nur die Markierung ist gesetzt, dann „stürzt die App ab“.
    await boot.localState.setResetPending(true);
    await boot.reflection.close();

    boot = await start();
    expect((await boot.reflection.legacy()).observations, isEmpty);
    expect(await boot.reflection.bringAlong(), isEmpty);
    expect(await boot.localState.loadObservations(), isEmpty);
    expect(await boot.localState.isResetPending(), isFalse);
    await boot.reflection.close();
  });

  test('wiederholter Start: keine Duplikate, neue Daten bleiben unberührt, '
      'Änderungen im Altbestand werden übernommen', () async {
    SharedPreferences.setMockInitialValues(_oldAppData());
    var boot = await start();
    // Neue Reflexionsdaten nach der ersten Migration.
    await boot.reflection.setLifeSituation(
      LifeSituationType.retirement,
      active: true,
    );
    await boot.reflection.addBringAlong(
      BringAlongItem(
        id: 'b1',
        text: 'Geduld',
        group: 'strengths',
        createdAt: DateTime(2026),
      ),
    );
    await boot.reflection.saveInsight(
      StoredInsight(
        id: 'i1',
        type: 'F',
        status: InsightStatus.confirmed,
        text: 'Ruhe ist mir wichtig.',
        basisAnswerIds: const [],
        createdAt: DateTime(2026),
      ),
    );
    final exportAfterFirst = await boot.reflection.exportAll();
    await boot.reflection.close();

    for (var i = 0; i < 3; i++) {
      boot = await start();
      final legacy = await boot.reflection.legacy();
      expect(legacy.observations, hasLength(1), reason: 'Start ${i + 2}');
      expect(legacy.interestedPaths, hasLength(1));
      expect(await boot.reflection.bringAlong(), hasLength(1));
      expect(await boot.reflection.insights(), hasLength(1));
      expect((await boot.reflection.lifeSituations()).single.active, isTrue);
      await boot.reflection.close();
    }

    // Die Datenbank ist nach wiederholten Starts inhaltlich unverändert
    // (bis auf den Zeitstempel des Abgleichs).
    boot = await start();
    String withoutTimes(String export) => export
        .replaceAll(RegExp(r'"synced_at": \d+'), '')
        .replaceAll(RegExp(r'"createdAt": "[^"]+"'), '')
        .replaceAll(RegExp(r'"checksum": "[0-9a-f]+"'), '');
    expect(
      withoutTimes(await boot.reflection.exportAll()),
      withoutTimes(exportAfterFirst),
    );

    // Eine neue Beobachtung im Altbestand wird ohne Duplikat übernommen.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('local_state.observations', [
      ...prefs.getStringList('local_state.observations')!,
      jsonEncode({
        'id': 'obs-2',
        'text': 'Früher schlafen gehen',
        'createdAt': '2026-09-02T22:00:00.000',
        'sourceId': null,
        'sourceLabel': null,
      }),
    ]);
    await boot.reflection.close();
    boot = await start();
    expect((await boot.reflection.legacy()).observations.map((o) => o.id), [
      'obs-1',
      'obs-2',
    ]);
    await boot.reflection.close();
  });

  testWidgets('„Alle Angaben zurücksetzen“ im Profil löst das vollständige '
      'Zurücksetzen aus', (tester) async {
    final recorder = _RecordingReset();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [fullResetProvider.overrideWithValue(recorder)],
        child: const MeinLebensplanApp(),
      ),
    );
    await tester.pumpAndSettle();
    // Ohne Kompass startet die App im Onboarding; Profil direkt öffnen.
    final router = tester
        .widget<MaterialApp>(find.byType(MaterialApp))
        .routerConfig!;
    (router as dynamic).go('/profile');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Alle Angaben zurücksetzen'));
    await tester.tap(find.text('Alle Angaben zurücksetzen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zurücksetzen'));
    await tester.pumpAndSettle();
    expect(recorder.runs, 1);
  });
}

final class _RecordingReset implements FullReset {
  int runs = 0;

  @override
  Future<void> run() async => runs++;

  @override
  Future<bool> completeIfPending() async => false;
}
