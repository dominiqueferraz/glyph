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
  if (cave.lodestone) {
    _paintMagnetite(canvas, field, WallDice(cave._stoneSeed), view.cell);
  } else {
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
  for (final (width, color)
      in cave.lodestone
          ? const [
              (26.0, Color(0x334f4265)),
              (14.0, Color(0x997e7798)),
              (5.0, Color(0xff191828)),
            ]
          : const [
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

// Interlocking mineral faces with occasional bright cleavage edges.
void _paintMagnetite(Canvas canvas, Rect field, WallDice dice, double cell) {
  final pitch = cell.clamp(26.0, 58.0);
  final ink = Paint();
  canvas.drawRect(field, ink..color = const Color(0xff252338));
  const tones = [
    Color(0xff302f45),
    Color(0xff242438),
    Color(0xff393650),
    Color(0xff212133),
    Color(0xff2a293f),
    Color(0xff302d42),
  ];
  final columns = (field.width / pitch).ceil() + 3;
  List<Offset> row(int y) => [
    for (var x = -2; x < columns; x++)
      Offset(
        (x + (y.isOdd ? .5 : 0) + dice.range(-.18, .18)) * pitch,
        (y + dice.range(-.18, .18)) * pitch * .72,
      ),
  ];
  void facet(Offset a, Offset b, Offset c) {
    canvas.drawPath(
      Path()..addPolygon([a, b, c], true),
      ink..color = tones[dice.next(tones.length)],
    );
    if (dice.next(8) == 0) {
      canvas.drawLine(a, b, ink..color = const Color(0x557f779a));
    }
  }

  var above = row(-1);
  for (var y = 0; y <= field.height / (.72 * pitch) + 2; y++) {
    final below = row(y);
    for (var x = 1; x < below.length; x++) {
      facet(above[x - 1], above[x], below[y.isOdd ? x - 1 : x]);
      facet(below[x], below[x - 1], above[y.isOdd ? x : x - 1]);
    }
    above = below;
  }
}
