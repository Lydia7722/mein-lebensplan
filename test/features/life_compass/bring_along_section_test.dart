// „Was ich mitbringe“ im Kompass (O9, 2026-12-01): ansehen, ergänzen, löschen.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/data/reflection/stored_models.dart';
import 'package:mein_lebensplan/data/repositories/reflection_repository.dart';
import 'package:mein_lebensplan/features/life_compass/bring_along_section.dart';

final class _Fake implements ReflectionRepository {
  final items = <BringAlongItem>[
    BringAlongItem(
      id: 'a',
      text: 'Malen',
      group: 'interests',
      createdAt: DateTime(2026, 11, 30),
    ),
    BringAlongItem(
      id: 'b',
      text: 'Ich kann gut zuhören',
      group: 'strengths',
      createdAt: DateTime(2026, 11, 30),
    ),
  ];

  @override
  Future<List<BringAlongItem>> bringAlong() async => [...items];

  @override
  Future<void> addBringAlong(BringAlongItem item) async => items.add(item);

  @override
  Future<void> removeBringAlong(String id) async =>
      items.removeWhere((i) => i.id == id);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  testWidgets('gruppiert ansehen, ergänzen und löschen, ohne Rangfolge', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final fake = _Fake();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [reflectionRepositoryProvider.overrideWithValue(fake)],
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: BringAlongSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(BringAlongTexts.title), findsOneWidget);
    expect(find.text(BringAlongGroup.interests.label), findsOneWidget);
    expect(find.text(BringAlongGroup.strengths.label), findsOneWidget);
    expect(find.text('Malen'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);

    await tester.tap(find.text(BringAlongTexts.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Umzüge organisiert');
    await tester.tap(find.text(BringAlongGroup.experiences.label));
    await tester.pump();
    await tester.tap(find.text(BringAlongTexts.save));
    await tester.pumpAndSettle();
    expect(fake.items.last.group, 'experiences');
    expect(find.text('Umzüge organisiert'), findsOneWidget);

    await tester.tap(find.byTooltip(BringAlongTexts.delete).first);
    await tester.pumpAndSettle();
    expect(find.text('Malen'), findsNothing);
    expect(fake.items.map((i) => i.id), isNot(contains('a')));
  });
}
