import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mein_lebensplan/main.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MeinLebensplanApp()));
  await tester.pumpAndSettle();
}

/// Durchläuft den Onboarding-Flow (wählt jeweils die erste Option) bis
/// "Heute" erreicht ist. Landet dabei auf dem Weg "Freiheit"/"Sicherheit"/
/// "Mehr Zeit" als Antworten — das ergibt archetypisch "Verwurzelung" als
/// bestpassenden Weg (siehe `paths_state.dart`-Zuordnungsregel).
Future<void> _completeOnboarding(WidgetTester tester) async {
  await tester.tap(find.text("Los geht's"));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Freiheit'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Weiter'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Sicherheit'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Weiter'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Mehr Zeit'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Zu deiner Auswertung'));
  await tester.pumpAndSettle();

  await tester.ensureVisible(find.text('Weiter zu Mein Lebensplan'));
  await tester.tap(find.text('Weiter zu Mein Lebensplan'));
  await tester.pumpAndSettle();
}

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

  testWidgets(
    'Ein als interessant markierter Weg wird auf Heute erwähnt',
    (tester) async {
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
    },
  );

  testWidgets(
    'Eine festgehaltene Beobachtung wird auf Heute erwähnt',
    (tester) async {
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
    },
  );

  testWidgets(
    'Nach dem Zurücksetzen lädt Heute wieder zum Onboarding ein',
    (tester) async {
      await _pumpApp(tester);
      await _completeOnboarding(tester);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Alle Angaben zurücksetzen'));
      await tester.tap(find.text('Alle Angaben zurücksetzen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zurücksetzen'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Heute'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('noch nicht ausgefüllt'),
        findsOneWidget,
      );
      expect(find.text('Jetzt starten'), findsOneWidget);

      await tester.tap(find.text('Jetzt starten'));
      await tester.pumpAndSettle();

      expect(find.text("Los geht's"), findsOneWidget);
    },
  );
}
