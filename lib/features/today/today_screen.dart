import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/main_bottom_navigation.dart';
import '../help/help_screen.dart';
import '../help/test_version_note.dart';
import '../development/development_state.dart';
import '../onboarding/onboarding_state.dart';
import '../paths/paths_state.dart';
import '../possibilities/experiment_evaluation_screen.dart';
import '../reflection/reflection_controller.dart';
import '../reflection/reflection_texts.dart';

abstract final class TodayTexts {
  // S9: ersetzt den Verweis auf das bisherige Onboarding (P6).
  static const empty =
      'Du musst heute nichts erledigen. Wenn du magst, schau in Ruhe auf '
      'das, was dich gerade beschäftigt.';
}

/// Der tägliche Anker nach dem Onboarding (MASTER_SPEC.md Abschnitt 19/60).
///
/// Bewusst ruhig: keine Kacheln, kein Dashboard, kein künstlicher CTA.
/// Spiegelt ehrlich zurück, was an lokalem Zustand bereits existiert
/// (Lebenskompass, als interessant markierte Wege, Reflexion) — keine
/// Persistenz, kein Backend, keine KI, keine erfundenen Erkenntnisse.
/// Gibt es nichts zu zeigen, schweigt der Screen dazu (Regel 12).
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  // Bewusst kein distanziertes "Guten Tag" (Nutzerfeedback: wirkt kalt) —
  // die App soll sich wie ein vertrauter Coach anfühlen, nicht wie eine
  // Behörde (MASTER_SPEC.md Abschnitt 18: "warm", "persönlich", nicht
  // "kalt"/"technisch").
  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Guten Morgen';
    if (hour < 18) return 'Schön, dass du da bist';
    return 'Guten Abend';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingProvider);
    final textTheme = Theme.of(context).textTheme;
    final hasCompass =
        onboarding.value != null ||
        onboarding.need != null ||
        onboarding.wish != null;

    return Scaffold(
      appBar: AppBar(actions: const [HelpAccessButton()]),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${_greeting()}.', style: textTheme.displaySmall),
                  const SizedBox(height: 24),
                  if (hasCompass)
                    ..._filledState(context, ref, textTheme, onboarding)
                  else
                    ..._emptyState(context, textTheme),
                  const SizedBox(height: 32),
                  const _ReflectionEntry(),
                  const SizedBox(height: 32),
                  const TestVersionNote(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const MainBottomNavigation(currentIndex: 0),
    );
  }

  List<Widget> _emptyState(BuildContext context, TextTheme textTheme) {
    return [Text(TodayTexts.empty, style: textTheme.bodyLarge)];
  }

  List<Widget> _filledState(
    BuildContext context,
    WidgetRef ref,
    TextTheme textTheme,
    OnboardingState onboarding,
  ) {
    final valuePhrase = onboarding.value?.phrase ?? 'dir wichtige Dinge';
    final needPhrase = onboarding.need?.phrase ?? 'das, was dir gerade fehlt';
    final wishPhrase = onboarding.wish?.phrase ?? 'ein neuer Anfang';

    final interestedIds = ref.watch(interestedPathsProvider);
    final interestedTitles = ref
        .watch(pathsProvider)
        .where((path) => interestedIds.contains(path.id))
        .map((path) => path.title)
        .toList();
    final hasObservations = ref.watch(observationsProvider).isNotEmpty;

    return [
      Text(
        'Dir ist gerade $valuePhrase wichtig, du brauchst vor allem '
        '$needPhrase — und du wünschst dir, $wishPhrase.',
        style: textTheme.bodyLarge,
      ),
      const SizedBox(height: 24),
      Text(
        'Du musst heute nichts erledigen. Es reicht, wenn du für einen '
        'Moment ankommst.',
        style: textTheme.bodyMedium,
      ),
      if (interestedTitles.isNotEmpty) ...[
        const SizedBox(height: 24),
        Text(
          interestedTitles.length == 1
              ? 'Ein Weg, der dich zuletzt beschäftigt hat: '
                    '${interestedTitles.first}.'
              : 'Wege, die dich zuletzt beschäftigt haben: '
                    '${interestedTitles.join(', ')}.',
          style: textTheme.bodyMedium,
        ),
      ],
      if (hasObservations) ...[
        const SizedBox(height: 24),
        Text(
          'Du hast zuletzt etwas für dich festgehalten.',
          style: textTheme.bodyMedium,
        ),
      ],
    ];
  }
}

/// Einstieg in die Reflexion (NF §5.1) und Wiederaufnahme einer offenen
/// Sitzung (NF §14: höchstens ein offenes Element).
class _ReflectionEntry extends ConsumerWidget {
  const _ReflectionEntry();

  Future<void> _open(BuildContext context, WidgetRef ref, String query) async {
    await context.push('/reflection?$query');
    ref.invalidate(openReflectionSessionProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(openReflectionSessionProvider).value;
    final due = ref.watch(dueExperimentProvider).value;
    final textTheme = Theme.of(context).textTheme;
    // Reihenfolge nach NF §14: fällige Auswertung vor pausierter Sitzung.
    if (due != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wie ist dein Versuch „${due.what}“ gelaufen?',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () async {
              await context.push('/experiment/${due.id}');
              ref.invalidate(experimentsProvider);
            },
            child: const Text('Kurz zurückschauen'),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => _open(context, ref, 'entry=open'),
            child: const Text(ReflectionTexts.openEntry),
          ),
        ],
      );
    }
    if (open != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ReflectionTexts.resumeQuestion, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () =>
                    _open(context, ref, 'entry=resume&session=${open.id}'),
                child: const Text(ReflectionTexts.resume),
              ),
              OutlinedButton(
                onPressed: () =>
                    _open(context, ref, 'entry=restart&session=${open.id}'),
                child: const Text(ReflectionTexts.startNew),
              ),
            ],
          ),
        ],
      );
    }
    return OutlinedButton(
      onPressed: () => _open(context, ref, 'entry=open'),
      child: const Text(ReflectionTexts.openEntry),
    );
  }
}
