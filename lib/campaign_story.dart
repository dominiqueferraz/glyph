part of 'cavern.dart';

const _reed = Color(0xff548258);
const _leaf = Color(0xffb5d574);
const _copper = Color(0xffc3693c);

Paint _line(Color ink, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..color = ink;

double _phase(double t, double start, double end) =>
    Curves.easeInOut.transform(((t - start) / (end - start)).clamp(0.0, 1.0));

void _blade(Canvas c, Offset base, double angle, double scale) {
  c.save();
  c.translate(base.dx, base.dy);
  c.rotate(angle);
  c.scale(scale);
  _sheet(
    c,
    Path()
      ..moveTo(0, 0)
      ..cubicTo(17, -46, 55, -24, 90, -36)
      ..cubicTo(65, -9, 58, 10, 0, 0)
      ..close(),
    _reed,
  );
  _sheet(
    c,
    Path()
      ..moveTo(0, 0)
      ..cubicTo(17, -46, 55, -24, 90, -36)
      ..quadraticBezierTo(53, -14, 0, 0)
      ..close(),
    _leaf,
    lift: 1.5,
  );
  c.restore();
}

// The seed catches in a pocket of soil immediately below the overflow.
class FirstShoot extends CustomPainter {
  const FirstShoot(this.view, this.channel, this.t);
  final ChamberView view;
  final SeedChannel channel;
  final double t;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    view.transform(c);
    c.clipPath(channel.growthArea);
    c.save();
    c.clipPath(channel.pocket);
    c.drawPath(channel.pocket, Paint()..color = paper);
    c.save();
    c.translate(channel.root.dx, channel.root.dy);
    final trough = Path()
      ..moveTo(-82, -16)
      ..cubicTo(-40, 3, -4, -19, 36, -4)
      ..quadraticBezierTo(69, -10, 88, -22)
      ..lineTo(90, 60)
      ..lineTo(-83, 60)
      ..close();
    _sheet(c, trough, const Color(0xff87502c));
    c.save();
    c.clipPath(trough);
    final dirt = WallDice(521);
    for (int i = 0; i < 112; i++) {
      c.drawCircle(
        Offset(dirt.range(-88, 125), dirt.range(-11, 52)),
        dirt.range(1.3, 6),
        Paint()
          ..color = i.isEven
              ? const Color(0xffb47845)
              : const Color(0xff522f21),
      );
    }
    c.restore();
    final roots = _phase(t, .19, .39);
    if (roots > 0) {
      for (final dx in [-53.0, -24.0, 14.0, 49.0]) {
        c.drawPath(
          Path()
            ..moveTo(0, -4)
            ..cubicTo(
              4,
              15 * roots,
              dx * roots,
              18 * roots,
              dx * roots,
              roots * (44 - dx.abs() * .34),
            ),
          _line(const Color(0xfff7ce87), 4),
        );
      }
    }
    c.restore();
    c.restore();
    final shootPath = channel.stem;
    const duration = _VineGrip.contact - .28;
    final growth =
        .5 - .5 * math.cos(math.pi * ((t - .28) / duration).clamp(0.0, 1.0));
    final grip = _VineGrip(t);
    final lift = grip.lift;
    final endPoint = channel.latch - Offset(0, grip.rise);
    if (growth > .0001) {
      final end = shootPath.length * growth;
      final tip = shootPath.getTangentForOffset(end)!;
      final stem = shootPath.extractPath(0, end);
      if (lift > 0) {
        stem.cubicTo(
          tip.position.dx + 12 * lift,
          tip.position.dy - 34 * lift,
          endPoint.dx + 18 * lift,
          endPoint.dy + 23 * lift,
          endPoint.dx,
          endPoint.dy,
        );
      }
      // New growth is thin at the folded tip. Older fibres thicken toward
      // the root as the next pair of leaves unfurls.
      final shape = stem.computeMetrics().first;
      final edge = Path();
      final back = <Offset>[];
      final n = math.max(1, (shape.length / 10).ceil());
      final girth = _phase(t, .62, _VineGrip.tight);
      for (int i = 0; i <= n; i++) {
        final pose = shape.getTangentForOffset(shape.length * i / n)!;
        final radius =
            2.0 + 3 * girth + (6.5 - 3 * girth) * math.sqrt(1 - i / n);
        final delta = Offset(-pose.vector.dy, pose.vector.dx) * radius;
        final left = pose.position + delta;
        if (i == 0) {
          edge.moveTo(left.dx, left.dy);
        } else {
          edge.lineTo(left.dx, left.dy);
        }
        back.add(pose.position - delta);
      }
      for (final p in back.reversed) {
        edge.lineTo(p.dx, p.dy);
      }
      _sheet(c, edge..close(), _reed, lift: 2.5);
      c.drawPath(stem, _line(const Color(0xff8da675), 2.7));
      for (final (d, side, span) in channel.buds) {
        final bud = _phase(
          t,
          .28 + duration * (math.acos(1 - 2 * d) / math.pi),
          .40 + duration * (math.acos(1 - 2 * d) / math.pi),
        );
        if (growth <= d || bud <= 0) continue;
        final pos = shootPath.getTangentForOffset(d * shootPath.length)!;
        c.save();
        c.translate(pos.position.dx, pos.position.dy);
        c.rotate(pos.angle);
        c.scale(1, side);
        _blade(c, Offset.zero, .32 + bud * .86, span * bud);
        c.restore();
      }
      if (growth < 1) {
        c.save();
        c.translate(tip.position.dx, tip.position.dy);
        c.rotate(tip.angle);
        _blade(c, Offset.zero, .23, .23);
        c.restore();
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(FirstShoot old) =>
      old.channel != channel ||
      old.t != t ||
      old.view.scale != view.scale ||
      old.view.origin != view.origin;
}

class FloatingHusk extends CustomPainter {
  const FloatingHusk(this.view, this.channel, this.t, this.depth);
  final ChamberView view;
  final SeedChannel channel;
  final double t, depth;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    view.transform(c);
    final lip = channel.lip;
    final travel = _phase(t, 0, .23);
    final surface = lip.dy + (1 - depth - SeedBed.lipGap) * 144;
    final start = Offset(lip.dx - 52, surface);
    final course =
        (Path()
              ..moveTo(start.dx, start.dy)
              ..cubicTo(
                lip.dx - 9,
                surface,
                lip.dx - 25,
                lip.dy - 5,
                lip.dx,
                lip.dy,
              )
              ..cubicTo(
                lip.dx + 35,
                lip.dy - 1,
                channel.root.dx - 35,
                channel.root.dy - 12,
                channel.root.dx,
                channel.root.dy - 6,
              ))
            .computeMetrics()
            .first;
    final distance = course.length * travel;
    final tail = course.length * _phase(t, .23, .40);
    if (distance > tail) {
      final flow = course.extractPath(tail, distance);
      c.drawPath(flow, _line(const Color(0xff6497b0), 14));
      c.drawPath(
        flow.shift(const Offset(0, -5)),
        _line(const Color(0xffbadfed), 4),
      );
    }
    final p = course.getTangentForOffset(distance)!.position;
    c.translate(p.dx, p.dy - 5 - 19 * math.sin(travel * math.pi));
    final crack = _phase(t, .21, .41);
    c.rotate(-.23 + travel * .78 + .38 * math.sin(travel * 2 * math.pi));
    c.scale(1 - .38 * crack, 1 - .28 * crack);
    _sheet(
      c,
      Path()
        ..moveTo(-29, 0)
        ..quadraticBezierTo(-3, -31, 29, 0)
        ..quadraticBezierTo(0, 23, -29, 0)
        ..close(),
      _copper,
    );
    _sheet(
      c,
      Path()
        ..moveTo(-27, 0)
        ..quadraticBezierTo(-3, -28, 27, 0)
        ..quadraticBezierTo(2, -4, -27, 0)
        ..close(),
      _ochre,
      lift: 2,
    );
    c.restore();
  }

  @override
  bool shouldRepaint(FloatingHusk old) =>
      old.depth != depth ||
      old.channel != channel ||
      old.t != t ||
      old.view.scale != view.scale ||
      old.view.origin != view.origin;
}

// A view through the threshold, with the same seams and materials as the room.
class ThresholdScene extends CustomPainter {
  const ThresholdScene(this.address, this.t);
  final String address;
  final double t;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 600);
    c.clipRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 600, 248),
        const Radius.circular(17),
      ),
    );
    c.drawPaint(
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 248), const [
          Color(0xff39352d),
          Color(0xffa78c68),
        ]),
    );
    for (final x in [42.0, 300.0, 558.0]) {
      c.save();
      c.translate(x, 175);
      _sheet(c, _arch(122), _lead, lift: 8);
      _sheet(c, _arch(110), _iron, lift: 6);
      c.restore();
    }
    _sheet(
      c,
      Path()
        ..moveTo(0, 176)
        ..quadraticBezierTo(320, 222, 600, 153)
        ..lineTo(600, 260)
        ..lineTo(0, 260)
        ..close(),
      _lead,
      lift: 8,
    );
    switch (address) {
      case '3D1':
        _plate(c, 300, 197, 332, 24, _iron);
        _plate(c, 300, 182, 294, 13, _silver);
        for (final x in [210.0, 300.0, 390.0]) {
          _plate(c, x, 135, 20, 74, _lead);
          _sheet(
            c,
            Path()
              ..moveTo(x - 30, 165)
              ..lineTo(x - 26, 120)
              ..lineTo(x - 3, 104)
              ..lineTo(x + 26, 124)
              ..lineTo(x + 29, 165)
              ..close(),
            const Color(0xff91c4d9),
          );
          _sheet(
            c,
            Path()
              ..moveTo(x - 30, 165)
              ..lineTo(x - 3, 104)
              ..lineTo(x + 10, 143)
              ..close(),
            const Color(0xffd8f1f5),
          );
          _disc(c, x, 140, 10, _iron);
        }
        _plate(c, 300, 95, 242, 11, _ochre);
        c.translate(300, 66);
        c.rotate(t * .52);
        for (int i = 0; i < 6; i++) {
          if (i != 4) _plate(c, 0, -34, 8, 18, _ochre);
          c.rotate(math.pi / 3);
        }
        _disc(c, 0, 0, 23, _copper);
        _disc(c, 0, 0, 17, _ochre);
      case '3C3':
        for (int i = 0; i < 3; i++) {
          final y = 154.0 + i * 30;
          _sheet(
            c,
            Path()
              ..moveTo(0, y)
              ..cubicTo(172, y - 44, 340, y + 45, 600, y - 7)
              ..lineTo(600, 262)
              ..lineTo(0, 262)
              ..close(),
            Color([0xff94c8d7, 0xff6493af, 0xff466987][i]),
            lift: 6,
          );
        }
        _sheet(
          c,
          Path()
            ..moveTo(130, 157)
            ..quadraticBezierTo(284, 173, 476, 152)
            ..quadraticBezierTo(329, 233, 130, 157)
            ..close(),
          _iron,
        );
        for (final x in [219.0, 277.0, 321.0, 377.0]) {
          c.drawPath(
            Path()
              ..moveTo(300, 154)
              ..quadraticBezierTo(280, 192, x, 191),
            _line(const Color(0xfff7edcc), 6),
          );
        }
        c.drawPath(
          Path()
            ..moveTo(300, 158)
            ..cubicTo(246, 83, 342, 83, 299, -15),
          _line(_reed, 16),
        );
        _blade(c, const Offset(285, 119), .1 - .17 * t, 1.55);
        _blade(c, const Offset(302, 70), 3.8 + .16 * t, 1.06);
        _disc(c, 298, 157, 13, _ochre);
      case '3D2':
        for (int i = 0; i < 6; i++) {
          _plate(c, 565 - i * 37, 91 + i * 29, 257, 26, _lead);
          _plate(c, 565 - i * 37, 77 + i * 29, 257, 7, _silver);
        }
        for (final x in [119.0, 220.0, 321.0]) {
          c.drawPath(
            Path()
              ..moveTo(220, 252)
              ..quadraticBezierTo(222, 136, x, 106)
              ..lineTo(x, 53),
            _line(_copper, 13),
          );
          _blade(c, Offset(x, 62), -.15, .61);
          _ring(c, Offset(x, 98), 33, 7, _ochre);
          if (x != 220) {
            _disc(c, x, 98, 29, _copper);
            _disc(c, x - 10, 87, 8, _ochre);
          }
        }
        _disc(c, 356 + 12 * t, 191, 29, _copper);
        _disc(c, 346 + 12 * t, 180, 8, _ochre);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(ThresholdScene old) =>
      old.address != address || old.t != t;
}

