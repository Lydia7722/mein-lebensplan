// Erzeugt assets/content/catalog.v1.json aus der Arbeitsfassung der
// Recherche (docs/methodik/lebenskompass_methodik_recherche.txt), den
// Metadaten-Regeln und der redaktionellen Überarbeitung (editorial.dart).
//
// Aufruf (im Projektverzeichnis):  dart run tool/catalog/build_catalog.dart
//
// Plan: docs/technik/UMSETZUNGSPLAN_LEBENSKOMPASS.md §3.2, §4.
//
// Stabilität der IDs:
// - IDs ergeben sich aus Bereich, Perspektive und Position in der
//   Recherche. Die Recherche wird deshalb nur am Ende eines Abschnitts
//   ergänzt, nie umsortiert.
// - IDs, die im bisherigen Katalog vorkommen und neu nicht mehr erzeugt
//   werden, bleiben als `deprecated` erhalten.
// - tool/catalog/id_registry.txt enthält alle je vergebenen IDs; ein Test
//   prüft, dass keine davon aus dem Katalog verschwindet.

import 'dart:convert';
import 'dart:io';

import 'package:mein_lebensplan/reflection/model/catalog.dart';
import 'package:mein_lebensplan/reflection/model/vocabulary.dart';

import 'authored_content.dart' as authored;
import 'editorial.dart' as editorial;
import 'enrichment.dart' as enrichment;
import 'rules.dart' as rules;

const _sourcePath = 'docs/methodik/lebenskompass_methodik_recherche.txt';
const _outputPath = 'assets/content/catalog.v1.json';
const _registryPath = 'tool/catalog/id_registry.txt';
const catalogVersion = 1;

void main() {
  final text = File(_sourcePath).readAsStringSync();
  final sections = parseResearch(text);
  final built = buildCatalog(sections);

  final previous = File(_outputPath).existsSync()
      ? Catalog.fromJson(
          jsonDecode(File(_outputPath).readAsStringSync())
              as Map<String, dynamic>,
        )
      : null;
  final catalog = _keepDeprecated(built, previous);

  const encoder = JsonEncoder.withIndent('  ');
  File(_outputPath)
    ..createSync(recursive: true)
    ..writeAsStringSync('${encoder.convert(catalog.toJson())}\n');

  final registryFile = File(_registryPath);
  final registry = registryFile.existsSync()
      ? registryFile.readAsLinesSync().where((l) => l.isNotEmpty).toSet()
      : <String>{};
  registry.addAll(catalog.allIds);
  registryFile.writeAsStringSync('${(registry.toList()..sort()).join('\n')}\n');

  stdout.writeln(
    'Katalog geschrieben: ${catalog.questions.length} Fragen, '
    '${catalog.options.length} Optionen, ${catalog.paths.length} Pfade, '
    '${catalog.ideas.length} Ideen.',
  );
}

// ---------------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------------

/// Ein Abschnitt x.y der Recherche (Bereich × Perspektive).
final class ResearchCell {
  ResearchCell(this.area, this.perspective, this.reference);

  final LifeArea area;
  final Perspective perspective;

  /// z. B. „3.2“
  final String reference;
  final List<String> coreQuestions = [];
  final List<String> options = [];
  final List<({String trigger, List<String> questions})> paths = [];
  final List<String> crossLinks = [];
  final List<String> nextSteps = [];
}

