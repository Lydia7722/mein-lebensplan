import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import 'development_state.dart';

const _monthNames = [
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];

String formatObservationDate(DateTime date) {
  return '${date.day}. ${_monthNames[date.month - 1]} ${date.year}';
}

/// Bewusst kein Fortschrittsbalken, kein Zähler, keine Bewertung — die
/// wachsende Zahl an Früchten erzählt die Entwicklung über Zeit für sich
/// selbst, ohne sie in eine Kennzahl zu übersetzen (MASTER_SPEC.md
/// Abschnitt 63/74: keine Punkte, Scores oder Fortschrittsmetriken).
///
/// Jede festgehaltene Beobachtung wird zu einer Frucht am Baum. Ein Tipp
/// auf eine Frucht öffnet die jeweilige Beobachtung. Jeder Hauptast
/// gabelt sich einmal in zwei schmalere Zweige — Früchte wachsen nur auf
/// diesen äußeren Zweigen, nicht auf dem dickeren inneren Ast, für eine
/// natürlichere Silhouette statt fünf einzelner gerader Linien.
class ObservationTree extends StatelessWidget {
  const ObservationTree({
    super.key,
    required this.observations,
    required this.onSelect,
  });

  final List<Observation> observations;
  final ValueChanged<Observation> onSelect;

  static const _maxVisibleFruits = 30;

  static const _branches = [
    (control: Alignment(-0.5, 0.15), end: Alignment(-0.76, -0.7)),
    (control: Alignment(-0.24, -0.15), end: Alignment(-0.4, -0.9)),
    (control: Alignment(0.0, -0.3), end: Alignment(0.0, -0.96)),
    (control: Alignment(0.24, -0.15), end: Alignment(0.4, -0.9)),
    (control: Alignment(0.5, 0.15), end: Alignment(0.76, -0.7)),
  ];

