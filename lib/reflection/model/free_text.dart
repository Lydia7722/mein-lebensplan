// Freitext des Nutzers als undurchsichtiger Typ.
//
// Präzisierung 6 (docs/technik/UMSETZUNGSPLAN_LEBENSKOMPASS.md §5.6):
// Free speichert Freitext, interpretiert ihn aber nicht. Der Methodik-Kern
// (`lib/reflection/`) und der Katalog (`lib/content/`) dürfen den Inhalt
// nicht lesen. Dieser Typ bietet deshalb keine String-Operationen an.
// Lesen ist nur über [reveal] möglich; ein Architekturtest stellt sicher,
// dass `reveal(` außerhalb dieser Datei nur in `lib/features/` und
// `lib/data/` vorkommt (Anzeige und Speicherung).

/// Ein vom Nutzer eingegebener Freitext.
final class FreeText {
  const FreeText._(this._value);

  /// Erstellt einen Freitext aus einer Nutzereingabe.
  factory FreeText.fromUser(String value) => FreeText._(value);

  final String _value;

  /// Gibt den Inhalt für Anzeige oder Speicherung frei.
  ///
  /// Nicht im Methodik-Kern verwenden.
  String reveal() => _value;

  @override
  String toString() => 'FreeText(…)';

  // Bewusst keine Gleichheit über den Inhalt: Zwei Freitexte sind für die
  // Logik nie „gleich“ oder „ungleich“ aufgrund ihres Wortlauts.
}
