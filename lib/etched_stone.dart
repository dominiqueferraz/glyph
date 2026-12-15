part of 'cavern.dart';

/// The ink is clipped to the finished rock. Build it once per cavern and
/// batch the tapered scratches by shade instead of drawing each individually.
class _EtchedStone {
  _EtchedStone(this.rock, WallDice dice) {
    for (var i = 0; i < 230; i++) {
      final x = dice.range(-100, 1000), y = dice.range(152, 1660);
      final length = dice.range(23, 139);
      final count = 2 + dice.next(7);
      final slope = dice.range(-.91, -.48);
      for (var k = 0; k < count; k++) {
        final start = Offset(x + dice.range(-13, 10), y + k * 7);
        final run = length * dice.range(.42, 1.1);
        final line = Offset(run, run * slope);
        final width = dice.range(1, 4);
        _hatching[dice.next(_hatching.length)].addPolygon([
          start,
          start + line * .3 - const Offset(0, 1),
          start + line,
          start + line * .33 + Offset(0, width),
        ], true);
      }
    }

    // Offset four interrupted lines from the rim. Clipping leaves just
    // the dashes on the stone side of the contour.
    final contour = rock.computeMetrics().reduce(
      (a, b) => a.length > b.length ? a : b,
    );
    for (var i = 0; i < 4; i++) {
      final shift = Offset(dice.range(-20, 20), dice.range(-14, 15));
      final dash = dice.range(29, 83), gap = dice.range(28, 100);
      final path = Path();
      for (var d = 0.0; d < contour.length; d += dash + gap) {
        path.addPath(contour.extractPath(d, d + dash), shift);
      }
      _rim.add((path, dice.range(1, 3)));
    }
  }

  final Path rock;
  final _hatching = List.generate(6, (_) => Path());
  final _rim = <(Path, double)>[];

  void paint(Canvas canvas) {
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..color = const Color(0x0df7f0de);
    canvas.drawPath(rock, ink);
    ink.style = PaintingStyle.fill;
    for (final (i, path) in _hatching.indexed) {
      ink.color = Color.fromARGB(8 + 4 * i, 247, 240, 222);
      canvas.drawPath(path, ink);
    }
    ink
      ..style = PaintingStyle.stroke
      ..color = const Color(0x26f7f0de);
    for (final (path, width) in _rim) {
      canvas.drawPath(path, ink..strokeWidth = width);
    }
  }
}