  static const _trunkTop = Alignment(0.0, 0.1);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sorted = [...observations]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final overflow = sorted.length > _maxVisibleFruits
        ? sorted.length - _maxVisibleFruits
        : 0;
    final visible = overflow > 0
        ? sorted.sublist(sorted.length - _maxVisibleFruits)
        : sorted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 260,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              final positions = _layoutFruits(visible, size);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: CustomPaint(painter: _TreePainter())),
                  for (final position in positions)
                    Positioned(
                      left: position.offset.dx - 16,
                      top: position.offset.dy - 16,
                      child: _Fruit(
                        observation: position.observation,
                        onTap: () => onSelect(position.observation),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        if (overflow > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Und $overflow frühere '
              '${overflow == 1 ? 'Beobachtung' : 'Beobachtungen'} davor.',
              style: textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  List<_FruitPosition> _layoutFruits(List<Observation> sorted, Size size) {
    if (sorted.isEmpty || size.isEmpty) return const [];

    final forks = _computeBranchForks(size);
    final subBranchCount = forks.length * 2; // je Gabelung: links + rechts

    final perBranchIndex = <int, int>{};
    for (var i = 0; i < sorted.length; i++) {
      perBranchIndex[i % subBranchCount] =
          (perBranchIndex[i % subBranchCount] ?? 0) + 1;
    }

    final seenPerBranch = <int, int>{};
    final positions = <_FruitPosition>[];
    for (var i = 0; i < sorted.length; i++) {
      final branchIndex = i % subBranchCount;
      final countOnBranch = perBranchIndex[branchIndex]!;
      final indexOnBranch = seenPerBranch[branchIndex] ?? 0;
      seenPerBranch[branchIndex] = indexOnBranch + 1;

      final t = countOnBranch == 1
          ? 0.8
          : 0.35 + 0.6 * (indexOnBranch / (countOnBranch - 1));

      final fork = forks[branchIndex ~/ 2];
      final onLeftTwig = branchIndex.isEven;
      final point = _quadraticBezierPoint(
        fork.forkPoint,
        onLeftTwig ? fork.leftControl : fork.rightControl,
        onLeftTwig ? fork.leftEnd : fork.rightEnd,
        t,
      );
      positions.add(_FruitPosition(sorted[i], point));
    }
    return positions;
  }
}

/// Geometrie eines einzelnen Hauptasts: der innere Abschnitt vom Stamm bis
/// zur Gabelung, plus die zwei daraus abzweigenden Zwillingszweige. Wird
/// sowohl beim Zeichnen ([_TreePainter]) als auch bei der Fruchtplatzierung
/// verwendet, damit beides exakt zueinanderpasst.
class _BranchFork {
  const _BranchFork({
    required this.start,
    required this.innerControl,
    required this.forkPoint,
    required this.leftControl,
    required this.leftEnd,
    required this.rightControl,
    required this.rightEnd,
  });

  final Offset start;
  final Offset innerControl;
  final Offset forkPoint;
  final Offset leftControl;
  final Offset leftEnd;
  final Offset rightControl;
  final Offset rightEnd;
}

const _forkT = 0.62;

List<_BranchFork> _computeBranchForks(Size size) {
  final rect = Offset.zero & size;
  final start = _withinRect(ObservationTree._trunkTop, rect);
  return [
    for (final branch in ObservationTree._branches)
      _forkFor(
        start,
        _withinRect(branch.control, rect),
        _withinRect(branch.end, rect),
      ),
  ];
}

_BranchFork _forkFor(Offset start, Offset control, Offset end) {
  final forkPoint = _quadraticBezierPoint(start, control, end, _forkT);
  final innerControl = Offset.lerp(start, control, _forkT)!;
  final toEnd = end - forkPoint;
  return _BranchFork(
    start: start,
    innerControl: innerControl,
    forkPoint: forkPoint,
    leftControl: forkPoint + _rotate(toEnd * 0.55, -0.2),
    leftEnd: forkPoint + _rotate(toEnd, -0.42),
    rightControl: forkPoint + _rotate(toEnd * 0.55, 0.2),
    rightEnd: forkPoint + _rotate(toEnd, 0.42),
  );
}

Offset _quadraticBezierPoint(Offset p0, Offset p1, Offset p2, double t) {
  final oneMinusT = 1 - t;
  final x =
      oneMinusT * oneMinusT * p0.dx + 2 * oneMinusT * t * p1.dx + t * t * p2.dx;
  final y =
      oneMinusT * oneMinusT * p0.dy + 2 * oneMinusT * t * p1.dy + t * t * p2.dy;
  return Offset(x, y);
}

Offset _rotate(Offset vector, double radians) {
  final cosA = math.cos(radians);
  final sinA = math.sin(radians);
  return Offset(
    vector.dx * cosA - vector.dy * sinA,
    vector.dx * sinA + vector.dy * cosA,
  );
}

Offset _withinRect(Alignment alignment, Rect rect) =>
    alignment.alongSize(rect.size) + rect.topLeft;

class _FruitPosition {
  _FruitPosition(this.observation, this.offset);

  final Observation observation;
  final Offset offset;
}

class _TreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final trunkTop = _withinRect(ObservationTree._trunkTop, rect);
    final trunkStart = Offset(trunkTop.dx, size.height);

    final trunkPaint = Paint()
      ..color = AppPalette.charcoal
      ..strokeWidth = size.width * 0.035
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(trunkStart, trunkTop, trunkPaint);

    final branchPaint = Paint()
      ..color = AppPalette.charcoal.withValues(alpha: 0.72)
      ..strokeWidth = size.width * 0.016
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final twigPaint = Paint()
      ..color = AppPalette.charcoal.withValues(alpha: 0.62)
      ..strokeWidth = size.width * 0.010
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final fork in _computeBranchForks(size)) {
      final inner = Path()
        ..moveTo(fork.start.dx, fork.start.dy)
        ..quadraticBezierTo(
          fork.innerControl.dx,
          fork.innerControl.dy,
          fork.forkPoint.dx,
          fork.forkPoint.dy,
        );
      canvas.drawPath(inner, branchPaint);

      final left = Path()
        ..moveTo(fork.forkPoint.dx, fork.forkPoint.dy)
        ..quadraticBezierTo(
          fork.leftControl.dx,
          fork.leftControl.dy,
          fork.leftEnd.dx,
          fork.leftEnd.dy,
        );
      canvas.drawPath(left, twigPaint);

      final right = Path()
        ..moveTo(fork.forkPoint.dx, fork.forkPoint.dy)
        ..quadraticBezierTo(
          fork.rightControl.dx,
          fork.rightControl.dy,
          fork.rightEnd.dx,
          fork.rightEnd.dy,
        );
      canvas.drawPath(right, twigPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TreePainter oldDelegate) => false;
}

class _Fruit extends StatelessWidget {
  const _Fruit({required this.observation, required this.onTap});

  final Observation observation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Beobachtung vom ${formatObservationDate(observation.createdAt)}',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [AppPalette.softGold, AppPalette.gold],
                center: Alignment(-0.3, -0.3),
                radius: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
