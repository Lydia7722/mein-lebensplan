import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../content/catalog_loader.dart';
import '../../reflection/engine/engine.dart';
import '../../reflection/model/catalog.dart';

/// Inhaltskatalog aus dem App-Paket (offline).
final catalogProvider = FutureProvider<Catalog>((ref) => loadCatalog());

/// Entscheidungslogik (R0–R12) für den geladenen Katalog.
final reflectionEngineProvider = FutureProvider<ReflectionEngine>((ref) async {
  final catalog = await ref.watch(catalogProvider.future);
  return ReflectionEngine(catalog);
});
