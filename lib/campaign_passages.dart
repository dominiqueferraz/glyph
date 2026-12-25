part of 'cavern.dart';

// Rounded rubble shares irregular mortar joints. Clip the pieces to the
// carved faces so the exact ice seats and the waterline remain legible.
void _mortar(Canvas c, Rect area, Cavern cave) {
  c.save();
  c.clipPath(cave.rock);
  c.drawRect(area, Paint()..color = const Color(0xaa292522));
  final sand = Path();
  const sx = 173.0, sy = 119.0;
  final centres = <(int, int), Offset>{};
  Offset site(int x, int y) => centres.putIfAbsent((x, y), () {
    final rng = WallDice(cave.seed ^ (x * 73856093) ^ (y * 19349663));
    return Offset(
      sx * (x + (y.isOdd ? .47 : 0) + rng.range(-.32, .32)),
      sy * (y + rng.range(-.35, .35)),
    );
  });
  for (int y = (area.top / sy).floor() - 1; y <= area.bottom / sy + 2; y++) {
    for (int x = (area.left / sx).floor() - 2; x <= area.right / sx + 1; x++) {
      final centre = site(x, y);
      final rng = WallDice(cave.seed ^ (x * 1033) ^ (y * 7919));
      const points = Rect.fromLTRB(-190, -190, 190, 190);
      var poly = [
        points.topLeft,
        points.topRight,
        points.bottomRight,
        points.bottomLeft,
      ];
      // Clip each stone against the bisectors to nearby centres.
      for (int dy = -2; dy <= 2; dy++) {
        for (int dx = -2; dx <= 2; dx++) {
          if (dx == 0 && dy == 0) continue;
          final n = site(x + dx, y + dy) - centre;
          final mid = n.distanceSquared * .5;
          double side(Offset p) => p.dx * n.dx + p.dy * n.dy - mid;
          final next = <Offset>[];
          var a = poly.last;
          for (final b in poly) {
            final da = side(a), db = side(b);
            if ((da < 0) != (db < 0)) {
              next.add(Offset.lerp(a, b, da / (da - db))!);
            }
            if (db < 0) next.add(b);
            a = b;
          }
          poly = next;
        }
      }
      final path = Path();
      final start = (poly.last + poly.first) * .48;
      path.moveTo(start.dx, start.dy);
      for (final (i, v) in poly.indexed) {
        final end = (v + poly[(i + 1) % poly.length]) * .48;
        final control = v * rng.range(.98, 1.095);
        final previous = (v + poly[(i + poly.length - 1) % poly.length]) * .48;
        final a = Offset.lerp(previous, control, .74)!,
            b = Offset.lerp(end, control, .74)!;
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
      }
      final stone = (path..close()).shift(centre);
      c.drawPath(
        stone,
        Paint()
          ..color = Color.lerp(
            const Color(0x15040000),
            const Color(0x15746555),
            rng.range(0, 1),
          )!,
      );
      c.drawPath(
        stone.shift(const Offset(0, 3)),
        _line(const Color(0x217d7162), 4),
      );
      c.drawPath(stone, _line(const Color(0x88090706), 4));
      for (int i = 0; i < 21; i++) {
        final p = centre + Offset(rng.range(-85, 85), rng.range(-59, 59));
        sand.addOval(Rect.fromCircle(center: p, radius: rng.range(.7, 2.7)));
      }
    }
  }
  c.drawPath(sand, Paint()..color = const Color(0x28f7e2bd));
  c.drawPath(cave.rock, _line(const Color(0x65000000), 32));
  c.drawPath(cave.rock, _line(const Color(0x90988a78), 7));
  c.restore();
}

class SeedChannel {
  // A seed fits through the slot over the sill. A full cell cannot.
  static Path nook(SeedBed bed, int columns) {
    final x = 470 + 144 * (bed.soil - columns / 2);
    final y = Cavern.gridTop + 144 * bed.row;
    return (Path()
          ..moveTo(-5, -32)
          ..cubicTo(45, -32, 53, -21, 87, -22)
          ..cubicTo(148, -23, 172, 12, 172, 76)
          ..quadraticBezierTo(172, 144, 120, 144)
          ..lineTo(51, 144)
          ..quadraticBezierTo(17, 144, 17, 103)
          ..lineTo(17, 70)
          ..quadraticBezierTo(17, 144 * SeedBed.lipGap, 6, 144 * SeedBed.lipGap)
          ..lineTo(-5, 144 * SeedBed.lipGap)
          ..close())
        .shift(Offset(x, y));
  }

