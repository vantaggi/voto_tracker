import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:voto_tracker/utils/app_constants.dart';

/// Stanghette a gruppi di cinque, come sul foglio dello scrutatore (UI-012).
///
/// Altezza fissa per ogni numero di voti: la riga non cambia altezza mentre si
/// vota (FIX-015). Ogni stanghetta ha un tremolio fisso legato alla sua
/// posizione, quindi quelle già tracciate non si muovono quando arriva un
/// voto. Se i gruppi non entrano nella larghezza, dopo l'ultimo che entra
/// compaiono i puntini: il numero esatto è sempre scritto accanto.
class TallyMarks extends StatelessWidget {
  const TallyMarks({
    super.key,
    required this.votes,
    required this.color,
    this.height = AppDimensions.tallyHeight,
  });

  final int votes;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: TallyPainter(
            votes: votes,
            color: color,
            scale: height / AppDimensions.tallyHeight,
            overflowStyle: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: color),
          ),
        ),
      ),
    );
  }
}

/// Disegna le stanghette. Pubblico per i test di [groupsThatFit].
class TallyPainter extends CustomPainter {
  TallyPainter({
    required this.votes,
    required this.color,
    this.scale = 1,
    this.overflowStyle,
  });

  final int votes;
  final Color color;
  final double scale;
  final TextStyle? overflowStyle;

  double get _step => 4.5 * scale;
  double get _groupWidth => 4 * _step + 6 * scale;

  /// Gruppi da cinque che entrano in [width], lasciando posto ai puntini.
  int groupsThatFit(double width) =>
      math.max(1, (width - 18 * scale) ~/ _groupWidth);

  /// Gruppi disegnati in [width]: tutti se entrano, altrimenti quelli che
  /// lasciano posto ai puntini. Il posto per i puntini serve solo se non
  /// entrano tutti: a 320 dp in Lettura schede 6 voti diventavano un gruppo e
  /// "…" (BUG-029).
  int groupsDrawn(double width) {
    final groups = (votes / 5).ceil();
    return groups * _groupWidth <= width ? groups : groupsThatFit(width);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (votes <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2 * scale
      ..strokeCap = StrokeCap.round;
    final groups = (votes / 5).ceil();
    final capacity = groupsDrawn(size.width);
    final drawn = math.min(groups, capacity);
    final top = 1.5 * scale;
    final bottom = size.height - 1.5 * scale;
    for (var g = 0; g < drawn; g++) {
      final inGroup = (g == groups - 1 && votes % 5 != 0) ? votes % 5 : 5;
      final x0 = g * _groupWidth + scale;
      for (var k = 0; k < math.min(inGroup, 4); k++) {
        final jitter = (math.Random(g * 5 + k).nextDouble() - 0.5) * 1.2;
        canvas.drawLine(
          Offset(x0 + k * _step + jitter * scale, top),
          Offset(x0 + k * _step - jitter * scale, bottom),
          paint,
        );
      }
      if (inGroup == 5) {
        canvas.drawLine(
          Offset(x0 - 2 * scale, size.height - 3 * scale),
          Offset(x0 + 3 * _step + 2 * scale, 3 * scale),
          paint,
        );
      }
    }
    if (groups > capacity) {
      final dots = TextPainter(
        text: TextSpan(text: '…', style: overflowStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      dots.paint(
        canvas,
        Offset(drawn * _groupWidth + scale, (size.height - dots.height) / 2),
      );
    }
  }

  @override
  bool shouldRepaint(TallyPainter old) =>
      old.votes != votes || old.color != color || old.scale != scale;
}
