part of 'cavern.dart';

const materialColors = {
  'U': Color(0xffffb953),
  'u': Color(0xffffb953),
  'C': Color(0xffbb7742),
  'S': Color(0xffdc9c4b),
  'A': Color(0xff568256),
  'N': Color(0xff636273),
  'T': Color(0xff543346),
  'm': Color(0xffffb398),
  'E': Color(0xffffb398),
  'V': Color(0xff65829e),
  'a': Color(0xff564958),
  'Q': Color(0xff978675),
  'q': Color(0xff978675),
  'K': Color(0xffad542d),
  'Y': Color(0xffbd6739),
  'y': Color(0xffbd6739),
  'X': Color(0xffebbb64),
  'O': Color(0xffab5c34),
  'J': Color(0xffd3a358),
  'Z': Color(0xff374450),
};

class Specimen extends CustomPainter {
  const Specimen(
    this.tile, {
    this.fibres = 0,
    this.fill = 1,
    this.moisture = 0,
    this.heat = 0,
    this.burning = false,
    this.fuel = 1,
  });
  factory Specimen.cell(
    List<String> grid,
    int x,
    int y, {
    Body? body,
    double? sample,
    double phase = 1,
    double sandFill = .6,
    int? connections,
  }) {
    final tile = grid[y][x];
    final amount = sample == null ? null : body?.quantityAt(sample);
    final water = amount ?? body?.boundWater ?? 0.0;
    final wet = body == null
        ? (tile == 'V'
              ? 1.0
              : tile == 'Y'
              ? 2 / 3
              : 0.0)
        : body.poreCapacity > 0
        ? (water / body.poreCapacity).clamp(0.0, 1.0)
        : 0.0;
    int fibres = 0;
    if ((tile == 'J' || tile == 'X') && connections == null) {
      for (final (i, (dx, dy)) in const [
        (1, 0),
        (0, 1),
        (-1, 0),
        (0, -1),
      ].indexed) {
        final col = x + dx, row = y + dy;
        if (row >= 0 &&
            row < grid.length &&
            col >= 0 &&
            col < grid[row].length &&
            'JXYyAQWI_sMD'.contains(grid[row][col])) {
          fibres |= 1 << i;
        }
      }
    }
    return Specimen(
      tile,
      moisture: wet,
      fibres: connections ?? fibres,
      fill: body == null
          ? switch (tile) {
              'S' => sandFill,
              'Y' => .69,
              'y' => .14,
              _ => 1,
            }
          : body.soluble
          ? body.binderUnits / body.initialBinderUnits
          : body.divisible
          ? amount ?? body.bulk
          : body.swelling > 0
          ? body.widthFor(water)
          : body.heightFor(water),
      burning: body?.lit ?? false,
      fuel: body?.fraction ?? 1,
      heat: body == null ? 0 : body.receivedAt(phase) / body.heatLimit,
    );
  }
  final int fibres;
  final String tile;
  final double fill, moisture, heat, fuel;
  final bool burning;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.clipRect(Offset.zero & size);
    c.scale(size.width / 100, size.height / 100);
    final ink = Paint()
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final base = Color.lerp(materialColors[tile], amber, heat.clamp(0, 1))!;
    final light = Color.lerp(base, paper, .55)!;
    final dark = Color.lerp(base, basalt, .65)!;
    void line(
      double x,
      double y,
      double u,
      double v,
      Color color, [
      double w = 3,
    ]) {
      c.drawLine(
        Offset(x, y),
        Offset(u, v),
        ink
          ..color = color
          ..strokeWidth = w
          ..style = PaintingStyle.stroke,
      );
    }

    void dot(double x, double y, double r, Color color) {
      c.drawCircle(
        Offset(x, y),
        r,
        ink
          ..style = PaintingStyle.fill
          ..color = color,
      );
    }

