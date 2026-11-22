// Lädt den Inhaltskatalog aus dem App-Paket (offline, ADR-011/ADR-017).

import 'dart:convert';

import 'package:flutter/services.dart';

import '../reflection/model/catalog.dart';
import 'catalog_validator.dart';

const String catalogAssetPath = 'assets/content/catalog.v1.json';

/// Wird geworfen, wenn der Katalog strukturell fehlerhaft ist.
final class CatalogLoadException implements Exception {
  const CatalogLoadException(this.errors);

  final List<String> errors;

  @override
  String toString() =>
      'CatalogLoadException: ${errors.length} Fehler, z. B. ${errors.first}';
}

/// Parst und prüft einen Katalog aus JSON-Text.
Catalog parseCatalog(String source) {
  final catalog = Catalog.fromJson(jsonDecode(source) as Map<String, dynamic>);
  final report = validateCatalog(catalog);
  if (!report.isValid) throw CatalogLoadException(report.errors);
  return catalog;
}

/// Lädt den Katalog aus dem Asset-Bundle.
Future<Catalog> loadCatalog([AssetBundle? bundle]) async {
  final source = await (bundle ?? rootBundle).loadString(catalogAssetPath);
  return parseCatalog(source);
}
