// Abgeleitete Größen des Gesprächsstands (Plan §5.3). Reine Funktionen.

import '../model/catalog.dart';
import '../model/vocabulary.dart';
import 'config.dart';
import 'state.dart';

/// Optionen einer Antwort (unbekannte IDs werden ignoriert).
List<AnswerOption> optionsOf(Catalog catalog, AnswerRecord answer) => [
  for (final id in answer.optionIds) ?catalog.option(id),
];

/// Höchstes Belastungsmerkmal einer Antwort. Pro Antwort zählt höchstens
/// ein Signal, das höchste der gewählten Optionen (P2, freigegeben).
BurdenTag burdenOf(Catalog catalog, AnswerRecord answer) {
  var result = BurdenTag.none;
  for (final o in optionsOf(catalog, answer)) {
    if (o.burden.index > result.index) result = o.burden;
  }
  return result;
}

/// Höchstes Schutzmerkmal einer Antwort.
ProtectionTag protectionOf(Catalog catalog, AnswerRecord answer) {
  var result = ProtectionTag.none;
  for (final o in optionsOf(catalog, answer)) {
    if (o.protection.index > result.index) result = o.protection;
  }
  return result;
}

/// Kategorien einer Antwort für Sättigung, Ablehnung und Muster.
Set<String> categoriesOf(Catalog catalog, AnswerRecord answer) => {
  for (final o in optionsOf(catalog, answer)) ...[
    for (final n in o.needs) 'need:${n.code}',
    for (final v in o.values) 'value:${v.code}',
    for (final t in o.tensions) 'pair:${t.pair.code}',
    for (final a in o.crossLinks) 'area:${a.code}',
    if (o.direction != null && answer.area != null)
      'direction:${answer.area!.code}',
  ],
};

/// Aktuelle (nicht ersetzte) Antworten eines Fadens.
List<AnswerRecord> threadAnswers(SessionState s, int threadIndex) => [
  for (final a in s.answers)
    if (a.threadIndex == threadIndex && a.isCurrent) a,
];

/// Berechnet Felder, Schutzstatus, Belastung und Kern eines Fadens neu.
///
/// [fromScratch]: nach einer Korrektur wird die Belastung vollständig aus
/// den aktuellen Antworten bestimmt (Plan §6.4). Sonst sinkt die Stufe
/// innerhalb der Sitzung nicht (NF §8.2).
void recomputeThread(
  SessionState s,
  int threadIndex,
  Catalog catalog,
  EngineConfig config, {
  bool fromScratch = false,
}) {
  final t = s.threads[threadIndex];
  final answers = threadAnswers(s, threadIndex);

  t.fields.clear();
  var noticeable = 0;
  var high = 0;
  var sensitive = false;
  for (final a in answers) {
    final p = a.perspective;
    if (p != null) {
      if (a.status == AnswerStatus.named) {
        t.fields[p] = FieldStatus.named;
      } else if (a.status == AnswerStatus.leftOpen &&
          t.field(p) != FieldStatus.named) {
        t.fields[p] = FieldStatus.leftOpen;
      }
    }
    if (a.status != AnswerStatus.named) continue;
    switch (burdenOf(catalog, a)) {
      case BurdenTag.high:
        high++;
      case BurdenTag.noticeable:
        noticeable++;
      case BurdenTag.none:
        break;
    }
    if (protectionOf(catalog, a) != ProtectionTag.none) sensitive = true;
  }
  t.noticeableSignals = noticeable;
  t.highSignals = high;
  t.sensitive = sensitive;

  final level = burdenLevel(s, threadIndex, config);
  t.burdenLevel = fromScratch
      ? level
      : (level > t.burdenLevel ? level : t.burdenLevel);

  final kern = computeKern(t);
  if (kern == KernStatus.complete) {
    t.kern = KernStatus.complete;
  } else if (kern == KernStatus.provisional ||
      (!fromScratch && t.kern == KernStatus.provisional)) {
    t.kern = KernStatus.provisional;
  } else {
    t.kern = KernStatus.incomplete;
  }
}

/// Belastungsstufe B0–B3 eines Fadens (NF §8.2).
int burdenLevel(SessionState s, int threadIndex, EngineConfig config) {
  final t = s.threads[threadIndex];
  final a2 = s.concern == Concern.a2Overwhelmed;
  final highInOtherThread = [
    for (var i = 0; i < s.threads.length; i++)
      if (i != threadIndex && s.threads[i].highSignals > 0) i,
  ].isNotEmpty;
  if (t.highSignals >= config.b3High ||
      (t.highSignals > 0 && highInOtherThread) ||
      (a2 && t.highSignals > 0)) {
    return 3;
  }
  if (t.highSignals >= config.b2High ||
      t.noticeableSignals >= config.b2Noticeable ||
      a2) {
    return 2;
  }
  if (t.noticeableSignals >= config.b1Noticeable) return 1;
  return 0;
}

/// Verständniskern (RM §3.2).
KernStatus computeKern(ThreadState t) {
  final lage =
      t.field(Perspective.situation) == FieldStatus.named ||
      t.bridgeAnswerId != null ||
      t.lifeSituationLage != null;
  final resonanz = t.field(Perspective.experience) == FieldStatus.named;
  final bedarf = t.field(Perspective.needs) == FieldStatus.named;
  final bedeutung =
      t.field(Perspective.valuesMotives) == FieldStatus.named ||
      t.valueTakeoverConfirmed;
  final firstHalf = lage || resonanz;
  final secondHalf = bedarf || bedeutung;
  if (firstHalf && secondHalf) return KernStatus.complete;
  final firstOpen =
      !firstHalf &&
      t.field(Perspective.situation) == FieldStatus.leftOpen &&
      t.field(Perspective.experience) == FieldStatus.leftOpen;
  final secondOpen =
      !secondHalf &&
      t.field(Perspective.needs) == FieldStatus.leftOpen &&
      t.field(Perspective.valuesMotives) == FieldStatus.leftOpen;
  if (firstOpen || secondOpen) return KernStatus.provisional;
  return KernStatus.incomplete;
}

/// Darf ungefragt eine Problemvertiefung gestellt werden? (NF §8.3, §8.4)
bool problemDeepeningAllowed(ThreadState t) {
  if (t.burdenLevel >= 3) return false;
  if (t.burdenLevel == 2 || t.sensitive) return t.problemDeepenings < 1;
  return true;
}

/// Restbudget (NF §6).
bool budgetFree(ThreadState t, EngineConfig config) =>
    t.budgetUsed < config.questionBudget || t.continuationLeft > 0;

bool baseBudgetExhausted(ThreadState t, EngineConfig config) =>
    t.budgetUsed >= config.questionBudget;

/// Hilfehinweis sichtbar (NF §8.3 B3, §8.4 sensibel).
bool helpVisible(SessionState s) {
  final t = s.thread;
  if (t == null) return false;
  return t.burdenLevel >= 3 || t.sensitive;
}

/// Sitzungsorientierung erreicht (NF §6).
bool orientationReached(SessionState s, EngineConfig config) =>
    s.threads.length >= config.threadsForOrientation ||
    (s.helpFlowsCompleted >= 1 && s.threads.isNotEmpty);

String cellKey(LifeArea area, Perspective perspective) =>
    '${area.code}.${perspective.code}';
