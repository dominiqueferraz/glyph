part of 'cavern.dart';

// Pumice has small clusters of trapped gas bubbles in the rock.
void _paintGaleWalls(
  Canvas canvas,
  Size size,
  Cavern cave,
  ChamberView view,
  ui.Image? grain,
) {
  final rock = cave.rock;
  canvas.save();
  canvas.clipPath(rock);
  canvas.save();
  canvas.scale(1 / view.scale);
  canvas.translate(-view.origin.dx, -view.origin.dy);
  final field = Offset.zero & size;
  final ink = Paint();
  canvas.drawRect(
    field,
    ink
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff354e50), Color(0xff233b40), Color(0xff192e34)],
      ).createShader(field),
  );
  ink.shader = null;
  final dice = WallDice(cave._stoneSeed);
  for (var i = 0; i < size.width * size.height / 1250; i++) {
    final centre = Offset(
      dice.range(0, size.width),
      dice.range(0, size.height),
    );
    final radius = dice.range(1, 5);
    for (var j = 0; j < 5; j++) {
      final r = j == 0 ? radius : radius * dice.range(.15, .55);
      final pore = Rect.fromCenter(
        center: j == 0
            ? centre
            : centre + Offset(dice.range(-14, 14), dice.range(-9, 9)),
        width: 2 * r,
        height: dice.range(1.1, 1.9) * r,
      );
      canvas.drawOval(
        pore.shift(Offset(0, r * .32)),
        ink..color = const Color(0x3079a49b),
      );
      canvas.drawOval(pore, ink..color = const Color(0x66081920));
    }
  }
  canvas.restore();
  if (grain != null) {
    canvas.drawPath(
      rock,
      stoneInk(grain)
        ..blendMode = BlendMode.softLight
        ..color = const Color(0x88ffffff),
    );
  }
  final rim = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;
  for (final (width, color) in const [
    (24.0, Color(0x33678d87)),
    (14.0, Color(0x88628381)),
    (6.0, Color(0xff13252a)),
  ]) {
    canvas.drawPath(
      rock,
      rim
        ..strokeWidth = width
        ..color = color,
    );
  }
  canvas.restore();
}
