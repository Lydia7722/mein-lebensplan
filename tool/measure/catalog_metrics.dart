// Kennzahlen des Inhaltskatalogs (PO-Auftrag 2026-11-29, Abschnitt 1).
//
// Aufruf: dart run tool/measure/catalog_metrics.dart [catalog.json]

import 'dart:convert';
import 'dart:io';

import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

void main(List<String> args) {
  final path = args.isEmpty ? 'assets/content/catalog.v1.json' : args.first;
  final catalog = Catalog.fromJson(
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>,
  );
  final live = catalog.questions.where((q) => !q.meta.deprecated).toList();

  final core = live.where((q) => q.kind == QuestionKind.core).toList();
  final coreFree = core.where((q) => q.optionIds.isEmpty).length;
  final allFree = live.where((q) => q.optionIds.isEmpty).length;
  stdout.writeln(
    'Fragen gesamt: ${live.length}, davon reine Freitextfragen: $allFree '
    '(${_pct(allFree, live.length)})',
  );
  stdout.writeln(
    'Kernfragen: ${core.length}, davon reine Freitextfragen: $coreFree '
    '(${_pct(coreFree, core.length)})',
  );

  // Fragen mit Optionen je Zelle (Kern- und Pfadfragen der Zelle).
  final perCell = <String, int>{};
  for (final q in live) {
    if (q.area == null || q.perspective == null || q.optionIds.isEmpty) {
      continue;
    }
    if (q.kind != QuestionKind.core && q.kind != QuestionKind.deepening) {
      continue;
    }
    final key = '${q.area!.code}.${q.perspective!.code}';
    perCell[key] = (perCell[key] ?? 0) + 1;
  }
  final cellCounts = [
    for (final a in LifeArea.values)
      for (final p in Perspective.values) perCell['${a.code}.${p.code}'] ?? 0,
  ];
  final hist = <int, int>{};
  for (final c in cellCounts) {
    hist[c] = (hist[c] ?? 0) + 1;
  }
  stdout.writeln(
    'Zellen nach Zahl der Fragen mit Optionen: '
    '${(hist.keys.toList()..sort()).map((k) => '$k→${hist[k]}').join(', ')}',
  );
  stdout.writeln(
    'Zellen mit ≥ 2 Fragen mit Optionen: '
    '${cellCounts.where((c) => c >= 2).length} von 70',
  );

  // Optionen je Bereich (über Fragen der Zelle zugeordnet).
  final optionArea = <String, LifeArea>{};
  for (final q in live) {
    if (q.area == null) continue;
    for (final id in q.optionIds) {
      optionArea[id] = q.area!;
    }
  }
  final live0 = catalog.options.where((o) => !o.meta.deprecated).toList();
  stdout.writeln('Optionen: ${live0.length}');
  final cross = <LifeArea, int>{};
  final tensions = <LifeArea, int>{};
  final pairs = <TensionPair, int>{};
  final needs = <NeedCategory, int>{};
  final values = <ValueCategory, int>{};
  for (final o in live0) {
    final area = optionArea[o.id];
    if (o.crossLinks.isNotEmpty && area != null) {
      cross[area] = (cross[area] ?? 0) + 1;
    }
    if (o.tensions.isNotEmpty && area != null) {
      tensions[area] = (tensions[area] ?? 0) + 1;
      for (final t in o.tensions) {
        pairs[t.pair] = (pairs[t.pair] ?? 0) + 1;
      }
    }
    for (final n in o.needs) {
      needs[n] = (needs[n] ?? 0) + 1;
    }
    for (final v in o.values) {
      values[v] = (values[v] ?? 0) + 1;
    }
  }
  stdout.writeln(
    'Optionen mit cross_links: ${cross.values.fold(0, (a, b) => a + b)} '
    '— je Bereich: ${_byArea(cross)}',
  );
  stdout.writeln(
    'Optionen mit Spannungspol: ${tensions.values.fold(0, (a, b) => a + b)} '
    '— je Bereich: ${_byArea(tensions)}',
  );
  stdout.writeln(
    'Spannungspaare: ${pairs.entries.map((e) => '${e.key.code} ${e.value}').join(', ')}',
  );
  stdout.writeln(
    'Bedürfnisse: ${(needs.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((e) => '${e.key.code} ${e.value}').join(', ')}',
  );
  stdout.writeln(
    'Werte: ${(values.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((e) => '${e.key.code} ${e.value}').join(', ')}',
  );

  final ideas = <LifeArea, int>{};
  final ideaDirs = <PossibilityDirection?, int>{};
  for (final i in catalog.ideas.where((i) => !i.meta.deprecated)) {
    ideas[i.area] = (ideas[i.area] ?? 0) + 1;
    ideaDirs[i.direction] = (ideaDirs[i.direction] ?? 0) + 1;
  }
  stdout.writeln(
    'Ideen: ${ideas.values.fold(0, (a, b) => a + b)} — je Bereich: ${_byArea(ideas)}',
  );
  final lowIdeas = catalog.ideas
      .where((i) => !i.meta.deprecated && i.lowThreshold)
      .length;
  stdout.writeln('Ideen kostenlos/niedrigschwellig: $lowIdeas');
  stdout.writeln(
    'Ideen je Richtung: ${ideaDirs.entries.map((e) => '${e.key?.code ?? 'ohne'} ${e.value}').join(', ')}',
  );

  final editorial = <EditorialStatus, int>{};
  for (final q in live) {
    editorial[q.meta.editorial] = (editorial[q.meta.editorial] ?? 0) + 1;
  }
  stdout.writeln(
    'Redaktion (Fragen): ${editorial.entries.map((e) => '${e.key.code} ${e.value}').join(', ')}',
  );
}

String _pct(int a, int b) => '${(100 * a / b).toStringAsFixed(0)} %';

String _byArea(Map<LifeArea, int> m) =>
    LifeArea.values.map((a) => '${a.number}:${m[a] ?? 0}').join(' ');
