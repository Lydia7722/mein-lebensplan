// S5: Erkenntnisablauf, eigene Erkenntnis, Zusammenfassung (U2),
// Schema-Migration 1 → 2.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/content/catalog_loader.dart';
import 'package:mein_lebensplan/data/local/reflection_schema.dart';
import 'package:mein_lebensplan/data/reflection/stored_models.dart';
import 'package:mein_lebensplan/data/repositories/reflection_repository.dart';
import 'package:mein_lebensplan/data/repositories/sqlite_reflection_repository.dart';
import 'package:mein_lebensplan/features/reflection/insight_presentation.dart';
import 'package:mein_lebensplan/features/reflection/reflection_controller.dart';
import 'package:mein_lebensplan/features/reflection/reflection_providers.dart';
import 'package:mein_lebensplan/features/reflection/session_summary.dart';
import 'package:mein_lebensplan/reflection/engine/inputs.dart';
import 'package:mein_lebensplan/reflection/engine/reactions.dart';
import 'package:mein_lebensplan/reflection/engine/state.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final catalog = parseCatalog(File(catalogAssetPath).readAsStringSync());
  late Directory dir;
  late SqliteReflectionRepository repo;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('insight');
    repo = await SqliteReflectionRepository.open(path: '${dir.path}/r.db');
  });
  tearDown(() async {
    await repo.close();
    dir.deleteSync(recursive: true);
  });

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        catalogProvider.overrideWith((ref) async => catalog),
        reflectionRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// Arbeit: Situation → Bedürfnis (Querschnitt Energie) → „Wo wirkt sich
  /// das noch aus?“ → Spannung mit Querverbindung → W2 mit Typ D.
  Future<ProviderContainer> reachInsightOffer() async {
    final c = container();
    final ctrl = c.read(reflectionControllerProvider.notifier);
    ReflectionViewState v() => c.read(reflectionControllerProvider);
    String q() => (v().reaction as AskQuestion).questionId;

    await ctrl.start(const StartSession.direct(LifeArea.work));
    await ctrl.send(
      AnswerGiven(
        q(),
        optionIds: ['o.work.situation.01'],
        freeText: FreeText.fromUser('Viele Termine'),
      ),
    );
    await ctrl.send(AnswerGiven(q(), optionIds: ['o.work.needs.02']));
    final offer = v().reaction as ShowOffer;
    await ctrl.send(
      ChooseOffer(
        offer.options.firstWhere((o) => o.kind == OfferKind.crossCutting).key,
      ),
    );
    await ctrl.send(AnswerGiven(q(), optionIds: ['o.work.tensions.01']));
    while (v().reaction is AskQuestion) {
      await ctrl.send(const Control(ControlKind.leaveOpen));
    }
    return c;
  }

  test('Typ D: eigene Formulierung wird mit Grundlage gespeichert', () async {
    final c = await reachInsightOffer();
    final ctrl = c.read(reflectionControllerProvider.notifier);
    final offer = c.read(reflectionControllerProvider).reaction as ShowOffer;
    final option = offer.options.firstWhere((o) => o.kind == OfferKind.insight);
    expect(option.insightKey, 'D:o.work.tensions.01');
    await ctrl.send(ChooseOffer(option.key));
    final flow = c.read(reflectionControllerProvider).reaction as FlowStep;
    expect(flow.kind, FlowKind.insight);

    final p = presentInsight(
      catalog,
      c.read(reflectionControllerProvider).session!,
      flow.insightKey!,
    )!;
    expect(p.userFormulates, isTrue);
    expect(p.prompt, startsWith('Du hast genannt:'));
    expect(p.basis.any((b) => b.ownWords && b.text == 'Viele Termine'), isTrue);

    await ctrl.finishInsight(
      p,
      status: InsightStatus.confirmed,
      text: 'Mir fehlt Zeit für die Familie.',
    );
    expect(
      c.read(reflectionControllerProvider).reaction,
      isA<ShowOffer>(),
      reason: 'W4 → Angebot',
    );

    final sessionId = c.read(reflectionControllerProvider).sessionId!;
    final stored = (await repo.insights()).single;
    expect(stored.type, 'D');
    expect(stored.text, 'Mir fehlt Zeit für die Familie.');
    expect(stored.sessionId, sessionId);
    expect(stored.basisAnswerIds, everyElement(startsWith('$sessionId/')));
    expect(stored.areas, [LifeArea.work]);
  });

  test('Verwerfen: nichts gespeichert, nicht erneut angeboten', () async {
    final c = await reachInsightOffer();
    final ctrl = c.read(reflectionControllerProvider.notifier);
    final offer = c.read(reflectionControllerProvider).reaction as ShowOffer;
    final key = offer.options
        .firstWhere((o) => o.kind == OfferKind.insight)
        .key;
    await ctrl.send(ChooseOffer(key));
    final flow = c.read(reflectionControllerProvider).reaction as FlowStep;
    final p = presentInsight(
      catalog,
      c.read(reflectionControllerProvider).session!,
      flow.insightKey!,
    )!;
    await ctrl.finishInsight(p);
    expect(await repo.insights(), isEmpty);
    final next = c.read(reflectionControllerProvider).reaction as ShowOffer;
    expect(next.options.map((o) => o.key), isNot(contains(key)));
  });

  test('Abschluss: Zusammenfassung aus eigenen Angaben und eigene '
      'Erkenntnis (U2, Typ F)', () async {
    final c = await reachInsightOffer();
    final ctrl = c.read(reflectionControllerProvider.notifier);
    await ctrl.send(const Control(ControlKind.close));
    await ctrl.keepOwnInsight('Ich will abends früher abschalten.');
    final v = c.read(reflectionControllerProvider);
    final summary = SessionSummary.fromState(
      catalog,
      v.session!,
      insights: v.savedInsights,
    );
    expect(summary.areas, ['Arbeit & Beruf']);
    expect(summary.needs, ['Mehr Zeit und Entlastung']);
    expect(summary.ownWords, ['Viele Termine']);
    expect(summary.insights, ['Ich will abends früher abschalten.']);

    // Im Kompass dieselbe Zusammenfassung aus den gespeicherten Daten.
    final session = (await repo.closedSessions()).single;
    final stored = SessionSummary.fromStored(
      catalog,
      session,
      await repo.answers(),
      await repo.insights(),
    );
    expect(stored.needs, summary.needs);
    expect(stored.ownWords, summary.ownWords);
    expect(stored.insights, ['Ich will abends früher abschalten.']);
  });

  test('Typ C/E/B: Formulierungen ohne Typisierung (EL §10)', () {
    final state = SessionState();
    // Kein Kandidat → null.
    expect(presentInsight(catalog, state, 'C:security_freedom'), isNull);
  });

  test('Migration Schema 1 → 2 erhält bestehende Erkenntnisse', () async {
    final path = '${dir.path}/alt.db';
    final old = sqlite3.open(path);
    old.execute(reflectionMigrations[0]);
    old.execute('PRAGMA user_version = 1');
    old.execute(
      "INSERT INTO insights (id, type, status, text, "
      "basis_answer_ids, areas, origin, created_at) VALUES ('i1', 'F', "
      "'confirmed', 'alt', '[]', '[]', 'free', 0)",
    );
    old.close();

    final migrated = await SqliteReflectionRepository.open(path: path);
    expect(migrated.openReport.schemaVersion, 2);
    final insight = (await migrated.insights()).single;
    expect(insight.text, 'alt');
    expect(insight.sessionId, isNull);
    await migrated.close();
  });
}