    void shape(Path path) {
      c.drawPath(
        path,
        ink
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(
            const Offset(14, 0),
            const Offset(78, 98),
            [light, base, dark],
            const [0, .33, 1],
          ),
      );
      ink.shader = null;
      c.drawPath(
        path,
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = dark,
      );
    }

    final rng = WallDice(37);
    if (tile == 'm' || tile == 'E') {
      // The centre erodes first. Keep the two fitted ends visible until
      // the last bridge of crystals breaks.
      final waist = 6 + 40 * fill;
      final seam = Path()
        ..moveTo(2, 6)
        ..lineTo(24, 3)
        ..lineTo(37, 50 - waist)
        ..lineTo(53, 54 - waist)
        ..lineTo(72, 50 - waist)
        ..lineTo(79, 4)
        ..lineTo(98, 6)
        ..lineTo(98, 94)
        ..lineTo(79, 98)
        ..lineTo(66, 50 + waist)
        ..lineTo(44, 47 + waist)
        ..lineTo(31, 50 + waist)
        ..lineTo(22, 97)
        ..lineTo(2, 94)
        ..close();
      shape(seam);
      c.save();
      c.clipPath(seam);
      for (var row = 0; row < 3; row++) {
        for (var col = 0; col < 4; col++) {
          final x = col * 29.0 + (row.isOdd ? 4 : 17), y = row * 33.0 + 16;
          _saltCrystal(c, x, y, 18 + rng.range(-3, 3));
        }
      }
      if (tile == 'm') {
        for (final x in [17.0, 50.0, 83.0]) {
          dot(x, 50, 8, dark);
          if (moisture > 0) {
            dot(x, 50, 6 * math.sqrt(moisture), const Color(0xff40ecff));
          }
        }
      } else {
        line(8, 50, 92, 50, dark, 4);
        line(8, 48, 92, 48, paper, 2);
      }
      c.restore();
    } else if (tile == 'U' || tile == 'u') {
      final sponge = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 3, 94, 94),
            const Radius.circular(16),
          ),
        );
      shape(sponge);
      c.save();
      c.clipPath(sponge);
      // A wet edge climbs the face. Each pore catches a bright meniscus
      // as the water rises, including partial scoops during playback.
      final edge = 100 * (1 - moisture);
      final water = Path()
        ..moveTo(0, edge)
        ..quadraticBezierTo(25, edge - 6, 50, edge)
        ..quadraticBezierTo(75, edge + 6, 100, edge)
        ..lineTo(100, 100)
        ..lineTo(0, 100)
        ..close();
      if (moisture > 0) {
        c.drawPath(
          water,
          ink
            ..style = PaintingStyle.fill
            ..color = const Color(0x99563724),
        );
        c.drawPath(
          water,
          ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = const Color(0xff8ef3ed),
        );
      }
      for (final (x, y, r) in const [
        (20.0, 23.0, 7.0),
        (47.0, 18.0, 9.0),
        (78.0, 27.0, 12.0),
        (29.0, 50.0, 12.0),
        (55.0, 45.0, 6.0),
        (74.0, 57.0, 8.0),
        (17.0, 77.0, 6.0),
        (46.0, 76.0, 12.0),
        (79.0, 82.0, 6.0),
      ]) {
        dot(x, y + 2, r + 1, light);
        dot(x, y, r, dark);
        final wet = ((y + r - edge) / (2 * r)).clamp(0.0, 1.0);
        if (wet > 0) {
          dot(x, y + r * (1 - wet), r * wet * .87, const Color(0xff178492));
          dot(
            x - r * .22,
            y + r * (1 - wet) - r * .22,
            r * wet * .36,
            const Color(0xffb8fff4),
          );
        }
      }
      c.restore();
    } else if (tile == 'Y' || tile == 'y') {
      // Slanted cork strands widen against a fixed pair of brass clamps.
      c.save();
      c.clipRect(Rect.fromLTWH(0, 0, fill * 100, 100));
      c.scale(fill, 1);
      final soaked = Color.lerp(base, const Color(0xff76412e), moisture)!;
      c.drawRect(
        const Rect.fromLTWH(0, 0, 100, 100),
        ink
          ..color = dark
          ..style = PaintingStyle.fill,
      );
      for (int i = -1; i < 6; i++) {
        final y = i * 20.0;
        for (final side in [-1, 1]) {
          final u = 50.0 + side * 49;
          line(u, y, 50, y + 18, dark, 20);
          line(u, y, 50, y + 18, soaked, 15);
          line(u, y - 4, 50, y + 14, light, 3);
          line(u, y + 3, 50, y + 21, base, 3);
        }
      }
      line(50, 0, 50, 100, dark, 11);
      if (moisture > 0) {
        line(50, 99, 50, 99 - 98 * moisture, const Color(0xff79e8f1), 7);
      }
      c.restore();
      for (final y in [8.0, 92.0]) {
        line(0, y, 15, y, dark, 14);
        line(0, y - 1, 13, y - 1, amber, 8);
        dot(9, y, 2, paper);
      }
    } else if (tile == 'X') {
      // A tied sheaf. The waterline travels up each strand as the pores fill.
      const dye = Color(0xff40cada);
      final end = Color.lerp(base, dye, moisture)!;
      for (int i = 0; i < 4; i++) {
        if (fibres & (1 << i) == 0) continue;
        c.save();
        c.translate(50, 50);
        c.rotate(i * math.pi / 2);
        for (final y in [-6.0, 6.0]) {
          line(20, y, 50, y, dark, 10);
          line(20, y, 50, y, end, 5);
        }
        c.restore();
      }
      for (var i = -3; i <= 3; i++) {
        final x = 50 + 12.0 * i;
        final strand = Path()
          ..moveTo(x, 8 + (i.abs() % 2) * 4)
          ..quadraticBezierTo(100 - x, 50, x, 92 - (i.abs() % 2) * 3);
        void fibre(Color colour, double width) => c.drawPath(
          strand,
          ink
            ..style = PaintingStyle.stroke
            ..color = colour
            ..strokeWidth = width,
        );
        fibre(dark, 15);
        fibre(i.isEven ? base : light, 9);
        if (moisture > 0) {
          c.save();
          c.clipRect(Rect.fromLTRB(0, 100 * (1 - moisture), 100, 100));
          fibre(i.isEven ? dye : teal, 9);
          c.restore();
        }
      }
      for (final sign in [-1, 1]) {
        line(22, 50 + sign * 9, 78, 50 - sign * 9, dark, 13);
        line(22, 50 + sign * 9, 78, 50 - sign * 9, const Color(0xffca6c36), 7);
      }
      dot(50, 50, 9, dark);
      dot(49, 49, 5, light);
    } else if (tile == 'J') {
      // Keep the spool concentric as contacts change. Only the fine
      // strands between the rim and the cell edge point at neighbours.
      c.translate(50, 50);
      c.clipRect(const Rect.fromLTRB(-49, -49, 49, 49));
      final plate = RRect.fromRectAndRadius(
        const Rect.fromLTRB(-48, -48, 48, 48),
        const Radius.circular(13),
      );
      c.drawRRect(plate, ink..color = dark);
      c.drawRRect(
        plate.deflate(3),
        ink
          ..shader = ui.Gradient.radial(
            Offset.zero,
            68,
            [light, base, Color.lerp(base, dark, .45)!],
            const [0, .66, 1],
          ),
      );
      ink.shader = null;
      final wet = math.sqrt(moisture).clamp(0.0, 1.0);
      final dye = Color.lerp(light, const Color(0xff37d4ec), wet)!;
      for (int i = 0; i < 4; i++) {
        if (fibres & (1 << i) == 0) continue;
        c.save();
        c.rotate(i * math.pi / 2);
        line(24, 0, 50, 0, dark, 30);
        for (final y in [-8.0, 0.0, 8.0]) {
          line(24, y, 50, y, dye, 6);
        }
        line(36, -13, 40, 13, dark, 3);
        c.restore();
      }
      dot(0, 0, 32, dark);
      dot(0, 0, 26, dye);
      dot(0, 0, 11, paper);
      if (wet > 0) dot(0, 0, 18 * wet, teal);
    } else if (tile == 'A') {
      if (fill <= 0) {
        c.restore();
        return;
      }
      // Match the wick's top and bottom seams while dry. Keep the
      // suspension fixed as water folds the rush up from its foot.
      c.scale(1, fill);
      c.clipRect(const Rect.fromLTRB(1, 2, 99, 98));
      for (int i = 0; i < 7; i++) {
        final x = 3.5 + i * 13.0;
        final dx = (x + 7.5 - 50) * .18;
        shape(
          Path()
            ..moveTo(x, 0)
            ..lineTo(x + 15, 0)
            ..lineTo(x + 14 - dx, 97.5)
            ..lineTo(x + 4 - dx, 97.5)
            ..close(),
        );
        line(x + 7, 4, x + 9 - dx, 90, light, 2);
      }
      line(15, 95, 85, 95, dark, 8);
      line(16, 94, 84, 94, base, 3);
      for (final y in [11.0, 18.0, 46.0]) {
        line(7, y, 93, y, dark, 4);
      }
    } else if (tile == 'S') {
      // Compress the crest and grains with the last thin layer.
      c.translate(0, (1 - fill) * 100);
      c.scale(1, fill);
      shape(
        Path()
          ..moveTo(0, 100)
          ..lineTo(0, 9)
          ..quadraticBezierTo(43, -9, 100, 6)
          ..lineTo(100, 100)
          ..close(),
      );
      for (var i = 0; i < 48; i++) {
        dot(
          rng.range(5, 95),
          rng.range(10, 98),
          rng.range(1, 3),
          i.isEven ? light : dark,
        );
      }
    } else if (tile == 'T') {
      shape(
        Path()
          ..moveTo(0, 3)
          ..quadraticBezierTo(50, 5 + heat * 40, 100, 3)
          ..lineTo(98, 85)
          ..quadraticBezierTo(70, 78, 55, 98)
          ..quadraticBezierTo(20, 78, 2, 90)
          ..close(),
      );
      for (var i = 0; i < 4; i++) {
        final y = 19 + i * 14.0;
        c.drawPath(
          Path()
            ..moveTo(6, y)
            ..quadraticBezierTo(45, y + 18, 90, y + 3),
          ink
            ..color = i.isOdd ? dark : light
            ..strokeWidth = 3,
        );
      }
    } else {
      shape(
        Path()
          ..moveTo(3, 17)
          ..lineTo(16, 3)
          ..lineTo(86, 2)
          ..lineTo(98, 13)
          ..lineTo(98, 85)
          ..lineTo(83, 98)
          ..lineTo(14, 97)
          ..lineTo(2, 84)
          ..close(),
      );
      switch (tile) {
        case 'V':
          // Three channels drain towards one bead. Their waterline tracks
          // the remaining supply, including scoops taken directly from above.
          for (final x in [23.0, 50.0, 77.0]) {
            final to = 50 + (x - 50) * .55;
            line(x, 16, to, 62, dark, 19);
            line(x - 7, 14, to - 7, 62, light, 3);
            line(to, 62, 50, 80, dark, 12);
            if (moisture > 0) {
              line(
                to,
                62,
                to + (x - to) * moisture,
                62 - 46 * moisture,
                const Color(0xff74e9ff),
                10,
              );
              line(to, 62, 50, 80, teal, 5);
            }
          }
          dot(50, 82, 13, dark);
          if (moisture > 0) {
            dot(50, 82, 10, const Color(0xff59d7ff));
            dot(47, 80, 3, paper);
          }
        case 'a':
          // Coals brighten along their cracks as they approach ignition.
          final ember = Color.lerp(const Color(0xffbc8065), amber, heat)!;
          for (final x in [24.0, 52.0, 80.0]) {
            final y = rng.range(35, 63);
            for (final (w, color) in [(13.0, basalt), (4.0, ember)]) {
              line(x - 6, 10, x + 4, y, color, w);
              line(x + 4, y, x - 7, 90, color, w);
              line(x + 4, y, x + 13, y - 10, color, w);
            }
            line(x - 13, 19, x - 8, y, light, 2);
          }
        case 'O':
          // A translucent resin bead in the end grain of a fitted joint.
          for (final radius in [42.0, 34.0]) {
            c.drawOval(
              Rect.fromCenter(
                center: const Offset(49, 51),
                width: radius * 2,
                height: radius * 1.9,
              ),
              ink
                ..color = dark
                ..strokeWidth = 3
                ..style = PaintingStyle.stroke,
            );
          }
          for (final x in [10.0, 90.0]) {
            line(x, 12, 50 + (x - 50) * .5, 32, dark, 4);
            line(x, 88, 50 + (x - 50) * .5, 68, dark, 4);
          }
          final bead = Path()
            ..moveTo(51, 15)
            ..cubicTo(44, 34, 19, 43, 25, 65)
            ..cubicTo(31, 91, 73, 86, 76, 61)
            ..cubicTo(78, 45, 61, 39, 51, 15)
            ..close();
          c.drawPath(
            bead,
            ink
              ..strokeWidth = 8
              ..color = dark,
          );
          c.drawPath(
            bead,
            ink
              ..style = PaintingStyle.fill
              ..shader = ui.Gradient.radial(
                const Offset(39, 50),
                42,
                [const Color(0xffffe587), amber, const Color(0xffba391d)],
                const [0.0, .5, 1.0],
              ),
          );
          ink.shader = null;
          dot(41, 49, 6, paper);
          dot(37, 59, 2.5, paper);
        case 'N':
          line(12, 20, 28, 9, light, 5);
          line(28, 9, 81, 9, light, 5);
          line(63, 4, 50, 35, dark, 5);
          line(50, 35, 61, 49, dark);
          line(50, 35, 29, 41, dark);
          line(26, 87, 80, 87, dark, 5);
          for (var i = 0; i < 24; i++) {
            dot(
              rng.range(14, 86),
              rng.range(13, 85),
              rng.range(1, 3),
              i.isEven ? light : dark,
            );
          }
        case 'C':
          for (var i = 0; i < 42; i++) {
            dot(
              rng.range(9, 92),
              rng.range(10, 87),
              rng.range(1, 4),
              i.isEven ? dark : light,
            );
          }
          for (final y in [26.0, 68.0]) {
            line(5, y, 95, y, dark, 6);
            line(5, y - 3, 95, y - 3, light, 2);
          }
          line(5, 78, 95, 78, const Color(0xff8edbde), 4);
        case 'Q' || 'q':
          // Stagger 3–2–3–2–3 pores around the centre of the comb.
          for (var i = 0; i < 13; i++) {
            final col = i % 5;
            final x =
                    50 +
                    (col < 3 ? col - 1 : col - 3.5) * 28 +
                    rng.range(-3, 3),
                y =
                    13 +
                    (2 * (i ~/ 5) + (col < 3 ? 0 : 1)) * 18.0 +
                    rng.range(-1, 1);
            dot(x, y + 2, 8, light);
            dot(
              x,
              y,
              7,
              Color.lerp(dark, teal, (13 * moisture - i).clamp(0.0, 1.0))!,
            );
          }
        case 'K':
          for (final x in [22.0, 50.0, 78.0]) {
            line(x, 3, x, 97, dark, 15);
            line(x, 3, x, 97, light, 9);
            line(x - 2, 4, x - 2, 96, paper, 2);
          }
          line(4, 50, 96, 50, base, 18);
          line(5, 44, 95, 44, light, 3);
        case 'Z':
          for (final x in [14.0, 38.0, 62.0]) {
            line(x, 74, x + 24, 28, light, 4);
          }
      }
    }
    if (burning) {
      // The flame follows the remaining fuel throughout the burn.
      c.save();
      c.translate(50, 92);
      c.scale(.55 + .45 * fuel);
      final flame = Path()
        ..moveTo(-5, -90)
        ..cubicTo(5, -63, -38, -50, -31, -24)
        ..cubicTo(-21, 12, 21, 5, 30, -19)
        ..quadraticBezierTo(39, -39, 19, -59)
        ..quadraticBezierTo(19, -49, 10, -44)
        ..quadraticBezierTo(19, -68, -5, -90)
        ..close();
      c.drawPath(
        flame,
        ink
          ..style = PaintingStyle.fill
          ..color = const Color(0xffe3531b),
      );
      c.scale(.74, .76);
      c.drawPath(flame, ink..color = amber);
      c.scale(.63, .62);
      c.drawPath(flame, ink..color = paper);
      c.restore();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(Specimen old) =>
      tile != old.tile ||
      burning != old.burning ||
      fuel != old.fuel ||
      fibres != old.fibres ||
      heat != old.heat ||
      fill != old.fill ||
      moisture != old.moisture;
}