List<ResearchCell> parseResearch(String text) {
  final lines = const LineSplitter().convert(text);
  final areaHeader = RegExp(r'^(\d+)\. LEBENSBEREICH (\d+):');
  final subHeader = RegExp(r'^(\d+)\.(\d+)\s+\S');
  final cells = <ResearchCell>[];

  int? sectionNo;
  LifeArea? area;
  ResearchCell? cell;
  String? block;
  final bullets = <String>[];
  String? pathTrigger;

  void flushBullets() {
    if (cell == null || block == null || bullets.isEmpty) {
      bullets.clear();
      return;
    }
    final items = bullets.map((b) => b.trim()).toList();
    switch (block) {
      case 'Kernfragen:':
        cell.coreQuestions.addAll(items);
      case 'Auswahlmöglichkeiten:':
        cell.options.addAll(items);
      case 'Vertiefungspfad:':
        cell.paths.add((
          trigger: pathTrigger ?? '',
          questions: items.map(_stripQuotes).toList(),
        ));
      case 'Mögliche Querverbindungen:':
        cell.crossLinks.addAll(items);
      case 'Mögliche nächste Schritte:':
        cell.nextSteps.addAll(items);
    }
    bullets.clear();
  }

  for (final line in lines) {
    final areaMatch = areaHeader.firstMatch(line);
    if (areaMatch != null) {
      flushBullets();
      sectionNo = int.parse(areaMatch.group(1)!);
      area = LifeArea.values[int.parse(areaMatch.group(2)!) - 1];
      cell = null;
      block = null;
      continue;
    }
    if (line.startsWith('====')) {
      flushBullets();
      if (cell != null) {
        cells.add(cell);
        cell = null;
      }
      continue;
    }
    final subMatch = subHeader.firstMatch(line);
    if (subMatch != null &&
        area != null &&
        int.parse(subMatch.group(1)!) == sectionNo) {
      flushBullets();
      if (cell != null) cells.add(cell);
      final sub = int.parse(subMatch.group(2)!);
      block = null;
      if (sub >= 2 && sub <= 8) {
        cell = ResearchCell(
          area,
          Perspective.values[sub - 2],
          '$sectionNo.$sub',
        );
      } else {
        cell = null;
      }
      continue;
    }
    if (subMatch != null && int.parse(subMatch.group(1)!) != sectionNo) {
      // Nächster Hauptabschnitt (nach Bereich 10).
      flushBullets();
      if (cell != null) cells.add(cell);
      cell = null;
      area = null;
      continue;
    }
    if (cell == null) continue;

    if (line.endsWith(':') && !line.startsWith(' ') && !line.startsWith('-')) {
      flushBullets();
      if (line.startsWith('Wenn ')) {
        pathTrigger = line.substring(0, line.length - 1);
      } else {
        block = line;
        if (block == 'Vertiefungspfad:') pathTrigger = null;
      }
      continue;
    }
    if (line.startsWith('- ')) {
      bullets.add(line.substring(2));
    } else if (line.startsWith('  ') && bullets.isNotEmpty) {
      bullets[bullets.length - 1] = '${bullets.last} ${line.trim()}';
    } else if (line.trim().isEmpty) {
      // Leerzeile beendet keinen Block.
    } else if (block == 'Sicherheitslogik:') {
      // Fließtext; wird über Schutzmetadaten abgebildet.
    }
  }
  flushBullets();
  if (cell != null) cells.add(cell);
  return cells;
}

String _stripQuotes(String s) =>
    s.replaceAll('„', '').replaceAll('“', '').trim();

// ---------------------------------------------------------------------------
// Aufbau
// ---------------------------------------------------------------------------