// The fork on the unlit wick echoes Nib's two tips. The glass remains
// fastened behind the same sill as the sealed door.
class SleepingLamp extends CustomPainter {
  const SleepingLamp(this.view, this.t);
  final ChamberView view;
  final double t;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    view.transform(c);
    c.translate(150, Cavern.gridTop + 7 * 144 + 170);
    // Fine roots of the dormant plant disappear behind the chipped foot.
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      final reach = side > 0 ? 191.0 : 163.0;
      _sheet(
        c,
        Path()
          ..moveTo(22, -14)
          ..cubicTo(91, -64, 96, -8, reach, -50)
          ..cubicTo(116, -2, 92, -56, 40, -4)
          ..close(),
        const Color(0xff667586),
        lift: 2,
      );
      c.drawPath(
        Path()
          ..moveTo(85, -33)
          ..quadraticBezierTo(113, -32, 130, -63)
          ..moveTo(118, -47)
          ..quadraticBezierTo(116, -62, 106, -71)
          ..moveTo(139, -32)
          ..quadraticBezierTo(151, -25, reach, -27),
        _line(_lead, 3),
      );
      c.restore();
    }
    // Blown glass with a narrow throat and a flared reservoir.
    final glass = Path()
      ..moveTo(-37, -144)
      ..lineTo(37, -144)
      ..cubicTo(27, -101, 67, -87, 55, -51)
      ..quadraticBezierTo(52, -34, 35, -25)
      ..lineTo(-35, -25)
      ..cubicTo(-90, -72, -26, -93, -37, -144)
      ..close();
    _sheet(c, glass, _iron, lift: 7);
    c.save();
    c.clipPath(glass);
    c.drawPath(
      glass,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(-55, 0),
          const Offset(59, 0),
          const [
            Color(0xff40526a),
            Color(0xffc3d3d9),
            Color(0xff8599a8),
            Color(0xff35445b),
          ],
          [0, .34, .71, 1],
        ),
    );
    c.drawPath(
      Path()
        ..moveTo(-27, -133)
        ..cubicTo(-22, -83, -62, -77, -39, -44),
      _line(const Color(0x96edf6fa), 6),
    );
    final y = -145 + 68 * t;
    _sheet(
      c,
      Path()
        ..moveTo(-8, -32)
        ..lineTo(-5, y + 24)
        ..quadraticBezierTo(-13, y + 10, -10, y - 2)
        ..lineTo(1, y + 14)
        ..lineTo(14, y - 6)
        ..quadraticBezierTo(14, y + 12, 6, y + 23)
        ..lineTo(9, -32)
        ..close(),
      _dark,
      lift: 2,
    );
    _plate(c, 0, -41, 33, 17, const Color(0xff836247));
    _plate(c, 0, -50, 39, 6, _ochre);
    c.restore();
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      final guard = Path()
        ..moveTo(43, -19)
        ..cubicTo(109, -53, 54, -98, 43, -131);
      c.drawPath(guard, _line(_iron, 10));
      c.drawPath(guard.shift(const Offset(-2, 0)), _line(_silver, 2));
      _disc(c, 44, -124, 6, _ochre);
      c.restore();
    }
    _sheet(
      c,
      Path()
        ..moveTo(-52, -132)
        ..quadraticBezierTo(-29, -135, -18, -157)
        ..lineTo(18, -157)
        ..quadraticBezierTo(29, -135, 52, -132)
        ..close(),
      _iron,
    );
    _plate(c, 0, -131, 110, 8, const Color(0xffaf8554));
    _plate(c, 0, -130, 55, 5, _dark);
    _plate(c, 0, -156, 43, 6, _lead);
    _sheet(
      c,
      Path()
        ..moveTo(-71, -2)
        ..lineTo(-53, -33)
        ..lineTo(48, -33)
        ..lineTo(50, -21)
        ..lineTo(58, -23)
        ..lineTo(70, -2)
        ..close(),
      _iron,
    );
    _plate(c, 0, -6, 147, 12, _lead);
    for (final x in [-46.0, 46.0]) {
      _disc(c, x, -7, 5, _ochre);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(SleepingLamp old) =>
      old.t != t ||
      old.view.scale != view.scale ||
      old.view.origin != view.origin;
}

