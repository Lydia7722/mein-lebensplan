import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mein_lebensplan/main.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MeinLebensplanApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Onboarding-Flow führt von Welcome über drei Fragen zur Auswertung '
    'bis zu Heute',
    (tester) async {
      await _pumpApp(tester);

      await tester.tap(find.text("Los geht's"));
      await tester.pumpAndSettle();
      expect(find.text('Frage 1 von 3'), findsOneWidget);

      await tester.tap(find.text('Freiheit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      expect(find.text('Frage 2 von 3'), findsOneWidget);

      await tester.tap(find.text('Ruhe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      expect(find.text('Frage 3 von 3'), findsOneWidget);

      await tester.tap(find.text('Mehr Zeit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zu deiner Auswertung'));
      await tester.pumpAndSettle();

      expect(find.text('Deine ersten Anhaltspunkte'), findsOneWidget);
      expect(find.textContaining('Freiheit'), findsOneWidget);
      expect(find.textContaining('Ruhe'), findsOneWidget);
      expect(
        find.textContaining('mehr Zeit für dich zu haben'),
        findsOneWidget,
      );

      // Weiter zu "Heute" — ohne Auth-Gate, kein Sign-in dazwischen.
      await tester.ensureVisible(find.text('Weiter zu Mein Lebensplan'));
      await tester.tap(find.text('Weiter zu Mein Lebensplan'));
      await tester.pumpAndSettle();

      expect(find.textContaining('nichts erledigen'), findsOneWidget);
      expect(find.textContaining('Freiheit'), findsOneWidget);
      expect(find.textContaining('Ruhe'), findsOneWidget);
      expect(
        find.textContaining('mehr Zeit für dich zu haben'),
        findsOneWidget,
      );
      expect(find.text('E-Mail'), findsNothing);
    },
  );

  testWidgets(
    'Weiter-Button ist erst nach Auswahl einer Antwort aktiv',
    (tester) async {
      await _pumpApp(tester);

      await tester.tap(find.text("Los geht's"));
      await tester.pumpAndSettle();

      final weiterButtonFinder = find.widgetWithText(FilledButton, 'Weiter');
      final weiterButton = tester.widget<FilledButton>(weiterButtonFinder);
      expect(weiterButton.onPressed, isNull);

      await tester.tap(find.text('Freiheit'));
      await tester.pumpAndSettle();

      final activeWeiterButton = tester.widget<FilledButton>(
        weiterButtonFinder,
      );
      expect(activeWeiterButton.onPressed, isNotNull);
    },
  );

  testWidgets(
    'Zurück-Navigation funktioniert und läuft nicht in einen Dead End',
    (tester) async {
      await _pumpApp(tester);

      await tester.tap(find.text("Los geht's"));
      await tester.pumpAndSettle();
      expect(find.text('Frage 1 von 3'), findsOneWidget);

      // Zurück von Frage 1 -> Welcome
      await tester.tap(find.text('Zurück'));
      await tester.pumpAndSettle();
      expect(find.text("Los geht's"), findsOneWidget);

      // Erneut vor bis Frage 2, dann zurück zu Frage 1
      await tester.tap(find.text("Los geht's"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Freiheit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      expect(find.text('Frage 2 von 3'), findsOneWidget);

      await tester.tap(find.text('Zurück'));
      await tester.pumpAndSettle();
      expect(find.text('Frage 1 von 3'), findsOneWidget);
    },
  );
}