Catalog buildCatalog(List<ResearchCell> cells) {
  final questions = <Question>[];
  final options = <AnswerOption>[];
  final paths = <DeepeningPath>[];
  final ideas = <Idea>[];
  final hints = <CrossLinkHint>[];

  // Allgemeine Vertiefungsmuster (RM 7.1).
  for (final entry in authored.genericPaths.entries) {
    final pathId = 'dp.generic.${entry.key}';
    final qids = <String>[];
    for (var i = 0; i < entry.value.texts.length; i++) {
      final qid = 'q.generic.${entry.key}.${i + 1}';
      qids.add(qid);
      questions.add(
        Question(
          id: qid,
          kind: QuestionKind.deepening,
          perspective: entry.value.perspective,
          text: entry.value.texts[i],
          answerType: AnswerType.freeText,
          focus: rules.focusFor(entry.value.texts[i]),
          isWhyQuestion: entry.value.why,
          meta: authored.meta('RM 7.1'),
        ),
      );
    }
    paths.add(
      DeepeningPath(
        id: pathId,
        perspective: entry.value.perspective,
        questionIds: qids,
        meta: authored.meta('RM 7.1'),
      ),
    );
  }

  for (final cell in cells) {
    final prefix = '${cell.area.code}.${cell.perspective.code}';
    final edited = editorial.editedAreas.contains(cell.area);
    final status = edited ? EditorialStatus.edited : EditorialStatus.draft;
    EntryMeta metaFor(String source) =>
        EntryMeta(source: source, editorial: status);

    // Optionen der Zelle (Recherche + redaktionelle Ergänzungen).
    final labels = [
      ...cell.options,
      ...?editorial.addedOptions[cell.reference]?.map((e) => e.label),
    ];
    final cellOptions = <AnswerOption>[];
    for (var i = 0; i < labels.length; i++) {
      final label = _cleanLabel(labels[i]);
      final added = i >= cell.options.length;
      final id = 'o.$prefix.${(i + 1).toString().padLeft(2, '0')}';
      var option = rules.annotate(
        id: id,
        area: cell.area,
        perspective: cell.perspective,
        label: label,
        meta: metaFor(
          added
              ? 'NEU (${editorial.addedOptions[cell.reference]!.firstWhere((e) => _cleanLabel(e.label) == label).source})'
              : 'TXT ${cell.reference}',
        ),
      );
      option = editorial.override(cell.reference, option);
      // Zurückgezogene Optionen werden nicht mehr erzeugt; ihre ID bleibt
      // vergeben (Zählung läuft weiter) und der bisherige Eintrag bleibt
      // als `deprecated` lesbar (_keepDeprecated, ID-Register).
      if (editorial.retiredOptions.containsKey(id)) continue;
      cellOptions.add(option);
    }

    // Vertiefungspfade der Recherche.
    for (var p = 0; p < cell.paths.length; p++) {
      final researchPath = cell.paths[p];
      final pathId = 'dp.$prefix.${p + 1}';
      final qids = <String>[];
      for (var k = 0; k < researchPath.questions.length; k++) {
        final qid = 'q.$prefix.dp${p + 1}.${k + 1}';
        qids.add(qid);
        final authoredChoices = editorial.pathQuestionChoices[qid];
        final embedded =
            authoredChoices?.labels ??
            rules.embeddedChoices(researchPath.questions[k]);
        final optionIds = <String>[];
        for (var c = 0; c < embedded.length; c++) {
          final oid =
              'o.${qid.substring(2)}.${(c + 1).toString().padLeft(2, '0')}';
          optionIds.add(oid);
          options.add(
            rules.annotatePathChoice(
              id: oid,
              area: cell.area,
              perspective: cell.perspective,
              label: embedded[c],
              meta: metaFor(authoredChoices?.source ?? 'TXT ${cell.reference}'),
            ),
          );
        }
        questions.add(
          Question(
            id: qid,
            kind: QuestionKind.deepening,
            area: cell.area,
            perspective: rules.pathQuestionPerspective(
              researchPath.questions[k],
              cell.perspective,
            ),
            text: researchPath.questions[k],
            focus: rules.focusFor(researchPath.questions[k]),
            answerType: optionIds.isEmpty
                ? AnswerType.freeText
                : AnswerType.multi,
            optionIds: optionIds,
            meta: metaFor('TXT ${cell.reference}'),
          ),
        );
      }
      final trigger = editorial.pathTriggers[pathId];
      final triggerIds = <String>[];
      if (trigger?.optionLabels != null) {
        for (final label in trigger!.optionLabels!) {
          final index = cellOptions.indexWhere(
            (o) => o.label == _cleanLabel(label),
          );
          if (index < 0) {
            throw StateError('$pathId: Auslöser "$label" nicht gefunden');
          }
          cellOptions[index] = rules.withPath(cellOptions[index], pathId);
          triggerIds.add(cellOptions[index].id);
        }
      }
      paths.add(
        DeepeningPath(
          id: pathId,
          area: cell.area,
          perspective: cell.perspective,
          questionIds: qids,
          triggerOptionIds: triggerIds,
          triggerTensionPair: trigger?.tensionPair,
          triggerNote: researchPath.trigger,
          meta: metaFor('TXT ${cell.reference}'),
        ),
      );
    }

    // Ergänzte bereichsspezifische Pfade (RM 7.2).
    for (final extra
        in editorial.extraPaths[cell.reference] ??
            const <editorial.ExtraPath>[]) {
      final pathId = 'dp.$prefix.${extra.number}';
      final qids = <String>[];
      if (extra.safetyQuestionId != null) {
        qids.add(extra.safetyQuestionId!);
      }
      for (var k = 0; k < extra.texts.length; k++) {
        final qid = 'q.$prefix.dp${extra.number}.${k + 1}';
        qids.add(qid);
        questions.add(
          Question(
            id: qid,
            kind: QuestionKind.deepening,
            area: cell.area,
            perspective: cell.perspective,
            text: extra.texts[k],
            focus: rules.focusFor(extra.texts[k]),
            answerType: AnswerType.freeText,
            meta: metaFor(extra.source),
          ),
        );
      }
      final triggerIds = <String>[];
      for (final label in extra.optionLabels) {
        final index = cellOptions.indexWhere(
          (o) => o.label == _cleanLabel(label),
        );
        if (index < 0) {
          throw StateError('$pathId: Auslöser "$label" nicht gefunden');
        }
        cellOptions[index] = rules.withPath(cellOptions[index], pathId);
        triggerIds.add(cellOptions[index].id);
      }
      paths.add(
        DeepeningPath(
          id: pathId,
          area: cell.area,
          perspective: cell.perspective,
          questionIds: qids,
          triggerOptionIds: triggerIds,
          triggerNote: extra.note,
          meta: metaFor(extra.source),
        ),
      );
    }

    // Werte-Pfad der Zelle (RM 7.1 „ein Wert gewählt“): Die Kernfrage
    // „Warum ist dir das wichtig?“ der Recherche ist eine Folgefrage und
    // wird als erster Schritt gestellt, danach das allgemeine Muster.
    final whyIndex = cell.coreQuestions.indexWhere(
      (t) => t.startsWith('Warum'),
    );
    if (cell.perspective == Perspective.valuesMotives && whyIndex >= 0) {
      final pathId = 'dp.$prefix.why';
      final triggerIds = <String>[];
      for (var i = 0; i < cellOptions.length; i++) {
        final o = cellOptions[i];
        if (!o.isOther && o.values.isNotEmpty && o.deepeningPathId == null) {
          cellOptions[i] = rules.withPath(o, pathId);
          triggerIds.add(o.id);
        }
      }
      paths.add(
        DeepeningPath(
          id: pathId,
          area: cell.area,
          perspective: cell.perspective,
          questionIds: [
            'q.$prefix.${whyIndex + 1}',
            'q.generic.values_value.2',
          ],
          triggerOptionIds: triggerIds,
          triggerNote: 'ein Wert gewählt (RM 7.1)',
          meta: metaFor('TXT ${cell.reference}, RM 7.1'),
        ),
      );
    }

    // K2: fehlende Grundbedürfnisse; K3/K4: ergänzte Pole und
    // Querverbindungen der ersten Kernfrage (am Ende angehängt).
    final firstAdds = <enrichment.O>[
      if (cell.perspective == Perspective.needs)
        for (final MapEntry(key: need, value: label)
            in enrichment.baseNeedLabels(cell.area).entries)
          if (!cellOptions.any((o) => o.needs.contains(need)))
            enrichment.O(label, needs: [need], k: 'K2'),
      ...?enrichment.appendToFirstQuestion['q.$prefix.1'],
    ];
    for (final spec in firstAdds) {
      cellOptions.add(
        _enrichedOption(
          spec,
          id: 'o.$prefix.${(cellOptions.length + 1).toString().padLeft(2, '0')}',
          area: cell.area,
          perspective: cell.perspective,
        ),
      );
    }

    // Allgemeine Muster nach Regeln (nur wo noch kein Pfad gesetzt ist).
    for (var i = 0; i < cellOptions.length; i++) {
      final generic = rules.genericPathFor(cellOptions[i], cell.perspective);
      if (generic != null && cellOptions[i].deepeningPathId == null) {
        cellOptions[i] = rules.withPath(cellOptions[i], generic);
      }
    }
    options.addAll(cellOptions);

    // Kernfragen.
    for (var r = 0; r < cell.coreQuestions.length; r++) {
      final text = cell.coreQuestions[r];
      final isWhy = text.startsWith('Warum');
      final qid = 'q.$prefix.${r + 1}';
      // K1: weitere Kernfragen mit Optionen.
      final added = r == 0 ? null : enrichment.coreQuestionOptions[qid];
      if (added != null) {
        final ids = <String>[];
        for (final spec in [...added, enrichment.O(enrichment.other)]) {
          final id =
              'o.$prefix.q${r + 1}.${(ids.length + 1).toString().padLeft(2, '0')}';
          ids.add(id);
          options.add(
            _enrichedOption(
              spec,
              id: id,
              area: cell.area,
              perspective: cell.perspective,
            ),
          );
        }
        questions.add(
          Question(
            id: qid,
            kind: QuestionKind.core,
            area: cell.area,
            perspective: cell.perspective,
            rank: r,
            focus: rules.focusFor(text),
            text: text,
            variants: editorial.variants[qid] ?? const {},
            answerType: AnswerType.multi,
            optionIds: ids,
            meta: metaFor('TXT ${cell.reference}; Optionen $_enrichSource'),
          ),
        );
        continue;
      }
      questions.add(
        Question(
          id: 'q.$prefix.${r + 1}',
          kind: QuestionKind.core,
          area: cell.area,
          perspective: cell.perspective,
          rank: r,
          focus: rules.focusFor(text),
          followUp: isWhy,
          isWhyQuestion: isWhy,
          text: text,
          variants: editorial.variants['q.$prefix.${r + 1}'] ?? const {},
          answerType: r == 0 ? AnswerType.multi : AnswerType.freeText,
          // „Etwas anderes“ steht immer am Ende, auch nach Ergänzungen.
          optionIds: r == 0
              ? [
                  ...cellOptions.where((o) => !o.isOther).map((o) => o.id),
                  ...cellOptions.where((o) => o.isOther).map((o) => o.id),
                ]
              : const [],
          retiredOptionIds: r == 0
              ? [
                  for (final id in editorial.retiredOptions.keys)
                    if (RegExp(
                      '^o\\.${RegExp.escape(prefix)}\\.\\d+\$',
                    ).hasMatch(id))
                      id,
                ]
              : const [],
          meta: metaFor('TXT ${cell.reference}'),
        ),
      );
    }

    // Querverbindungen und Ideen.
    for (final line in cell.crossLinks) {
      final hint = rules.parseCrossLink(line, cell.reference);
      if (hint != null) hints.add(hint);
    }
    for (var i = 0; i < cell.nextSteps.length; i++) {
      final label = _cleanLabel(cell.nextSteps[i]);
      if (label.startsWith('Etwas anderes')) continue;
      final ideaId =
          'i.${cell.area.code}.${(i + 1).toString().padLeft(2, '0')}';
      ideas.add(
        Idea(
          id: ideaId,
          area: cell.area,
          text: label,
          direction:
              editorial.ideaDirections[ideaId] ??
              enrichment.ideaDirections[ideaId] ??
              rules.ideaDirection(label),
          lowThreshold: enrichment.lowThresholdExisting.contains(ideaId),
          excludedSituations:
              enrichment.ideaExcludedSituations[ideaId] ?? const [],
          meta: metaFor('TXT ${cell.reference}'),
        ),
      );
    }
  }

  // K5: ergänzte Ideen je Bereich, Nummerierung fortgesetzt.
  for (final MapEntry(key: area, value: specs)
      in enrichment.addedIdeas.entries) {
    var count = ideas.where((i) => i.area == area).length;
    for (final spec in specs) {
      ideas.add(
        Idea(
          id: 'i.${area.code}.${(++count).toString().padLeft(2, '0')}',
          area: area,
          text: spec.text,
          direction: spec.direction,
          lowThreshold: spec.lowThreshold,
          excludedSituations:
              enrichment
                  .ideaExcludedSituations['i.${area.code}.${count.toString().padLeft(2, '0')}'] ??
              const [],
          meta: EntryMeta(
            source: '$_enrichSource, K5',
            editorial: EditorialStatus.edited,
          ),
        ),
      );
    }
  }

  // Ideen nur für eine aktive Lebenssituation (2026-12-01).
  for (final MapEntry(key: area, value: entries)
      in enrichment.situationIdeas.entries) {
    var count = ideas.where((i) => i.area == area).length;
    for (final e in entries) {
      ideas.add(
        Idea(
          id: 'i.${area.code}.${(++count).toString().padLeft(2, '0')}',
          area: area,
          text: e.spec.text,
          direction: e.spec.direction,
          lowThreshold: e.spec.lowThreshold,
          situations: e.only,
          meta: EntryMeta(
            source: '$_enrichSource (2026-12-01, Lebenssituation)',
            editorial: EditorialStatus.edited,
          ),
        ),
      );
    }
  }

  final entry = authored.entryContent();
  questions.addAll(entry.questions);
  options.addAll(entry.options);

  return Catalog(
    version: catalogVersion,
    questions: questions,
    options: options,
    paths: paths,
    ideas: ideas,
    crossLinkHints: hints,
    helpResources: authored.helpResources(),
  );
}

