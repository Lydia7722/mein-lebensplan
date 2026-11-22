import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mein_lebensplan/main.dart';

void main() {
  testWidgets(
    'App startet ohne Auth/Supabase mit dem Onboarding-Welcome-Screen',
    (tester) async {
      // Bewusst ohne jedes Auth-Override: belegt, dass der Free-Startpfad
      // weder `authRepositoryProvider` noch einen initialisierten
      // Supabase-Client benötigt (main.dart ruft `Supabase.initialize()`
      // im Free-Pfad nicht mehr auf).
      await tester.pumpWidget(
        const ProviderScope(child: MeinLebensplanApp()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mein Lebensplan'), findsOneWidget);
      expect(find.text("Los geht's"), findsOneWidget);
    },
  );
}
