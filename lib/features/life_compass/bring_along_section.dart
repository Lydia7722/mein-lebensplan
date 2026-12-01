// „Was ich mitbringe“ (REFLEXIONSMODELL.md §5, O9 entschieden 2026-12-01):
// eine vom Nutzer geführte Sammlung in seinen Worten, gruppiert nach
// Interessen, Fähigkeiten und Stärken, Erfahrungen, Unterstützung durch
// andere. Ohne Rangfolge, Punktwerte oder Profilsatz. Aufnahme nur auf
// ausdrücklichen Wunsch; jeder Eintrag ist datiert und löschbar.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/reflection/stored_models.dart';
import '../../data/repositories/reflection_repository.dart';

final bringAlongProvider = FutureProvider<List<BringAlongItem>>((ref) async {
  try {
    return await ref.watch(reflectionRepositoryProvider).bringAlong();
  } catch (_) {
    return const [];
  }
});

abstract final class BringAlongTexts {
  static const title = 'Was ich mitbringe';
  static const intro =
      'Was du kannst, was dich interessiert und was dich trägt. In deinen '
      'Worten.';
  static const empty = 'Hier ist noch nichts eingetragen.';
  static const add = 'Ergänzen';
  static const addTitle = 'Etwas ergänzen';
  static const field = 'In deinen Worten';
  static const save = 'Hinzufügen';
  static const cancel = 'Abbrechen';
  static const delete = 'Löschen';
}

class BringAlongSection extends ConsumerWidget {
  const BringAlongSection({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<(String, BringAlongGroup)>(
      context: context,
      builder: (_) => const _AddDialog(),
    );
    if (result == null) return;
    try {
      final now = DateTime.now();
      await ref
          .read(reflectionRepositoryProvider)
          .addBringAlong(
            BringAlongItem(
              id: 'own/${now.microsecondsSinceEpoch}',
              text: result.$1,
              group: result.$2.code,
              createdAt: now,
            ),
          );
    } catch (_) {
      // Ohne Datenbank bleibt die Sammlung unverändert.
    }
    ref.invalidate(bringAlongProvider);
  }

  Future<void> _delete(WidgetRef ref, BringAlongItem item) async {
    try {
      await ref.read(reflectionRepositoryProvider).removeBringAlong(item.id);
    } catch (_) {}
    ref.invalidate(bringAlongProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final items = ref.watch(bringAlongProvider).value ?? const [];
    String date(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(BringAlongTexts.title, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(BringAlongTexts.intro, style: textTheme.bodySmall),
            const SizedBox(height: 8),
            if (items.isEmpty) const Text(BringAlongTexts.empty),
            for (final group in BringAlongGroup.values)
              if (items.any((i) => i.group == group.code)) ...[
                const SizedBox(height: 8),
                Text(group.label, style: textTheme.labelLarge),
                for (final item in items.where((i) => i.group == group.code))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.text),
                    subtitle: Text(date(item.createdAt)),
                    trailing: IconButton(
                      tooltip: BringAlongTexts.delete,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(ref, item),
                    ),
                  ),
              ],
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text(BringAlongTexts.add),
              onPressed: () => _add(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddDialog extends StatefulWidget {
  const _AddDialog();

  @override
  State<_AddDialog> createState() => _AddDialogState();
}

class _AddDialogState extends State<_AddDialog> {
  final _text = TextEditingController();
  BringAlongGroup _group = BringAlongGroup.interests;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(BringAlongTexts.addTitle),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _text,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: BringAlongTexts.field,
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in BringAlongGroup.values)
                ChoiceChip(
                  label: Text(g.label),
                  selected: _group == g,
                  onSelected: (_) => setState(() => _group = g),
                ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text(BringAlongTexts.cancel),
      ),
      FilledButton(
        onPressed: _text.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, (_text.text.trim(), _group)),
        child: const Text(BringAlongTexts.save),
      ),
    ],
  );
}
