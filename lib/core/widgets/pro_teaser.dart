import 'package:flutter/material.dart';

/// Reiner Hinweis auf die künftige Pro-Version — bewusst ohne Button und
/// ohne Tap-Ziel: Es gibt in der Free-Version noch keinen Kauf-Flow
/// (MASTER_SPEC.md Abschnitt 69/75 Phase 10, ADR-008 setzt Login/Backend
/// voraus). Ein Button ohne echte Funktion dahinter würde wie ein
/// Demo-Einschränkung wirken ("Die kostenlose Version darf nicht wie eine
/// Demo wirken.", MASTER_SPEC.md Abschnitt 69) — hier geht es nur um
/// ehrliche Kommunikation, was später dazukommt.
class ProTeaser extends StatelessWidget {
  const ProTeaser({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Demnächst in Plus',
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