const _enrichSource = enrichment.source;

/// Option aus der Anreicherung: Regeln der Perspektive, ausdrücklich
/// gesetzte Merkmale haben Vorrang.
AnswerOption _enrichedOption(
  enrichment.O spec, {
  required String id,
  required LifeArea area,
  required Perspective perspective,
}) {
  final base = rules.annotate(
    id: id,
    area: area,
    perspective: perspective,
    label: spec.label,
    meta: EntryMeta(
      source: '$_enrichSource, ${spec.k}',
      editorial: EditorialStatus.edited,
    ),
  );
  if (base.isOther) return base;
  final json = base.toJson();
  void put(String key, List<Object>? list) {
    if (list == null) return;
    if (list.isEmpty) {
      json.remove(key);
    } else {
      json[key] = list;
    }
  }

  put('needs', spec.needs?.map((e) => e.code).toList());
  put('values', spec.values?.map((e) => e.code).toList());
  put('tensions', spec.tensions?.map((e) => e.toJson() as Object).toList());
  put('cross_links', spec.cross?.map((e) => e.code).toList());
  if (spec.direction != null) json['direction'] = spec.direction!.code;
  return AnswerOption.fromJson(json);
}

String _cleanLabel(String label) {
  var result = label.trim();
  // „Etwas anderes.“ einheitlich ohne Punkt.
  if (result == 'Etwas anderes.') result = 'Etwas anderes';
  return result;
}

