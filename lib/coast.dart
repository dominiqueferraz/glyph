part of 'cavern.dart';

/// The exit tunnels and flooded passages share their light.
/// Ice uses a single material palette in every room.
extension CoastWater on CoastSetting {
  List<Color> get waterColors => switch (this) {
    CoastSetting.beneathTheIce => const [
      Color(0xff198ebd),
      Color(0xff10547f),
      Color(0xff082e54),
    ],
    CoastSetting.frozenWreck => const [
      Color(0xff209f91),
      Color(0xff0b655e),
      Color(0xff073638),
    ],
    CoastSetting.glacier => const [
      Color(0xff75e6ff),
      Color(0xff287fb8),
      Color(0xff173964),
    ],
    CoastSetting.divide => const [
      Color(0xff72cced),
      Color(0xff445493),
      Color(0xff482a56),
    ],
    CoastSetting.saltworks => const [
      Color(0xff46cbcb),
      Color(0xff146e92),
      Color(0xff123353),
    ],
    CoastSetting.tideCaves => const [
      Color(0xff28c3b6),
      Color(0xff117984),
      Color(0xff073b53),
    ],
    CoastSetting.volcanicShelf => const [
      Color(0xff5457a4),
      Color(0xff323872),
      Color(0xff211d46),
    ],
  };

  List<Color> get deepColors => switch (this) {
    CoastSetting.beneathTheIce => const [
      Color(0xff105276),
      Color(0xff092a4a),
      Color(0xff06172d),
    ],
    CoastSetting.frozenWreck => const [
      Color(0xff105459),
      Color(0xff09353a),
      Color(0xff051e27),
    ],
    CoastSetting.glacier => const [
      Color(0xff385782),
      Color(0xff162d53),
      Color(0xff0d152f),
    ],
    CoastSetting.divide => const [
      Color(0xff5c2d40),
      Color(0xff311f38),
      Color(0xff16132d),
    ],
    CoastSetting.saltworks => const [
      Color(0xff274c66),
      Color(0xff1a2a46),
      Color(0xff11152b),
    ],
    CoastSetting.tideCaves => const [
      Color(0xff175560),
      Color(0xff11313f),
      Color(0xff0a1c2b),
    ],
    CoastSetting.volcanicShelf => const [
      Color(0xff313460),
      Color(0xff1c1b3d),
      Color(0xff100f25),
    ],
  };

  Color get sunlight => switch (this) {
    CoastSetting.beneathTheIce => const Color(0xff82edff),
    CoastSetting.frozenWreck => const Color(0xffffe9a0),
    CoastSetting.glacier => const Color(0xffcbfffe),
    CoastSetting.divide => const Color(0xffffbb67),
    CoastSetting.saltworks => const Color(0xffffbea0),
    CoastSetting.tideCaves => const Color(0xffffd389),
    CoastSetting.volcanicShelf => const Color(0xffada8ff),
  };
}

/// The same light anchors the tunnel, the inspection target and Nib's flight.
extension _Tunnels on CavernPainter {
  void _tunnels(Canvas canvas, Size size) {
    final setting = coast!;
    final u = view.cell;
    final p = Paint()..color = setting.deepColors[1];
    canvas.drawRect(Offset.zero & size, p);
    for (final entry in cave.openings.entries) {
      final port = entry.key;
      final light = view.at(entry.value.dx, entry.value.dy);
      final axis = Offset(port.dx.toDouble(), port.dy.toDouble());
      final normal = Offset(-axis.dy, axis.dx);
      final mouth = view.position(port.x + .5, port.y + .5) + axis * (.5 * u);
      final end = mouth + axis * size.longestSide;
      canvas.drawLine(
        mouth,
        end,
        p
          ..strokeWidth = 1.25 * u
          ..shader = ui.Gradient.linear(
            mouth - normal * (.55 * u),
            mouth + normal * (.55 * u),
            [
              setting.deepColors.last,
              setting.deepColors.first,
              setting.deepColors.last,
            ],
            const [0, .5, 1],
          ),
      );
      canvas.drawCircle(
        light,
        .86 * u,
        p
          ..shader = ui.Gradient.radial(light, .86 * u, [
            amber.withValues(alpha: .5),
            amber.withValues(alpha: 0),
          ]),
      );
      canvas.drawCircle(
        light,
        .35 * u,
        p
          ..shader = null
          ..color = amber,
      );
      canvas.drawCircle(
        light,
        .35 * u,
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = paper,
      );
      p.style = PaintingStyle.fill;
    }
  }
}