void _sheet(Canvas c, Path p, Color color, {double lift = 3}) {
  c.drawPath(
    p.shift(Offset(0, lift * .6)),
    Paint()..color = const Color(0x580e0c0a),
  );
  c.drawPath(p, Paint()..color = color);
  c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = lift * .52
      ..color = const Color(0x58fff2ce),
  );
}

const _iron = Color(0xff372e26),
    _lead = Color(0xff73685b),
    _silver = Color(0xffcdbfa9),
    _ochre = Color(0xffd6ad70),
    _dark = Color(0xff161311);
void _plate(
  Canvas c,
  double x,
  double y,
  double w,
  double h,
  Color ink, {
  double r = 3,
}) {
  _sheet(
    c,
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        Radius.circular(r),
      ),
    ),
    ink,
    lift: 4,
  );
}

void _disc(Canvas c, double x, double y, double r, Color ink) {
  _sheet(
    c,
    Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
    ink,
  );
}

void _ring(Canvas c, Offset p, double r, double width, Color color) {
  c.drawCircle(
    p,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color,
  );
}

Path _arch(double r) => Path()
  ..moveTo(-r, 65)
  ..lineTo(-r, -8)
  ..arcTo(
    Rect.fromCircle(center: const Offset(0, -8), radius: r),
    math.pi,
    math.pi,
    false,
  )
  ..lineTo(r, 65)
  ..close();