// A pale top and two differently lit faces keep each grain legible
// at chamber scale. The same shape marks mortar and dissolved salt.
void _saltCrystal(Canvas canvas, double x, double y, double radius) {
  final p = Paint();
  final top = Offset(x, y - radius),
      left = Offset(x - radius, y - radius * .35),
      right = Offset(x + radius, y - radius * .35);
  final middle = Offset(x, y + radius * .15), foot = Offset(x, y + radius);
  void face(Color color, List<Offset> points) {
    canvas.drawPath(Path()..addPolygon(points, true), p..color = color);
  }

  face(const Color(0xffb15f62), [
    right,
    middle,
    foot,
    Offset(x + radius, y + radius * .5),
  ]);
  face(const Color(0xffffb699), [
    left,
    middle,
    foot,
    Offset(x - radius, y + radius * .5),
  ]);
  face(const Color(0xfffff1d9), [top, left, middle, right]);
}

class BrineRim extends CustomPainter {
  const BrineRim(this.depth, this.saturation);
  final double depth, saturation;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    canvas.clipRect(const Rect.fromLTWH(0, 0, 100, 100));
    final y = (1 - depth) * 100;
    if (depth > 0) {
      canvas.drawRect(
        Rect.fromLTRB(0, y, 100, 100),
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, y), const Offset(0, 100), [
            const Color(0xfff597b1).withValues(alpha: .28 + saturation * .45),
            const Color(0xff783982).withValues(alpha: .6 * saturation),
          ]),
      );
    }
    final rim = y.clamp(7.0, 93.0);
    if (saturation >= 1 || depth == 0) {
      canvas.drawLine(
        Offset(0, rim),
        Offset(100, rim),
        Paint()
          ..strokeWidth = 7
          ..color = paper,
      );
    }
    final count = depth == 0 ? 5 : 1 + (saturation * 4).floor();
    for (var i = 0; i < count; i++) {
      _saltCrystal(
        canvas,
        const [12.0, 88.0, 50.0, 31.0, 69.0][i],
        rim + (i.isEven ? 2 : -2),
        6 + 5 * saturation,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrineRim old) =>
      old.depth != depth || old.saturation != saturation;
}

class CargoBead extends StatelessWidget {
  const CargoBead(this.load, {super.key});
  final Load load;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: basalt, width: 1),
        gradient: RadialGradient(
          center: const Alignment(-.35, -.45),
          radius: .8,
          colors: [
            paper,
            load.property == Property.liquid
                ? Color.lerp(
                    const Color(0xff238ca3),
                    const Color(0xffee866e),
                    load.saturation,
                  )!
                : materialColors['S']!,
          ],
        ),
      ),
    ),
  );
}
