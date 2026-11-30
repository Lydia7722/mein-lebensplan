import 'package:flutter/material.dart';

/// Sichtbarer Hinweis der Test-Version (PO-Auftrag 2026-11-29, Abschnitt 5).
class TestVersionNote extends StatelessWidget {
  const TestVersionNote({super.key});

  static const text =
      'Test-Version: Inhalte vorläufig, keine psychologische Beratung.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