  late final Path pocket;
  late final Path growthArea;
  final buds = <(double, double, double)>[];
  SeedChannel(this.cave, CampaignRoom room, {int? seed}) {
    final rng = WallDice(seed ?? math.Random().nextInt(1 << 30));
    final bed = room.seedBed!;
    final x = 470 + 144 * (bed.soil - room.grid.first.length / 2);
    final y = Cavern.gridTop + 144 * bed.row;
    lip = Offset(x, y + 144 * SeedBed.lipGap);
    root = lip + const Offset(92, 67);
    pocket = nook(bed, room.grid.first.length);
    growthArea = Path.combine(PathOperation.union, cave.rock, pocket);
    final upper = room.passages
        .where((p) => p.gate == CubeGate.shoot)
        .map((p) => cave.openings[room.port(p.side)]!)
        .reduce((a, b) => a.dx > b.dx ? a : b);
    latch = upper + const Offset(_VineGrip.start, _VineGrip.radius);
    final edge = 470 + 72.0 * room.grid.first.length;
    // Wander in the masonry, leaving a wider berth as the upper
    // room opens out. Never paint a guide ahead of the living tip.
    final points = [root];
    var current = root;
    final shoulder = Cavern.gridTop + 2 * 144;
    while (current.dy - latch.dy > 130) {
      final nextY = current.dy - rng.range(67, 118);
      final minX = nextY < shoulder + 105 ? edge + 29 : x + 34;
      final maxX = nextY < shoulder + 105 ? edge + 88 : edge + 67;
      final nextX = (current.dx + rng.range(-101, 109)).clamp(minX, maxX);
      current = Offset(nextX, nextY);
      points.add(current);
    }
    points.add(latch);
    final path = Path()..moveTo(root.dx, root.dy);
    for (int i = 1; i < points.length - 1; i++) {
      final p = points[i], end = (p + points[i + 1]) / 2;
      path.quadraticBezierTo(p.dx, p.dy, end.dx, end.dy);
    }
    path.lineTo(latch.dx, latch.dy);
    stem = path.computeMetrics().first;
    var side = rng.next(2) == 0 ? -1.0 : 1.0;
    for (double d = .09; d < .91; d += rng.range(.069, .148)) {
      buds.add((d, side, rng.range(.42, .83)));
      if (rng.next(4) != 0) side = -side;
    }
  }

  final Cavern cave;
  late final Offset lip, root, latch;
  late final ui.PathMetric stem;
}

// The tip reaches the underside, coils around the free end of the
// rod, then lifts it. Both painters use the same moving contact point.
class _VineGrip {
  const _VineGrip(this.t);
  final double t;
  static const start = 119.0, radius = 18.0, travel = 97.0;
  static const contact = .69, tight = .82;
  double get lift => _phase(t, tight, 1);
  double get rise => travel * lift;

  // Five half-turns. Paint the returning arcs under the brass and
  // the ascending arcs in front of it, including during the lift.
  void paint(Canvas c, Offset anchor, {required bool front}) {
    final turns = _phase(t, contact, tight) * 5;
    if (turns <= 0) return;
    c.save();
    c.translate(anchor.dx, anchor.dy);
    for (int i = front ? 0 : 1; i < turns; i += 2) {
      final x = i * 15.0;
      final y = front ? radius : -radius;
      final arc =
          (Path()
                ..moveTo(x, y)
                ..cubicTo(x + 9, y, x + 6, -y, x + 15, -y))
              .computeMetrics()
              .first;
      final part = arc.extractPath(0, arc.length * (turns - i).clamp(0.0, 1.0));
      c.drawPath(part, _line(const Color(0xff263b27), 15));
      c.drawPath(part, _line(front ? _reed : const Color(0xff42613f), 11));
      c.drawPath(
        part.shift(const Offset(-1.7, -1)),
        _line(front ? _leaf : const Color(0xff7c9c62), 4.5),
      );
    }
    if (front && lift > 0) {
      c.translate(75, -radius);
      _blade(c, Offset.zero, -.9, .55 * lift);
      c.scale(-1, 1);
      _blade(c, Offset.zero, -.11, .74 * lift);
    }
    c.restore();
  }
}

