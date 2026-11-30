// S9: Das bisherige Onboarding ist ersetzt (P6). Tests, die einen
// bisherigen Lebenskompass brauchen, legen ihn direkt an (wie nach einer
// Migration aus SharedPreferences, P4) und gehen dann über „Erst einmal
// umschauen“ zu „Heute“.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/features/onboarding/onboarding_state.dart';
import 'package:mein_lebensplan/features/onboarding/onboarding_welcome_screen.dart';
import 'package:mein_lebensplan/main.dart';

Future<void> seedLegacyCompassAndOpenToday(
  WidgetTester tester, {
  List<String> labels = const ['Freiheit', 'Ruhe', 'Mehr Zeit'],
}) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MeinLebensplanApp)),
  );
  final notifier = container.read(onboardingProvider.notifier);
  for (var i = 0; i < labels.length; i++) {
    notifier.selectAnswer(
      i,
      onboardingQuestions[i].options.firstWhere((o) => o.label == labels[i]),
    );
  }
  await tester.tap(find.text(OnboardingWelcomeScreen.lookAround));
  await tester.pumpAndSettle();
}