/// One sheet per room. Each value is a bottom-aligned depth in cells.
/// Omit the shared part of every edge, including unequal neighbouring shelves.
class GlacierPainter extends CustomPainter {
  const GlacierPainter(
    this.cave,
    this.view,
    this.depths, {
    this.loose = const [],
  });
  final Cavern cave;
  final ChamberView view;
  final Map<(int, int), double> depths;
  final List<(int, int, Offset, double)> loose;

  // Extend the sheet beyond the simulation, cutting a rough passage
  // from each exit seal to the edge. The seal itself stays meltable.
  Path _surround(Size size) {
    final u = view.cell;
    final field = Rect.fromPoints(
      view.position(0, 0),
      view.position(
        cave.grid.first.length.toDouble(),
        cave.grid.length.toDouble(),
      ),
    );
    if (u <= 0) return Path();
    final frame = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(u))
      ..addRect(field);
    // Carry each run of boundary rock through the decorative glacier.
    // Use one spreading shoulder per bank, never one stripe per cell.
    final banks = Path();
    final grid = cave.grid;
    void extend(String edge, Offset start, Offset along, Offset out) {
      for (final run in RegExp(r'#+').allMatches(edge)) {
        final near = start + along * (run.start * u);
        final far = start + along * (run.end * u);
        final dice = WallDice(
          cave._stoneSeed ^ (run.start * 7919 + run.end * 131),
        );
        List<Offset> shoulder(Offset base, double sign, bool corner) {
          final points = [base];
          final distance = size.longestSide + u;
          for (var d = .35 * u; d < distance; d += dice.range(.28, .7) * u) {
            final spread = corner
                ? d
                : math.min(d * .35, u * .45) + dice.range(-.09, .09) * u;
            points.add(base + out * d + along * (sign * spread));
          }
          points.add(
            base +
                out * distance +
                along * (sign * (corner ? distance : u * .45)),
          );
          return points;
        }

        banks.addPolygon([
          ...shoulder(near, -1, run.start == 0),
          ...shoulder(far, 1, run.end == edge.length).reversed,
        ], true);
      }
    }