class PassagePainter extends CustomPainter {
  const PassagePainter(this.cave, this.view, this.room, this.t);
  final Cavern cave;
  final ChamberView view;
  final CampaignRoom room;
  final double t;

  @override
  void paint(Canvas c, Size size) {
    c.save();
    view.transform(c);
    final grip = _VineGrip(t);
    final lift = grip.lift;
    final shutters = <Offset>[];
    for (final link in room.passages) {
      final p = cave.openings[room.port(link.side)]!;
      if (link.gate == CubeGate.shoot) shutters.add(p);
    }
    if (shutters.length == 2) {
      shutters.sort((a, b) => a.dx.compareTo(b.dx));
      final left = shutters.first.dx - 101,
          right = shutters.last.dx + _VineGrip.start;
      final y = shutters.first.dy;
      final middle = (shutters.first.dx + shutters.last.dx) / 2;
      final bar = y - grip.rise;
      for (final x in [left, right - 18]) {
        _plate(c, x, y - 46, 27, 150, _dark, r: 12);
        _plate(c, x, y - 46, 14, 131, _lead, r: 6);
        _plate(c, x, y - 46, 5, 112, _iron);
        for (final dy in [-113.0, 21.0]) {
          _disc(c, x, y + dy, 9, _ochre);
          _disc(c, x, y + dy, 4, _iron);
        }
        _plate(c, x, bar, 34, 29, _copper, r: 7);
      }
      // The lifting rod travels with the bud. A double-sided rack
      // drives the two pinions in opposite directions.
      _plate(c, middle, y - 48, 92, 73, _iron, r: 26);
      final anchor = Offset(right, bar);
      grip.paint(c, anchor, front: false);
      final end = right + 82;
      final rod = (left + end) / 2;
      _plate(c, rod, bar, end - left + 20, 22, _dark, r: 9);
      _plate(c, rod, bar - 2, end - left + 20, 12, _ochre, r: 5);
      _plate(c, rod, bar - 4, end - left + 14, 3, _silver);
      _plate(c, middle, bar - 3, 14, 135, _lead);
      for (int i = -5; i <= 5; i++) {
        _plate(c, middle, bar + i * 12, 24, 6, _ochre);
      }
      for (final side in [-1.0, 1.0]) {
        c.save();
        c.translate(middle + side * 32, y - 48);
        c.rotate(side * (grip.rise / 22) + .16);
        for (int i = 0; i < 12; i++) {
          _plate(c, 0, -23, 7, 8, _ochre, r: 1);
          c.rotate(math.pi / 6);
        }
        _disc(c, 0, 0, 22, _ochre);
        _disc(c, 0, 0, 16, _iron);
        for (int i = 0; i < 3; i++) {
          _plate(c, 0, 0, 36, 5, _copper);
          c.rotate(math.pi / 3);
        }
        _disc(c, 0, 0, 8, _silver);
        _disc(c, 0, 0, 4, _dark);
        c.restore();
      }
      for (final x in [left, left + 190, right - 207, right - 18]) {
        _plate(c, x, bar, 19, 27, _iron, r: 6);
        _disc(c, x, bar, 6, _ochre);
      }
      _plate(c, end + 1, bar, 12, 31, _iron, r: 5);
      _plate(c, end + 1, bar, 6, 26, _ochre);
      grip.paint(c, anchor, front: true);
    }
    for (final link in room.passages) {
      final port = room.port(link.side);
      final p = cave.openings[port]!;
      c.save();
      c.translate(p.dx, p.dy);
      final angle = math.atan2(port.dx, -port.dy);
      c.rotate(angle);
      c.drawPath(_arch(80), Paint()..color = paper);
      // The rim is keyed into both faces of the passage.
      for (final sign in [-1.0, 1.0]) {
        _plate(c, sign * 75, 0, 28, 22, _iron);
        _disc(c, sign * 83, 0, 5, _ochre);
      }
      c.rotate(-angle);
      final frozen = link.gate == CubeGate.collar;
      final open = link.gate == CubeGate.open;
      final rise = link.gate == CubeGate.shoot ? lift : 0.0;
      const amber = Color(0xffffb339);
      const bronze = Color(0xff604835);
      final face = frozen
          ? const Color(0xff5896b7)
          : open
          ? amber
          : bronze;
      final ink = open
          ? _dark
          : frozen
          ? const Color(0xffedfaff)
          : const Color(0xffffdfa2);
      _disc(c, 0, 0, 78, _dark);
      _disc(c, 0, 0, 72, open || rise > 0 ? amber : face);
      if (open || rise > 0) _door(c, _dark);
      if (!open && rise < 1) {
        c.save();
        c.clipPath(
          Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 72)),
        );
        c.translate(0, -153 * rise);
        _disc(c, 0, 0, 73, face);
        _symbol(c, link.gate, ink);
        c.restore();
      }
      _ring(
        c,
        Offset.zero,
        66,
        5,
        frozen
            ? ink
            : Color.lerp(
                open ? const Color(0xffffe59f) : _ochre,
                const Color(0xffffe59f),
                rise,
              )!,
      );
      c.restore();
    }
    c.restore();
  }

  void _door(Canvas c, Color ink) {
    c.drawPath(
      Path()
        ..moveTo(-31, 34)
        ..lineTo(-31, -6)
        ..arcToPoint(const Offset(31, -6), radius: const Radius.circular(31))
        ..lineTo(31, 34)
        ..close(),
      Paint()..color = ink,
    );
    c.drawPath(
      Path()
        ..moveTo(-21, 27)
        ..lineTo(-21, -7)
        ..quadraticBezierTo(-20, -25, -2, -26)
        ..lineTo(-2, 21)
        ..close(),
      Paint()..color = const Color(0xffffe5a1),
    );
    c.drawLine(const Offset(-38, 35), const Offset(38, 35), _line(ink, 8));
  }

  void _symbol(Canvas c, CubeGate gate, Color ink) {
    final stroke = _line(ink, 9);
    switch (gate) {
      case CubeGate.open:
        break;
      case CubeGate.valve:
        _ring(c, Offset.zero, 32, 9, ink);
        for (int i = 0; i < 6; i++) {
          c.drawLine(Offset.zero, const Offset(0, -42), stroke);
          c.rotate(math.pi / 3);
        }
        _disc(c, 0, 0, 8, _dark);
      case CubeGate.key:
        _disc(c, 0, -13, 21, ink);
        c.drawPath(
          Path()
            ..moveTo(-8, 0)
            ..lineTo(-16, 33)
            ..lineTo(16, 33)
            ..lineTo(8, 0)
            ..close(),
          Paint()..color = ink,
        );
      case CubeGate.shoot:
        c.drawPath(
          Path()
            ..moveTo(-24, 22)
            ..cubicTo(-41, -27, 9, -19, 33, -36)
            ..cubicTo(31, 7, 24, 36, -24, 22)
            ..close(),
          Paint()..color = ink,
        );
        c.drawLine(const Offset(-34, 34), const Offset(-20, 18), stroke);
        c.drawLine(
          const Offset(-23, 24),
          const Offset(12, -10),
          _line(const Color(0xff604835), 6),
        );
      case CubeGate.collar:
        for (int i = 0; i < 6; i++) {
          c.drawLine(Offset.zero, const Offset(0, -45), _line(ink, 7));
          for (final sign in [-1.0, 1.0]) {
            c.drawLine(
              const Offset(0, -22),
              Offset(12 * sign, -33),
              _line(ink, 6),
            );
          }
          c.rotate(math.pi / 3);
        }
      case CubeGate.finalDoor:
        c.drawPath(
          Path()
            ..moveTo(-19, -4)
            ..lineTo(-19, -19)
            ..arcToPoint(
              const Offset(19, -19),
              radius: const Radius.circular(19),
            )
            ..lineTo(19, -4),
          stroke,
        );
        _plate(c, 0, 13, 66, 45, ink, r: 8);
        for (final x in [-18.0, 0.0, 18.0]) {
          _disc(c, x, 13, 6, _dark);
        }
    }
  }

  @override
  bool shouldRepaint(PassagePainter old) =>
      old.t != t ||
      old.cave != cave ||
      old.room != room ||
      old.view.origin != view.origin ||
      old.view.scale != view.scale;
}
