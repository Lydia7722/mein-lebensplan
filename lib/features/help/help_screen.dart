// Hilfe und Unterstützung (ADR-017, Plan §5.7).
//
// Unabhängig von der Reflexionslogik: Der Screen liest nur die festen
// Hilfehinweise aus dem Katalog (offline). Er hängt nicht vom
// Gesprächsstand, von Belastung, Schutzstatus oder Freitext ab und ist von
// jedem Hauptscreen aus erreichbar ([HelpAccessButton]).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../reflection/model/catalog.dart';
import '../reflection/reflection_providers.dart';
import '../reflection/reflection_texts.dart';

/// Symbol für den Hilfezugang in den AppBars aller Hauptscreens.
class HelpAccessButton extends StatelessWidget {
  const HelpAccessButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.support_outlined),
    tooltip: ReflectionTexts.help,
    onPressed: () => context.push('/help'),
  );
}

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(ReflectionTexts.help)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            Text(
              'Wenn es dir gerade nicht gut geht, musst du das nicht allein '
              'tragen.',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ...switch (catalog) {
              AsyncData(:final value) => [
                for (final h in _ordered(value.helpResources))
                  HelpResourceCard(resource: h),
              ],
              AsyncError() => [const _EmergencyFallback()],
              _ => [const Center(child: CircularProgressIndicator())],
            },
            const SizedBox(height: 16),
            Text(ReflectionTexts.helpProvisional, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  static List<HelpResource> _ordered(List<HelpResource> all) => [
    ...all.where((h) => h.areas.isEmpty && !h.meta.deprecated),
    ...all.where((h) => h.areas.isNotEmpty && !h.meta.deprecated),
  ];
}

class HelpResourceCard extends StatelessWidget {
  const HelpResourceCard({super.key, required this.resource});

  final HelpResource resource;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(resource.title, style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(resource.text, style: textTheme.bodyMedium),
            if (resource.contact != null) ...[
              const SizedBox(height: 8),
              SelectableText(resource.contact!, style: textTheme.titleSmall),
            ],
          ],
        ),
      ),
    );
  }
}

/// Falls der Katalog nicht geladen werden kann, bleibt der Notruf sichtbar.
class _EmergencyFallback extends StatelessWidget {
  const _EmergencyFallback();

  @override
  Widget build(BuildContext context) => const Card(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Text('In akuter Gefahr: Notruf 112 · Polizei 110'),
    ),
  );
}