    const right = Offset(1, 0), down = Offset(0, 1);
    extend(grid.first, field.topLeft, right, -down);
    extend(grid.last, field.bottomLeft, right, down);
    extend(grid.map((row) => row[0]).join(), field.topLeft, down, -right);
    extend(
      grid.map((row) => row[row.length - 1]).join(),
      field.topRight,
      down,
      right,
    );
    final tunnels = Path();
    for (final port in cave.openings.keys) {
      final axis = Offset(port.dx.toDouble(), port.dy.toDouble());
      final normal = Offset(-axis.dy, axis.dx);
      final mouth = view.position(port.x + .5, port.y + .5) + axis * (.5 * u);
      final distance = axis.dx == 0
          ? (axis.dy < 0 ? mouth.dy : size.height - mouth.dy)
          : (axis.dx < 0 ? mouth.dx : size.width - mouth.dx);
      final dice = WallDice(cave._stoneSeed ^ (port.x * 7919 + port.y * 131));
      List<Offset> bank(double sign) {
        final side = normal * (sign * u);
        return [
          mouth - axis * (.1 * u) + side * .5,
          mouth + side * .5,
          for (
            double d = .12 * u;
            d < distance + .5 * u;
            d += dice.range(.12, .28) * u
          )
            mouth + axis * d + side * dice.range(.46, .56),
          mouth + axis * (distance + 2 * u) + side * .5,
        ];
      }

      tunnels.addPolygon([...bank(-1), ...bank(1).reversed], true);
    }
    final surround = Path.combine(PathOperation.difference, frame, banks);
    return Path.combine(PathOperation.difference, surround, tunnels);
  }

  Path surface({Size? size}) {
    final ice = Path();
    final u = view.cell;
    final origin = view.position(0, 0);
    double neighbour(int x, int y) {
      if (size == null ||
          (x >= 0 &&
              x < cave.grid.first.length &&
              y >= 0 &&
              y < cave.grid.length)) {
        return depths[(x, y)] ?? 0;
      }
      return cave.openings.keys.any((p) => p.x + p.dx == x && p.y + p.dy == y)
          ? 0
          : 1;
    }

    void patch(int x, int y, double depth, {Offset? moving}) {
      if (depth <= 0) return;
      final left = moving != null ? 0.0 : neighbour(x - 1, y);
      final right = moving != null ? 0.0 : neighbour(x + 1, y);
      final top = moving != null || depth < 1 || neighbour(x, y - 1) == 0;
      final bottom = moving != null || neighbour(x, y + 1) != 1;
      final t = 1 - depth;
      final dice = WallDice(cave._stoneSeed ^ (x * 7919 + y * 131));
      final corner = math.min(.14, depth * .24);
      final tl = top && left == 0 ? corner : 0.0;
      final tr = top && right == 0 ? corner : 0.0;
      final br = bottom && right == 0 ? corner : 0.0;
      final bl = bottom && left == 0 ? corner : 0.0;
      Offset at(double dx, double dy) => moving == null
          ? origin + Offset((x + dx) * u, (y + dy) * u)
          : moving + Offset(dx * u, dy * u);
      final points = <Offset>[];
      bool rock(int col, int row) =>
          moving == null &&
          row >= 0 &&
          row < cave.grid.length &&
          col >= 0 &&
          col < cave.grid.first.length &&
          cave.grid[row][col] == '#';
      void side(Offset a, Offset b, bool exposed, bool frozenToRock) {
        points.add(a);
        final delta = b - a;
        final normal = Offset(-delta.dy, delta.dx);
        for (var i = 1; i <= 5; i++) {
          final f = (i + dice.range(-.34, .34)) / 6;
          // Fit ice into the stone instead of cutting a gap along the
          // joint. A floating shard or a low shelf keeps its free edge.
          final chip = dice.range(.005, .066) * (frozenToRock ? -.55 : 1);
          if (exposed) {
            points.add(
              a + delta * f + normal * chip * math.min(1.0, depth * 4),
            );
          }
        }
        points.add(b);
      }

      side(at(tl, t), at(1 - tr, t), top, depth == 1 && rock(x, y - 1));
      side(
        at(1, t + tr),
        at(1, 1 - math.min(right, depth) - br),
        right < depth,
        rock(x + 1, y),
      );
      side(at(1 - br, 1), at(bl, 1), bottom, rock(x, y + 1));
      side(
        at(0, 1 - math.min(left, depth) - bl),
        at(0, t + tl),
        left < depth,
        rock(x - 1, y),
      );
      ice.addPolygon(points, true);
    }

    for (final entry in depths.entries) {
      patch(entry.key.$1, entry.key.$2, entry.value);
    }
    for (final (x, y, position, depth) in loose) {
      patch(x, y, depth, moving: position);
    }
    // Simplify touching polygons into a single contour before stroking it.
    return Path.combine(
      PathOperation.union,
      ice,
      size == null ? Path() : _surround(size),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sheet = surface(size: size);
    final u = view.cell;
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      sheet,
      rim
        ..strokeWidth = u * .13
        ..color = const Color(0x53152b51),
    );
    canvas.save();
    canvas.clipPath(sheet);
    _texture(canvas, size);
    canvas.drawPath(
      sheet,
      rim
        ..strokeWidth = u * .28
        ..color = const Color(0x3769ccf1),
    );
    canvas.drawPath(
      sheet,
      rim
        ..strokeWidth = u * .16
        ..color = const Color(0x67d8ffff),
    );
    canvas.drawPath(
      sheet,
      rim
        ..strokeWidth = u * .055
        ..color = const Color(0xffdeffff),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(GlacierPainter old) =>
      old.cave != cave ||
      old.view.scale != view.scale ||
      old.view.origin != view.origin ||
      !listEquals(old.loose, loose) ||
      !mapEquals(old.depths, depths);

  void _texture(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final w = size.width, h = size.height, u = view.cell;
    final rand = math.Random(cave.seed);
    final p = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(.23 * w, h),
        const [Color(0xffd6faff), Color(0xff94c7e3), Color(0xff72a6cf)],
        const [0, .55, 1],
      );
    canvas.drawRect(bounds, p);
    p.shader = null;
    // Long veins and changes of plane cross cell boundaries.
    for (int i = -4; i < 20; i++) {
      final y = h * i / 16;
      final a = Offset(0, y),
          b = Offset(
            w * (.18 + .56 * rand.nextDouble()),
            y - u * (.45 + rand.nextDouble()),
          ),
          d = Offset(w, y - u * .64);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(d.dx, d.dy)
        ..relativeLineTo(0, u * .42)
        ..lineTo(b.dx - u, b.dy + u * .6)
        ..close();
      canvas.drawPath(
        path,
        p..color = i.isEven ? const Color(0x21e5ffff) : const Color(0x12314672),
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..lineTo(b.dx, b.dy)
          ..relativeLineTo(u * .62, -u * .64)
          ..close(),
        p..color = const Color(0x166591b7),
      );
    }
    for (int i = 0; i < 19; i++) {
      final x = w * rand.nextDouble(), y = h * rand.nextDouble();
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..relativeLineTo(u * .34, -u * .65)
          ..relativeLineTo(-u * .04, -u * .25)
          ..relativeLineTo(u * .68, -u * 1.13)
          ..relativeLineTo(-u * .60, u * 1.13)
          ..relativeLineTo(u * .03, u * .29)
          ..close(),
        p..color = const Color(0x48e6ffff),
      );
    }
    for (var i = 0; i < 160; i++) {
      canvas.drawCircle(
        Offset(w * rand.nextDouble(), h * rand.nextDouble()),
        .35 + rand.nextDouble() * 1.2,
        p..color = const Color(0x65efffff),
      );
    }
  }
}

