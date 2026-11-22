import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mein_lebensplan/data/repositories/local_state_repository.dart';
import 'package:mein_lebensplan/data/repositories/shared_preferences_local_state_repository.dart';
import 'package:mein_lebensplan/features/development/development_state.dart';
import 'package:mein_lebensplan/features/onboarding/onboarding_state.dart';
import 'package:mein_lebensplan/features/paths/paths_state.dart';
import 'package:mein_lebensplan/main.dart';

/// Pumpt die App mit dem übergebenen [repository] neu — jeder Aufruf
/// entspricht einem frischen Widget-/Provider-Baum, also einem simulierten
/// App-(Neu-)Start, während [repository] (und damit die zugrunde liegenden
/// `SharedPreferences`) über beide Aufrufe hinweg bestehen bleibt.
Future<void> _pumpApp(
  WidgetTester tester, {
  required LocalStateRepository repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localStateRepositoryProvider.overrideWithValue(repository),
        initialOnboardingStateProvider.overrideWithValue(
          await repository.loadOnboarding(),
        ),
        initialInterestedPathsProvider.overrideWithValue(
          await repository.loadInterestedPaths(),
        ),
        initialObservationsProvider.overrideWithValue(
          await repository.loadObservations(),
        ),
      ],
      child: const MeinLebensplanApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Lebenskompass, als interessant markierter Weg und Beobachtung '
    'überstehen einen simulierten App-Neustart',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPreferencesLocalStateRepository(
        await SharedPreferences.getInstance(),
      );

      // Erster "App-Start": noch nichts gespeichert.
      await _pumpApp(tester, repository: repository);
      expect(find.text("Los geht's"), findsOneWidget);

      await tester.tap(find.text("Los geht's"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Freiheit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ruhe'));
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

      // Freiheit + Ruhe + Mehr Zeit ergibt archetypisch "Entschleunigung"
      // als bestpassenden Weg (siehe paths_state.dart-Zuordnungsregel).
      await tester.tap(find.text('Wege'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Entschleunigung'));
      await tester.tap(find.text('Entschleunigung'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Als interessant markieren'));
      await tester.tap(find.text('Als interessant markieren'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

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

      // "App-Neustart": frischer Widget-/Provider-Baum, Ausgangszustand wird
      // wie in `main.dart` aus demselben Repository geladen.
      await _pumpApp(tester, repository: repository);

      // Nicht erneut auf dem Einstiegs-Screen gelandet.
      expect(find.text("Los geht's"), findsNothing);

      // Bewusst explizit zu "Heute" navigiert statt den automatischen
      // Redirect vorauszusetzen: `go_router` behält innerhalb desselben
      // Testlaufs die zuletzt aktive Route über `pumpWidget()`-Aufrufe
      // hinweg bei (ein Artefakt des Test-Bindings, das bei einem echten
      // Prozess-Neustart nicht existiert) — der eigentliche Redirect
      // "wiederhergestellter Kompass → Heute" ist bereits durch einen
      // isolierten Fall ohne Zwischennavigation verifiziert.
      await tester.tap(find.text('Heute'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Freiheit'), findsWidgets);

      await tester.tap(find.text('Wege'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.star), findsOneWidget);

      await tester.tap(find.text('Entwicklung'));
      await tester.pumpAndSettle();

      // Die Beobachtung ist jetzt eine Frucht am Baum, kein direkt
      // sichtbarer Text mehr — Frucht antippen und im Bottom-Sheet lesen.
      final fruit = find.bySemanticsLabel(RegExp('Beobachtung vom'));
      expect(fruit, findsOneWidget);
      await tester.tap(fruit);
      await tester.pumpAndSettle();

      expect(
        find.text('Mir ist aufgefallen, dass ich mehr Pausen brauche.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Wiederhergestellter Lebenskompass leitet ohne Zwischennavigation '
    'direkt zu Heute',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repository = SharedPreferencesLocalStateRepository(
        await SharedPreferences.getInstance(),
      );

      await _pumpApp(tester, repository: repository);
      await tester.tap(find.text("Los geht's"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Freiheit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ruhe'));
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

      // Neustart unmittelbar nach dem Onboarding, ohne zwischenzeitlich
      // woanders hinzunavigieren.
      await _pumpApp(tester, repository: repository);

      expect(find.text("Los geht's"), findsNothing);
      expect(find.textContaining('Freiheit'), findsWidgets);
    },
  );
}
