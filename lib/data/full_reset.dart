// „Alle Angaben zurücksetzen“: löscht alle lokalen Daten vollständig und
// absturzsicher (ADR-018, ADR-019).
//
// Ablauf:
// 1. Markierung „Zurücksetzen läuft“ setzen.
// 2. Bisherige Daten (SharedPreferences) löschen und darauf warten.
// 3. Reflexionsdatenbank löschen (einschließlich Journal und
//    beiseitegelegter Kopien).
// 4. Markierung entfernen.
//
// Wird die App zwischen 1 und 4 beendet, schließt der nächste Start das
// Zurücksetzen ab, bevor irgendetwas importiert wird (`bootstrapApp`).
// Dadurch können gelöschte Daten nie aus einem Altbestand zurückkehren.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'repositories/local_state_repository.dart';
import 'repositories/reflection_repository.dart';

class FullReset {
  const FullReset(this._local, this._reflection);

  final LocalStateRepository _local;
  final ReflectionRepository _reflection;

  Future<void> run() async {
    await _local.setResetPending(true);
    await _complete();
  }

  /// Schließt ein begonnenes Zurücksetzen ab (beim App-Start).
  Future<bool> completeIfPending() async {
    if (!await _local.isResetPending()) return false;
    await _complete();
    return true;
  }

  Future<void> _complete() async {
    await _local.clearAll();
    await _reflection.deleteAll();
    await _local.setResetPending(false);
  }
}

final fullResetProvider = Provider<FullReset>(
  (ref) => FullReset(
    ref.watch(localStateRepositoryProvider),
    ref.watch(reflectionRepositoryProvider),
  ),
);
