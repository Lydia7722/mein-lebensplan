// S4: Steuerung einer Reflexionssitzung mit echter Speicherung.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/data/reflection/stored_models.dart';
import 'package:mein_lebensplan/data/repositories/reflection_repository.dart';
import 'package:mein_lebensplan/data/repositories/sqlite_reflection_repository.dart';
import 'package:mein_lebensplan/features/reflection/reflection_controller.dart';
import 'package:mein_lebensplan/features/reflection/reflection_providers.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

import '../../reflection/fixtures.dart';

void main() {
  final realCatalog = parseCatalog(File(catalogAssetPath).readAsStringSync());
  late Directory dir;
  late SqliteReflectionRepository repo;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('controller');
    repo = await SqliteReflectionRepository.open(path: '${dir.path}/r.db');
  });
  tearDown(() async {
    await repo.close();
    dir.deleteSync(recursive: true);
  });

  ProviderContainer container({Catalog? catalog, ReflectionRepository? r}) {
    final c = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) async => catalog ?? realCatalog),
        reflectionRepositoryProvider.overrideWithValue(r ?? repo),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  String questionOf(ProviderContainer c) =>
      (c.read(reflectionControllerProvider).reaction as AskQuestion).questionId;

  test('offener Einstieg: erste Frage, Eingabe im Protokoll', () async {
    final c = container();
    final ctrl = c.read(reflectionControllerProvider.notifier);
    await ctrl.start(const StartSession.open());
    expect(questionOf(c), 'q.entry.open');
    final id = c.read(reflectionControllerProvider).sessionId!;
    expect(await repo.loadInputs(id), hasLength(1));
  });

  test(
    'Pause und Fortsetzen ergeben denselben Stand (auch nach Neustart)',
    () async {
      var c = container();
      var ctrl = c.read(reflectionControllerProvider.notifier);
      await ctrl.start(const StartSession.direct(LifeArea.work));
      expect(questionOf(c), 'q.work.situation.1');
      await ctrl.send(
        const AnswerGiven(
          'q.work.situation.1',
          optionIds: ['o.work.situation.01'],
        ),
      );
      final question = questionOf(c);
      final id = c.read(reflectionControllerProvider).sessionId!;
      await ctrl.send(const Control(ControlKind.pause));
      expect(
        c.read(reflectionControllerProvider).reaction,
        isA<SessionPaused>(),
      );
      expect((await repo.latestOpenSession())?.status, SessionStatus.paused);

      // „Neustart“: neuer Provider-Baum, gleiche Datenbank.
      c = container();
      ctrl = c.read(reflectionControllerProvider.notifier);
      await ctrl.resume(id);
      expect(questionOf(c), question);
      expect((await repo.latestOpenSession())?.status, SessionStatus.active);
    },
  );

  test(
    'Abschluss verdichtet die Sitzung: Antworten bleiben, Protokoll weg',
    () async {
      final c = container();
      final ctrl = c.read(reflectionControllerProvider.notifier);
      await ctrl.start(const StartSession.direct(LifeArea.work));
      await ctrl.send(
        AnswerGiven(
          'q.work.situation.1',
          optionIds: ['o.work.situation.01'],
          freeText: FreeText.fromUser('viel los'),
        ),
      );
      final id = c.read(reflectionControllerProvider).sessionId!;
      await ctrl.send(const Control(ControlKind.close));
      final reaction = c.read(reflectionControllerProvider).reaction;
      expect(reaction, isA<SessionClosed>());
      expect((reaction as SessionClosed).summaryAnswerIds, isNotEmpty);
      expect(await repo.loadInputs(id), isEmpty);
      final answers = await repo.answers();
      expect(answers.single.freeText, 'viel los');
      expect(await repo.latestOpenSession(), isNull);
    },
  );

  test('neu beginnen schließt die offene Sitzung ab und startet neu', () async {
    final c = container();
    final ctrl = c.read(reflectionControllerProvider.notifier);
    await ctrl.start(const StartSession.direct(LifeArea.work));
    await ctrl.send(
      const AnswerGiven(
        'q.work.situation.1',
        optionIds: ['o.work.situation.01'],
      ),
    );
    final first = c.read(reflectionControllerProvider).sessionId!;
    await ctrl.closeOpenAndStartNew(first, const StartSession.open());
    expect(questionOf(c), 'q.entry.open');
    expect(c.read(reflectionControllerProvider).sessionId, isNot(first));
    expect((await repo.answers()).single.questionId, 'q.work.situation.1');
  });

  group('Schutzmodus (Plan §5.5)', () {
    Future<ProviderContainer> enterProtection() async {
      final c = container(catalog: buildFixture());
      final ctrl = c.read(reflectionControllerProvider.notifier);
      await ctrl.start(const StartSession.direct(LifeArea.health));
      await ctrl.send(
        const AnswerGiven(
          'q.health.situation.1',
          optionIds: ['o.health.danger'],
        ),
      );
      expect(
        c.read(reflectionControllerProvider).awaitingProtectionDecision,
        isTrue,
      );
      return c;
    }

    test('ohne Zustimmung wird nichts gespeichert', () async {
      final c = await enterProtection();
      await c
          .read(reflectionControllerProvider.notifier)
          .endProtection(keepAnswers: false);
      expect(
        c.read(reflectionControllerProvider).reaction,
        isA<SessionClosed>(),
      );
      expect(await repo.answers(), isEmpty);
      expect(await repo.latestOpenSession(), isNull);
    });

    test('mit Zustimmung bleibt das Gesagte erhalten', () async {
      final c = await enterProtection();
      await c
          .read(reflectionControllerProvider.notifier)
          .endProtection(keepAnswers: true);
      expect(await repo.answers(), isNotEmpty);
    });
  });

  test('ohne Datenbank läuft die Reflexion ohne Speicherung weiter', () async {
    final c = container(r: const UnavailableReflectionRepository());
    final ctrl = c.read(reflectionControllerProvider.notifier);
    await ctrl.start(const StartSession.direct(LifeArea.work));
    expect(c.read(reflectionControllerProvider).persistenceAvailable, isFalse);
    await ctrl.send(
      const AnswerGiven(
        'q.work.situation.1',
        optionIds: ['o.work.situation.01'],
      ),
    );
    expect(c.read(reflectionControllerProvider).reaction, isA<AskQuestion>());
  });

  test('ungültige Eingabe ändert den Stand nicht', () async {
    final c = container();
    final ctrl = c.read(reflectionControllerProvider.notifier);
    await ctrl.start(const StartSession.open());
    final id = c.read(reflectionControllerProvider).sessionId!;
    await ctrl.send(const ChooseOffer('gibt-es-nicht'));
    expect(questionOf(c), 'q.entry.open');
    expect(c.read(reflectionControllerProvider).errorMessage, isNotNull);
    expect(await repo.loadInputs(id), hasLength(1));
  });
}
