// S9 (P4): bisherige Onboarding-Antworten – einmaliger Hinweis im Kompass.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/data/repositories/local_state_repository.dart';
import 'package:mein_lebensplan/features/life_compass/life_compass_screen.dart';
import 'package:mein_lebensplan/features/onboarding/onboarding_state.dart';
import 'package:mein_lebensplan/main.dart';

import '../../support/legacy_compass.dart';

void main() {
  Future<ProviderContainer> openCompass(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: MeinLebensplanApp()));
    await tester.pumpAndSettle();
    await seedLegacyCompassAndOpenToday(tester);
    await tester.tap(find.text('Kompass'));
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(LifeCompassScreen)),
    );
  }

  testWidgets('„Löschen“ entfernt die bisherigen Antworten', (tester) async {
    final c = await openCompass(tester);
    expect(find.text(LegacyCompassTexts.hint), findsOneWidget);
    await tester.tap(find.text(LegacyCompassTexts.delete));
    await tester.pumpAndSettle();
    expect(c.read(onboardingProvider).value, isNull);
    expect(
      c.read(localFlagsProvider),
      contains(LocalFlag.legacyCompassDecided),
    );
    expect(find.text('Dein erster Kompass'), findsNothing);
  });

  testWidgets('„Übernehmen“ behält sie, der Hinweis verschwindet', (
    tester,
  ) async {
    final c = await openCompass(tester);
    await tester.tap(find.text(LegacyCompassTexts.keep));
    await tester.pumpAndSettle();
    expect(c.read(onboardingProvider).value?.label, 'Freiheit');
    expect(find.text(LegacyCompassTexts.hint), findsNothing);
    expect(find.text('Dein erster Kompass'), findsOneWidget);
  });
}
