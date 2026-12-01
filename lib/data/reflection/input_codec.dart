// Speicherformat des Eingabeprotokolls (Plan §3.3).
//
// Der Zustand einer Sitzung wird aus diesem Protokoll gefaltet. Das Format
// ist versioniert (`v`); neue Eingabearten bekommen neue Typkennungen,
// bestehende werden nie umgedeutet.
//
// Freitext wird hier zum Speichern gelesen (`reveal`). Das ist in der
// Datenschicht erlaubt (Plan §5.6); ausgewertet wird er nirgends.

import '../../reflection/engine/inputs.dart';
import '../../reflection/model/free_text.dart';
import '../../reflection/model/vocabulary.dart';

const int inputCodecVersion = 1;

Map<String, Object?> encodeInput(ReflectionInput input) {
  final Map<String, Object?> body = switch (input) {
    StartSession() => {
      't': 'start',
      'direct': input.direct,
      if (input.area != null) 'area': input.area!.code,
    },
    AnswerGiven() => {
      't': 'answer',
      'q': input.questionId,
      'o': input.optionIds,
      if (input.freeText != null) 'text': input.freeText!.reveal(),
    },
    AnswerRevised() => {
      't': 'revise',
      'a': input.answerId,
      'o': input.optionIds,
      if (input.freeText != null) 'text': input.freeText!.reveal(),
    },
    Control() => {'t': 'control', 'k': input.kind.name},
    OtherDirection() => {
      't': 'direction',
      if (input.perspective != null) 'p': input.perspective!.code,
      if (input.area != null) 'area': input.area!.code,
    },
    ChooseOffer() => {'t': 'choose', 'k': input.optionKey},
    RejectOffer() => {
      't': 'reject',
      'k': input.optionKey,
      'later': input.later,
    },
    FlowStepAnswered() => {
      't': 'flow_step',
      if (input.freeText != null) 'text': input.freeText!.reveal(),
    },
    FlowFinished() => {
      't': 'flow_end',
      'outcome': input.outcome.name,
      if (input.selectedArea != null) 'area': input.selectedArea!.code,
      if (input.answerText != null) 'text': input.answerText!.reveal(),
    },
    ResumeSession() => {'t': 'resume'},
  };
  return {'v': inputCodecVersion, ...body};
}

/// Unbekannte oder beschädigte Einträge.
final class InputDecodeException implements Exception {
  const InputDecodeException(this.message);

  final String message;

  @override
  String toString() => 'InputDecodeException: $message';
}

ReflectionInput decodeInput(Map<String, Object?> json) {
  final version = json['v'];
  if (version is! int || version > inputCodecVersion) {
    throw InputDecodeException('Unbekannte Version $version');
  }
  FreeText? text() =>
      json['text'] == null ? null : FreeText.fromUser(json['text']! as String);
  List<String> options() =>
      (json['o'] as List<Object?>? ?? const []).cast<String>();
  LifeArea? area() =>
      json['area'] == null ? null : LifeArea.fromCode(json['area']! as String);

  try {
    return switch (json['t']) {
      'start' =>
        json['direct'] == true
            ? StartSession.direct(area())
            : const StartSession.open(),
      'answer' => AnswerGiven(
        json['q']! as String,
        optionIds: options(),
        freeText: text(),
      ),
      'revise' => AnswerRevised(
        json['a']! as String,
        optionIds: options(),
        freeText: text(),
      ),
      'control' => Control(ControlKind.values.byName(json['k']! as String)),
      'direction' =>
        json['p'] != null
            ? OtherDirection.perspective(
                Perspective.fromCode(json['p']! as String),
              )
            : OtherDirection.area(area()!),
      'choose' => ChooseOffer(json['k']! as String),
      'reject' => RejectOffer(
        json['k']! as String,
        later: json['later'] == true,
      ),
      'flow_step' => FlowStepAnswered(freeText: text()),
      'flow_end' => FlowFinished(
        FlowOutcome.values.byName(json['outcome']! as String),
        selectedArea: area(),
        answerText: text(),
      ),
      'resume' => const ResumeSession(),
      _ => throw InputDecodeException('Unbekannter Typ ${json['t']}'),
    };
  } on InputDecodeException {
    rethrow;
  } catch (e) {
    throw InputDecodeException('Beschädigter Eintrag: $e');
  }
}