/// Übernimmt Einträge des bisherigen Katalogs, die nicht mehr erzeugt
/// werden, als `deprecated`.
Catalog _keepDeprecated(Catalog built, Catalog? previous) {
  if (previous == null) return built;
  final ids = built.allIds;
  EntryMeta dep(EntryMeta m) => EntryMeta(
    source: m.source,
    reviewStatus: m.reviewStatus,
    editorial: m.editorial,
    deprecated: true,
  );
  final questions = [
    ...built.questions,
    for (final q in previous.questions)
      if (!ids.contains(q.id))
        Question.fromJson({...q.toJson(), ...dep(q.meta).toJson()}),
  ];
  final options = [
    ...built.options,
    for (final o in previous.options)
      if (!ids.contains(o.id))
        AnswerOption.fromJson({...o.toJson(), ...dep(o.meta).toJson()}),
  ];
  final paths = [
    ...built.paths,
    for (final p in previous.paths)
      if (!ids.contains(p.id))
        DeepeningPath.fromJson({...p.toJson(), ...dep(p.meta).toJson()}),
  ];
  final ideas = [
    ...built.ideas,
    for (final i in previous.ideas)
      if (!ids.contains(i.id))
        Idea.fromJson({...i.toJson(), ...dep(i.meta).toJson()}),
  ];
  return Catalog(
    version: built.version,
    questions: questions,
    options: options,
    paths: paths,
    ideas: ideas,
    crossLinkHints: built.crossLinkHints,
    helpResources: built.helpResources,
  );
}
