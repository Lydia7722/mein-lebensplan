import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mein_lebensplan/main.dart';

import '../../support/legacy_compass.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: MeinLebensplanApp()));
  await tester.pumpAndSettle();
}

/// Freiheit + Ruhe + Mehr Zeit ergibt archetypisch "Entschleunigung" als
/// bestpassenden Weg (siehe paths_state.dart-Zuordnungsregel).
Future<void> _completeOnboarding(WidgetTester tester) =>
    seedLegacyCompassAndOpenToday(tester);

void main() {
  testWidgets('Weitere Möglichkeiten/Fragen erweitern die Liste, ohne die '
      'ursprünglichen Einträge zu ersetzen', (tester) async {
    await _pumpApp(tester);
    await _completeOnboarding(tester);

    await tester.tap(find.text('Wege'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Entschleunigung'));
    await tester.tap(find.text('Entschleunigung'));
    await tester.pumpAndSettle();

    expect(find.byType(Checkbox), findsNWidgets(5)); // 3 Experimente + 2 Fragen

    await tester.ensureVisible(find.text('Weitere Möglichkeiten zeigen'));
    await tester.tap(find.text('Weitere Möglichkeiten zeigen'));
    await tester.pumpAndSettle();
    expect(find.text('Weitere Möglichkeiten zeigen'), findsNothing);

    await tester.ensureVisible(find.text('Weitere Fragen zeigen'));
    await tester.tap(find.text('Weitere Fragen zeigen'));
    await tester.pumpAndSettle();
    expect(find.text('Weitere Fragen zeigen'), findsNothing);

    // 3 + 2 weitere Experimente, 2 + 2 weitere Fragen.
    expect(find.byType(Checkbox), findsNWidgets(9));
  });

  testWidgets(
    'Eine abgehakte Möglichkeit erscheint als Frucht in "Entwicklung" und '
    'verschwindet beim erneuten Abhaken wieder',
    (tester) async {
      await _pumpApp(tester);
      await _completeOnboarding(tester);

      await tester.tap(find.text('Wege'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Entschleunigung'));
      await tester.tap(find.text('Entschleunigung'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(Checkbox).first);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      // Der Haken bleibt sichtbar bestehen (kein flüchtiger Button).
      final checkedBox = tester.widget<Checkbox>(find.byType(Checkbox).first);
      expect(checkedBox.value, isTrue);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entwicklung'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('Beobachtung vom')), findsOneWidget);

      await tester.tap(find.text('Wege'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Entschleunigung'));
      await tester.tap(find.text('Entschleunigung'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(Checkbox).first);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entwicklung'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('Beobachtung vom')), findsNothing);
    },
  );
}
