// Präzisierung 6 (Plan §5.6): Free speichert Freitext, interpretiert ihn
// aber nicht. Der Methodik-Kern und der Katalog dürfen den Inhalt eines
// Freitexts nicht lesen.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mein_lebensplan/reflection/model/free_text.dart';

const _protectedDirs = ['lib/reflection', 'lib/content'];
const _allowedFile = 'free_text.dart';

void main() {
  test('kein Zugriff auf Freitext-Inhalt im Methodik-Kern', () {
    final violations = <String>[];
    for (final dir in _protectedDirs) {
      final directory = Directory(dir);
      if (!directory.existsSync()) continue;
      for (final file
          in directory
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart'))) {
        if (file.uri.pathSegments.last == _allowedFile) continue;
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          if (lines[i].contains('reveal(')) {
            violations.add('${file.path}:${i + 1}');
          }
        }
      }
    }
    expect(
      violations,
      isEmpty,
      reason:
          'FreeText.reveal() darf nur in lib/features/ und lib/data/ '
          'verwendet werden',
    );
  });

  test(
    'FreeText gibt seinen Inhalt nicht über toString oder Gleichheit preis',
    () {
      final a = FreeText.fromUser('Ich bin erschöpft');
      final b = FreeText.fromUser('Ich bin erschöpft');
      expect(a.toString(), isNot(contains('erschöpft')));
      expect(a == b, isFalse);
      expect(a.reveal(), 'Ich bin erschöpft');
    },
  );
}
