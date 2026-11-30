import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mein_lebensplan/features/help/test_version_note.dart';
import 'package:mein_lebensplan/features/reflection/reflection_texts.dart';
import 'package:mein_lebensplan/features/today/today_screen.dart';
import 'package:mein_lebensplan/main.dart';

import '../../support/legacy_compass.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MeinLebensplanApp()));
  await tester.pumpAndSettle();
}

/// Durchläuft den Onboarding-Flow (wählt jeweils die erste Option) bis
/// "Heute" erreicht ist. Landet dabei auf dem Weg "Freiheit"/"Sicherheit"/
/// "Mehr Zeit" als Antworten — das ergibt archetypisch "Verwurzelung" als
/// bestpassenden Weg (siehe `paths_state.dart`-Zuordnungsregel).
Future<void> _completeOnboarding(WidgetTester tester) =>
    seedLegacyCompassAndOpenToday(
      tester,
      labels: const ['Freiheit', 'Sicherheit', 'Mehr Zeit'],
    );

void main() {
  testWidgets(
    'Heute zeigt nach Onboarding weder Wege- noch Beobachtungshinweis, '
    'solange nichts markiert oder festgehalten wurde',
    (tester) async {
      await _pumpApp(tester);
      await _completeOnboarding(tester);

      expect(find.textContaining('beschäftigt hat'), findsNothing);
      expect(
        find.text('Du hast zuletzt etwas für dich festgehalten.'),
        findsNothing,
      );
    },
  );

  testWidgets('Ein als interessant markierter Weg wird auf Heute erwähnt', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _completeOnboarding(tester);

    await tester.tap(find.text('Wege'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Verwurzelung'));
    await tester.tap(find.text('Verwurzelung'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Als interessant markieren'));
    await tester.tap(find.text('Als interessant markieren'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Heute'));
    await tester.pumpAndSettle();

    expect(
      find.text('Ein Weg, der dich zuletzt beschäftigt hat: Verwurzelung.'),
      findsOneWidget,
    );
  });

  testWidgets('Eine festgehaltene Beobachtung wird auf Heute erwähnt', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _completeOnboarding(tester);

    await tester.tap(find.text('Entwicklung'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Mir ist aufgefallen, dass ich mehr Pausen brauche.',
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Festhalten'));
    await tester.tap(find.text('Festhalten'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Heute'));
    await tester.pumpAndSettle();

    expect(
      find.text('Du hast zuletzt etwas für dich festgehalten.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Nach dem Löschen zeigt Heute wieder den ruhigen Ausgangszustand',
    (tester) async {
      await _pumpApp(tester);
      await _completeOnboarding(tester);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Alle Daten löschen'));
      await tester.tap(find.text('Alle Daten löschen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Löschen'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Heute'));
      await tester.pumpAndSettle();

      expect(find.text(TodayTexts.empty), findsOneWidget);
      expect(find.text(ReflectionTexts.openEntry), findsOneWidget);
      expect(find.text(TestVersionNote.text), findsOneWidget);
    },
  );
}
