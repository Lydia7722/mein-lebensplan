// S3: lokale Speicherung der Reflexionsdaten (ADR-018, ADR-019, Plan §6.4).

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/data/local/database_key.dart';
import 'package:mein_lebensplan/data/local/database_location.dart';
import 'package:mein_lebensplan/data/local/database_worker.dart';
import 'package:mein_lebensplan/data/local/reflection_schema.dart';
import 'package:mein_lebensplan/data/reflection/export_format.dart';
import 'package:mein_lebensplan/data/reflection/input_codec.dart';
import 'package:mein_lebensplan/data/reflection/session_condenser.dart';
import 'package:mein_lebensplan/data/reflection/stored_models.dart';
import 'package:mein_lebensplan/data/repositories/sqlite_reflection_repository.dart';
import 'package:mein_lebensplan/reflection/engine/engine.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';
import 'package:sqlite3/sqlite3.dart';

import '../reflection/fixtures.dart';

final class _FixedKey implements DatabaseKeyProvider {
  @override
  Future<DatabaseKey?> obtainKey() async =>
      DatabaseKey(Uint8List.fromList(List.filled(32, 7)));
}

void main() {
  final catalog = buildFixture();
  late Directory dir;
  late String path;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('reflection_db');
    path = '${dir.path}/$reflectionDirectoryName/$reflectionDatabaseFileName';
  });
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  /// Spielt eine kurze Sitzung und speichert jede Eingabe.
  Future<(String, Driver)> playSession(SqliteReflectionRepository repo) async {
    final sessionId = await repo.startSession();
    final d = Driver(catalog);
    Future<void> send(ReflectionInput input) async {
      d.send(input);
      await repo.appendInput(sessionId, input);
    }

    await send(const StartSession.direct(LifeArea.work));
    await send(AnswerGiven(d.questionId, optionIds: ['o.work.stable']));
    await send(
      AnswerGiven(
        d.questionId,
        optionIds: ['o.work.relief'],
        freeText: FreeText.fromUser('mehr Luft am Abend'),
      ),
    );
    return (sessionId, d);
  }

  test(
    'Eingabeprotokoll übersteht einen Neustart; der Zustand ist identisch',
    () async {
      var repo = await SqliteReflectionRepository.open(path: path);
      final (sessionId, d) = await playSession(repo);
      await repo.setSessionStatus(sessionId, SessionStatus.paused);
      await repo.close();

      repo = await SqliteReflectionRepository.open(path: path);
      final open = await repo.latestOpenSession();
      expect(open?.id, sessionId);
      expect(open?.status, SessionStatus.paused);
      final log = await repo.loadInputs(sessionId);
      final replayed = ReflectionEngine(catalog).replay(log);
      expect(replayed.state.askedQuestionIds, d.state.askedQuestionIds);
      expect(replayed.state.thread!.kern, d.state.thread!.kern);
      expect(
        (replayed.reaction as ShowOffer).options.map((o) => o.key),
        d.offer.options.map((o) => o.key),
      );
      await repo.close();
    },
  );

  test('Verdichtung: Antworten bleiben, Protokoll wird gelöscht, früherer '
      'Wissensstand steht der nächsten Sitzung zur Verfügung', () async {
    final repo = await SqliteReflectionRepository.open(path: path);
    final (sessionId, d) = await playSession(repo);
    await repo.condenseSession(
      sessionId,
      condenseSession(
        catalog,
        d.state,
        sessionId: sessionId,
        now: DateTime.now(),
      ),
      keepAnswers: true,
      finalStatus: SessionStatus.closed,
    );
    expect(await repo.loadInputs(sessionId), isEmpty);
    final answers = await repo.answers();
    expect(
      answers.map((a) => a.questionId),
      containsAll(['q.work.situation.1', 'q.work.needs.1']),
    );
    expect(
      answers.firstWhere((a) => a.questionId == 'q.work.needs.1').freeText,
      'mehr Luft am Abend',
    );
    expect(
      answers.firstWhere((a) => a.questionId == 'q.work.needs.1').categories,
      ['need:rest'],
    );
    expect(await repo.latestOpenSession(), isNull);

    final prior = await repo.loadPriorKnowledge();
    expect(prior.namedCells, containsAll(['work.situation', 'work.needs']));
    expect(prior.answeredQuestionIds['work.situation'], ['q.work.situation.1']);

    // Nächste Sitzung: Rückkehr nutzt eine noch nie beantwortete Kernfrage.
    final next = Driver(catalog, prior: prior);
    next.send(const StartSession.direct(LifeArea.work));
    expect(next.questionId, 'q.work.situation.2');
    await repo.close();
  });

  test('Schutzsignal ohne Zustimmung: Antworten werden verworfen', () async {
    final repo = await SqliteReflectionRepository.open(path: path);
    final (sessionId, d) = await playSession(repo);
    await repo.condenseSession(
      sessionId,
      condenseSession(
        catalog,
        d.state,
        sessionId: sessionId,
        now: DateTime.now(),
      ),
      keepAnswers: false,
      finalStatus: SessionStatus.protection,
    );
    expect(await repo.answers(), isEmpty);
    expect(await repo.loadInputs(sessionId), isEmpty);
    await repo.close();
  });

  group('Korrektur über Sitzungen hinweg (Plan §6.4)', () {
    test('bestätigte Erkenntnis: Grundlage veraltet, Historie bleibt, erneute '
        'Bestätigung zeigt auf die neue Antwort', () async {
      final repo = await SqliteReflectionRepository.open(path: path);
      final (sessionId, d) = await playSession(repo);
      await repo.condenseSession(
        sessionId,
        condenseSession(
          catalog,
          d.state,
          sessionId: sessionId,
          now: DateTime.now(),
        ),
        keepAnswers: true,
        finalStatus: SessionStatus.closed,
      );
      final relief = (await repo.answers()).firstWhere(
        (a) => a.questionId == 'q.work.needs.1',
      );
      await repo.saveInsight(
        StoredInsight(
          id: 'i1',
          type: 'F',
          status: InsightStatus.confirmed,
          text: 'Mir fehlt Erholung am Abend.',
          basisAnswerIds: [relief.id],
          createdAt: DateTime.now(),
          confirmedAt: DateTime.now(),
        ),
      );

      final result = await repo.reviseAnswer(
        relief.id,
        optionIds: ['o.work.clarity'],
        categories: ['need:structure'],
      );
      expect(result.outdatedInsightIds, ['i1']);

      final insight = (await repo.insights()).single;
      expect(insight.basis, InsightBasis.outdated);
      expect(insight.status, InsightStatus.confirmed, reason: 'Historie');
      expect(insight.text, 'Mir fehlt Erholung am Abend.');
      expect(
        (await repo.answers()).map((a) => a.id),
        isNot(contains(relief.id)),
      );
      final all = await repo.answers(currentOnly: false);
      expect(
        all.firstWhere((a) => a.id == relief.id).supersededBy,
        result.newAnswerId,
      );

      await repo.reconfirmInsight('i1');
      final reconfirmed = (await repo.insights()).single;
      expect(reconfirmed.basis, InsightBasis.current);
      expect(reconfirmed.basisAnswerIds, [result.newAnswerId]);
      expect((await repo.insightRevisions('i1')).map((r) => r.event), [
        'confirmed',
        'basisOutdated',
        'reconfirmed',
      ]);
      await repo.close();
    });

    test('fehlgeschlagene Korrektur ändert nichts (Transaktion)', () async {
      final repo = await SqliteReflectionRepository.open(path: path);
      final (sessionId, d) = await playSession(repo);
      await repo.condenseSession(
        sessionId,
        condenseSession(
          catalog,
          d.state,
          sessionId: sessionId,
          now: DateTime.now(),
        ),
        keepAnswers: true,
        finalStatus: SessionStatus.closed,
      );
      final relief = (await repo.answers()).firstWhere(
        (a) => a.questionId == 'q.work.needs.1',
      );
      await repo.reviseAnswer(relief.id, optionIds: [], categories: []);
      final before = (await repo.answers(currentOnly: false)).length;
      // Zweite Korrektur derselben (inzwischen ersetzten) Antwort scheitert.
      await expectLater(
        repo.reviseAnswer(relief.id, optionIds: [], categories: []),
        throwsA(isA<DatabaseOperationException>()),
      );
      expect((await repo.answers(currentOnly: false)).length, before);
      await repo.close();
    });
  });

  test('Export → Löschen → Import ergibt denselben Stand; beschädigte Datei '
      'wird abgewiesen, ohne etwas zu verändern', () async {
    final repo = await SqliteReflectionRepository.open(path: path);
    final (sessionId, d) = await playSession(repo);
    await repo.condenseSession(
      sessionId,
      condenseSession(
        catalog,
        d.state,
        sessionId: sessionId,
        now: DateTime.now(),
      ),
      keepAnswers: true,
      finalStatus: SessionStatus.closed,
    );
    await repo.setLifeSituation(LifeSituationType.retirement, active: true);
    await repo.addBringAlong(
      BringAlongItem(
        id: 'b1',
        text: 'Geduld',
        group: 'strengths',
        createdAt: DateTime(2026),
      ),
    );
    await repo.saveExperiment(
      StoredExperiment(
        id: 'e1',
        status: 'planned',
        data: {'what': '30 Minuten zeichnen'},
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );
    await repo.syncLegacy(const LegacySnapshot(valueLabel: 'Freiheit'));

    final export = await repo.exportAll();
    final data = (parseExport(
      export,
      maxSchemaVersion: reflectionSchemaVersion,
    )).tables;
    await repo.deleteAll();
    expect(await repo.answers(), isEmpty);

    await repo.importAll(export);
    final reimported = parseExport(
      await repo.exportAll(),
      maxSchemaVersion: reflectionSchemaVersion,
    );
    expect(reimported.tables, data);

    final broken = export.replaceFirst('Geduld', 'Ungeduld');
    await expectLater(
      repo.importAll(broken),
      throwsA(isA<ExportFormatException>()),
    );
    expect((await repo.bringAlong()).single.text, 'Geduld');

    final tooNew = export.replaceFirst(
      '"schemaVersion": $reflectionSchemaVersion',
      '"schemaVersion": 9',
    );
    await expectLater(
      repo.importAll(tooNew),
      throwsA(isA<ExportFormatException>()),
    );
    await repo.close();
  });

  test('Löschen entfernt Datei, Journal und beiseitegelegte Kopien', () async {
    final repo = await SqliteReflectionRepository.open(path: path);
    await playSession(repo);
    File('$path.corrupt-1').writeAsStringSync('alt');
    expect(File('$path-wal').existsSync(), isTrue);
    await repo.deleteAll();
    final remaining = Directory('${dir.path}/$reflectionDirectoryName')
        .listSync()
        .map((e) => e.uri.pathSegments.last)
        .where((n) => n.contains('corrupt'));
    expect(remaining, isEmpty);
    expect(await repo.latestOpenSession(), isNull);
    await repo.close();
  });

  test('beschädigte Datei wird beiseitegelegt, nicht gelöscht', () async {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('keine Datenbank ' * 100);
    final repo = await SqliteReflectionRepository.open(path: path);
    expect(repo.openReport.recoveredFromCorruption, isTrue);
    expect(File(repo.openReport.quarantinedPath!).existsSync(), isTrue);
    expect(await repo.startSession(), isNotEmpty);
    await repo.close();
  });

  test('neueres Schema wird nicht angefasst', () async {
    File(path).parent.createSync(recursive: true);
    final raw = sqlite3.open(path)..execute('PRAGMA user_version = 99');
    raw.close();
    await expectLater(
      SqliteReflectionRepository.open(path: path),
      throwsA(isA<DatabaseOperationException>()),
    );
    final check = sqlite3.open(path);
    expect(check.select('PRAGMA user_version').first.values.first, 99);
    check.close();
  });

  test(
    'ein Schlüssel ohne verschlüsselndes SQLite wird abgewiesen (L2)',
    () async {
      await expectLater(
        SqliteReflectionRepository.open(path: path, keyProvider: _FixedKey()),
        throwsA(isA<EncryptionUnavailableException>()),
      );
      expect(
        File(path).existsSync(),
        isFalse,
        reason: 'keine unverschlüsselte Datei unter falscher Annahme anlegen',
      );
    },
  );

  test('Abgleich der bisherigen Daten ist idempotent und übernimmt '
      'Löschungen', () async {
    final repo = await SqliteReflectionRepository.open(path: path);
    final snapshot = LegacySnapshot(
      valueLabel: 'Freiheit',
      needLabel: 'Ruhe',
      interestedPaths: const {'entschleunigung'},
      observations: [
        LegacyObservation(
          id: 'o1',
          text: 'Spaziergang',
          createdAt: DateTime(2026),
        ),
      ],
    );
    await repo.syncLegacy(snapshot);
    await repo.syncLegacy(snapshot);
    var legacy = await repo.legacy();
    expect(legacy.valueLabel, 'Freiheit');
    expect(legacy.observations, hasLength(1));
    expect(legacy.interestedPaths, {'entschleunigung'});

    await repo.syncLegacy(const LegacySnapshot());
    legacy = await repo.legacy();
    expect(legacy.observations, isEmpty);
    expect(legacy.valueLabel, isNull);
    await repo.close();
  });

  test('Datenbankarbeit blockiert den Haupt-Isolate nicht', () async {
    final worker = await DatabaseWorker.open();
    var ticks = 0;
    final timer = Timer.periodic(
      const Duration(milliseconds: 5),
      (_) => ticks++,
    );
    final rows = await worker.run(_heavyWork, 200000);
    timer.cancel();
    expect(rows, 200000);
    expect(ticks, greaterThan(0));
    await worker.close();
  });

  test('Eingabekodierung: alle Eingabearten verlustfrei', () {
    final inputs = <ReflectionInput>[
      const StartSession.open(),
      const StartSession.direct(LifeArea.health),
      AnswerGiven(
        'q',
        optionIds: ['a', 'b'],
        freeText: FreeText.fromUser('ä ü'),
      ),
      AnswerRevised('a1', optionIds: ['c']),
      const Control(ControlKind.leaveOpen),
      const OtherDirection.perspective(Perspective.valuesMotives),
      const OtherDirection.area(LifeArea.meaning),
      const ChooseOffer('link:family'),
      const RejectOffer('link:family', later: true),
      FlowStepAnswered(freeText: FreeText.fromUser('x')),
      const FlowFinished(FlowOutcome.rejected, selectedArea: LifeArea.home),
      FlowFinished(
        FlowOutcome.completed,
        answerText: FreeText.fromUser('Antwort 13.2'),
      ),
      const ResumeSession(),
    ];
    for (final input in inputs) {
      final once = encodeInput(input);
      expect(encodeInput(decodeInput(once)), once);
    }
    expect(
      () => decodeInput({'v': 99, 't': 'start'}),
      throwsA(isA<InputDecodeException>()),
    );
  });

  test('Android-Sicherungsregeln betreffen den Datenbankordner (ADR-019)', () {
    for (final file in [
      'android/app/src/main/res/xml/data_extraction_rules.xml',
      'android/app/src/main/res/xml/backup_rules.xml',
    ]) {
      final xml = File(file).readAsStringSync();
      expect(
        xml,
        contains('<exclude domain="file" path="$reflectionDirectoryName/" />'),
      );
      expect(xml, contains('path="FlutterSharedPreferences.xml"'));
    }
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
  });

  test('Schema-Migration setzt die Version in derselben Transaktion', () {
    final (db, report) = openReflectionDatabase();
    expect(report.schemaVersion, reflectionSchemaVersion);
    expect(
      db.select('PRAGMA user_version').first.values.first,
      reflectionSchemaVersion,
    );
    db.close();
  });
}

int _heavyWork(Database db, int count) {
  db.execute('CREATE TABLE IF NOT EXISTS heavy (v INTEGER)');
  final stmt = db.prepare('INSERT INTO heavy VALUES (?)');
  db.execute('BEGIN');
  for (var i = 0; i < count; i++) {
    stmt.execute([i]);
  }
  db.execute('COMMIT');
  stmt.close();
  return db.select('SELECT count(*) AS n FROM heavy').first['n'] as int;
}