/// Heat fractures a local patch of the sheet. Use the cell position to
/// keep the crack branches stable as the heat rises or falls.
class IceFracture extends CustomPainter {
  const IceFracture(this.column, this.row, this.warmth);
  final int column, row;
  final double warmth;

  @override
  void paint(Canvas canvas, Size size) {
    if (warmth <= 0 || size.isEmpty) return;
    final dice = WallDice(column * 7919 + row * 131);
    final w = size.width;
    final origin = Offset(
      w * dice.range(.37, .63),
      size.height * dice.range(.38, .62),
    );
    final radius = w * .62;
    final paint = Paint()
      ..shader = ui.Gradient.radial(origin, radius, [
        const Color(0xffebffff).withValues(alpha: warmth * .92),
        const Color(0x00d0ffff),
      ]);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawCircle(origin, radius, paint);
    paint
      ..shader = null
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w * (.018 + .018 * warmth);
    final start = dice.range(0, 2 * math.pi);
    for (var i = 0; i < 4; i++) {
      final length = (warmth * 1.45 - i * .19).clamp(0.0, 1.0);
      if (length <= 0) break;
      final d = Offset.fromDirection(
        start + i * math.pi / 2 + dice.range(-.4, .4),
        length * math.min(w, size.height) * dice.range(.33, .53),
      );
      final bend = Offset(-d.dy, d.dx) * dice.range(-.23, .23);
      final path = Path()
        ..addPolygon([
          origin,
          origin + d * .42 + bend,
          origin + d * .59,
          origin + d + bend,
        ], false);
      canvas.drawPath(
        path.shift(Offset(.018 * w, .02 * w)),
        paint..color = const Color(0xffecffff).withValues(alpha: length),
      );
      canvas.drawPath(
        path,
        paint..color = const Color(0xff23517b).withValues(alpha: length * .9),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(IceFracture old) =>
      column != old.column || row != old.row || warmth != old.warmth;
}

/// Draw each seam from the same grid endpoint on both sides. The two
/// faces bend together with a narrow joint between them. Only the artwork
/// follows the cut, so the full square remains a glyph target.
Path _cutIce(int seed, int column, int row) {
  List<Offset> edge({required bool vertical, required bool far}) {
    final x = column + (vertical && far ? 1 : 0);
    final y = row + (!vertical && far ? 1 : 0);
    final dice = WallDice(seed ^ (x * 7919 + y * 131 + (vertical ? 1 : 0)));
    final points = <Offset>[];
    for (var i = 1; i < 7; i++) {
      final along = i * 144 / 7 + dice.range(-7, 7);
      final across = (far ? 140 : 4) + dice.range(-3.8, 3.8);
      points.add(vertical ? Offset(across, along) : Offset(along, across));
    }
    return points;
  }

  return Path()..addPolygon([
    Offset.zero,
    ...edge(vertical: false, far: false),
    const Offset(144, 0),
    ...edge(vertical: true, far: true),
    const Offset(144, 144),
    ...edge(vertical: false, far: true).reversed,
    const Offset(0, 144),
    ...edge(vertical: true, far: false).reversed,
  ], true);
}
