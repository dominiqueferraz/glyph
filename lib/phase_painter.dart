import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import 'cavern.dart';
import 'engine.dart';
import 'shaft.dart' show CoastSetting;

// Positions blend from the preceding confirmed step to this one. Sample
// every surface, release, impact and ripple at that same instant.
double motionStep(HeatEngine run, double blend) =>
    math.max(0, run.sceneStep - 1 + blend);

/// Each lava cell bubbles in simulation time, fading as its heat is spent.
class LavaBubbles extends CustomPainter {
  LavaBubbles(this.time, this.column, this.heat);
  final double time, heat;
  final int column;

  @override
  void paint(Canvas canvas, Size size) {
    if (heat <= 0) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width, size.height);
    final rim = Paint()
      ..color = const Color(0xff932b0e).withValues(alpha: heat);
    final glow = Paint()
      ..color = const Color(0xffffbe31).withValues(alpha: heat);
    final glint = Paint()
      ..color = const Color(0xfffff2a1).withValues(alpha: heat);
    for (final (i, x) in const [.18, .41, .61, .82].indexed) {
      final t = (time * (.53 + i * .061) + .31 * i + .43 * column + .23) % 1;
      final drift = .038 * math.sin(t * 6 + i);
      final center = Offset(x + drift, .82 - .8 * t);
      final radius = (.072 + .032 * ((i + column) % 2)) * math.sqrt(heat);
      if (t < .82) {
        final r = radius * math.sqrt(t / .82);
        canvas.drawCircle(center, r, rim);
        canvas.drawCircle(center, .8 * r, glow);
        canvas.drawCircle(center - Offset(.24 * r, .3 * r), .32 * r, glint);
      } else {
        // The dome bursts into two flecks that fall back into this cell.
        final burst = (t - .82) / .18;
        for (final side in [-1, 1]) {
          canvas.drawCircle(
            Offset(x + side * radius * burst, .16 - .45 * burst * (1 - burst)),
            .42 * radius * (1 - burst),
            glow,
          );
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LavaBubbles oldDelegate) =>
      time != oldDelegate.time ||
      column != oldDelegate.column ||
      heat != oldDelegate.heat;
}

/// The snowflake stays on a single block as its wet edges recede.
class IcePainter extends CustomPainter {
  const IcePainter(
    this.warmth, {
    this.time = 0,
    this.age = 0,
    this.water,
    required this.outline,
  });
  final Path outline;

  final double warmth, time, age;
  final PoolPainter? water;
  // Finish in two beats, with just the first 50 ms for the final cracks.
  static const duration = 2 * HeatEngine.beat / HeatEngine.hz;
  static const _crackTime = .05;
  static const _centre = Offset(70, 75);
  static const _cracks = [
    [_centre, Offset(86, 53), Offset(76, 48), Offset(101, 0)],
    [_centre, Offset(100, 84), Offset(114, 71), Offset(144, 80)],
    [_centre, Offset(53, 101), Offset(64, 106), Offset(36, 144)],
    [_centre, Offset(47, 62), Offset(34, 68), Offset(0, 49)],
  ];

  static double _melt(double age) =>
      ((age - _crackTime) / (duration - _crackTime)).clamp(0.0, 1.0);

  static double waterDepth(double age, double before, double depth) {
    final t = _melt(age);
    // The wider base melts first. Finish filling before the last sliver
    // disappears, so it dissolves into the surface.
    return ui.lerpDouble(before, depth, 1 - (1 - t) * (1 - t))!;
  }

  static final _crystal = _snowflake();

  static Path _snowflake() {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      final axis = Offset(math.sin(angle), -math.cos(angle));
      final side = Offset(-axis.dy, axis.dx);
      path
        ..moveTo(0, 0)
        ..lineTo(53 * axis.dx, 53 * axis.dy);
      for (final width in [-13.0, 13.0]) {
        final tip = axis * 44 + side * width;
        path
          ..moveTo(31 * axis.dx, 31 * axis.dy)
          ..lineTo(tip.dx, tip.dy);
      }
    }
    return path;
  }

  void _face(Canvas canvas, {double melt = 0, double height = 1}) {
    // A solid face keeps the tint identical over water, rock and the glacier.
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(60, 144),
        const [Color(0xffade8f7), Color(0xff77b9da), Color(0xff568dbb)],
        const [0, .55, 1],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, 144, 144), paint);
    paint.shader = null;
    canvas.drawPath(
      Path()
        ..moveTo(0, 4)
        ..lineTo(115, 0)
        ..lineTo(45, 26)
        ..lineTo(0, 90)
        ..close(),
      paint..color = const Color(0x529fffff),
    );
    canvas.drawPath(
      Path()
        ..moveTo(144, 24)
        ..lineTo(86, 110)
        ..lineTo(0, 144)
        ..lineTo(144, 144)
        ..close(),
      paint..color = const Color(0x272c517a),
    );
    paint.color = const Color(0x81e0ffff);
    canvas.drawCircle(const Offset(42, 22), 6, paint);
    canvas.drawCircle(const Offset(102, 122), 6, paint);

    // Keep the crystal round even on a shallow shelf.
    canvas.save();
    canvas.translate(72, 72);
    final scale = math.min(.51, height * .93);
    canvas.scale(scale, scale / height);
    canvas.drawPath(
      _crystal,
      paint
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xff26567f).withValues(alpha: .38 * (1 - melt))
        ..strokeWidth = 15,
    );
    canvas.drawPath(
      _crystal,
      paint
        ..color = const Color(0xfff8fbff).withValues(alpha: .87 * (1 - melt))
        ..strokeWidth = 9,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (age >= duration || size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 144, size.height / 144);
    final t = _melt(age);
    if (t == 0) {
      canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xff39678d),
      );
    }
    canvas.clipPath(outline);
    if (t == 0) {
      final ink = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xff354e6c);
      _face(canvas, height: size.height / size.width);
      canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0x98e6ffff),
      );
      final length = ui.lerpDouble(
        warmth * .8,
        1,
        (age / _crackTime).clamp(0.0, 1.0),
      )!;
      for (final (i, points) in _cracks.indexed) {
        final extent = (length * 1.4 - i * .13).clamp(0.0, 1.0);
        if (extent == 0) continue;
        final crack = Path()..addPolygon(points, false);
        final line = crack.computeMetrics().first;
        canvas.drawPath(
          line.extractPath(0, extent * line.length),
          ink..strokeWidth = 2 + 3 * length,
        );
      }
      _meltwater(canvas, warmth);
    } else {
      _thaw(canvas, t);
    }
    canvas.restore();
  }

  // Surface water stays inside the solid square until it joins the pool.
  // The wet edge tracks stored heat even between casts or with motion off.
  void _meltwater(Canvas canvas, double heat, {double opacity = 1}) {
    if (heat <= 0) return;
    final wet = math.sqrt(heat);
    final edge = 141 - 32 * wet;
    final film = Path()
      ..moveTo(3, edge)
      ..relativeCubicTo(45, -10, 90, 10, 138, 0);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = PoolPainter.crest.withValues(alpha: opacity * wet);
    canvas.drawPath(film, paint);
    canvas.drawPath(
      film
        ..lineTo(141, 141)
        ..lineTo(3, 141)
        ..close(),
      paint
        ..style = PaintingStyle.fill
        ..color = const Color(0xff337fa5)
            .withValues(alpha: .85 * wet * opacity),
    );

    // Beads gather near the rim and slide into the wet edge.
    for (final (x, start, offset) in const [
      (22.0, 28.0, .24),
      (119.0, 40.0, .72),
      (91.0, 27.0, .05),
    ]) {
      final t = (time * .72 + offset) % 1;
      final fall = math.max(0.0, (t - .3) / .7);
      final y = start + (edge - start) * fall * fall;
      final size = math.sqrt(wet) * math.min(1.0, math.min(t * 4, (1 - t) * 9));
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(size);
      canvas.drawPath(
        Path()
          ..moveTo(0, -22)
          ..cubicTo(28, 23, -28, 23, 0, -22),
        paint..color = const Color(0xff15597f).withValues(alpha: opacity),
      );
      canvas.drawCircle(
        Offset.zero,
        7,
        paint..color = const Color(0xff5fd2fa).withValues(alpha: opacity),
      );
      canvas.drawCircle(
        const Offset(-2, -3),
        3.5,
        paint..color = PoolPainter.crest.withValues(alpha: opacity),
      );
      canvas.restore();
    }
  }

  void _thaw(Canvas canvas, double t) {
    final depth = water?.depth ?? 1.0;
    final surface = 144 * (1 - depth);
    final h = 144 * (1 - t);
    final inset = 72 * t * t;
    final top = (surface + 12 * depth) * t;
    final bottom = top + h;
    final radius = math.min(48 * t, .48 * h);
    final left = inset, right = 144 - inset;
    final dip = 10 * math.sin(math.pi * t);
    final ice = Path()
      ..moveTo(left, top + radius)
      ..quadraticBezierTo(left, top, left + radius, top)
      ..cubicTo(
        72 - dip,
        top + dip,
        72 + dip,
        top - dip * .5,
        right - radius,
        top,
      )
      ..quadraticBezierTo(right, top, right, top + radius)
      ..lineTo(right, bottom - radius)
      ..quadraticBezierTo(right, bottom, right - radius, bottom)
      ..lineTo(left + radius, bottom)
      ..quadraticBezierTo(left, bottom, left, bottom - radius)
      ..close();
    canvas.save();
    canvas.clipPath(ice);
    // Erode the design at the edges as the block settles. Keep its
    // original stroke widths instead of scaling the snowflake to a dot.
    canvas.translate(0, top - (144 - h) * .5);
    _face(canvas, melt: t * t);
    canvas.restore();
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.save();
    canvas.clipPath(ice);
    canvas.drawPath(
      ice,
      paint
        ..strokeWidth = 6
        ..color = const Color(0xff466685),
    );
    final wet = math.sin(math.pi * t);
    if (t < .25) {
      _meltwater(canvas, warmth, opacity: 1 - 4 * t);
      for (final points in _cracks) {
        canvas.drawPath(
          Path()..addPolygon(points, false),
          paint
            ..strokeWidth = 5
            ..color = const Color(0xff354e6c)
                .withValues(alpha: math.max(0, 1 - 4 * t)),
        );
      }
    }
    for (final (i, u) in const [.13, .65, .86].indexed) {
      final x = left + (right - left) * u;
      final fall = ((t - .1 * i) / .8).clamp(0.0, 1.0);
      final y = top + math.min(h, math.max(0.0, surface - top)) * fall * fall;
      final opacity = wet * math.min(1.0, 5 * (1 - fall));
      paint.color = const Color(0xfff8fbff).withValues(alpha: opacity);
      canvas.drawLine(
        Offset(x, top),
        Offset(x, y),
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawCircle(
        Offset(x, y),
        4.5 * wet,
        paint..style = PaintingStyle.fill,
      );
    }
    // The submerged part takes on the colour of the pool. Keep a
    // narrow highlight where the ice meets the moving waterline.
    if (water case final pool? when depth > 0) {
      canvas.scale(144);
      final edge = pool._waves(1, const [.01]).single;
      canvas.drawPath(
        edge,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = .029
          ..color = PoolPainter.crest.withValues(alpha: wet),
      );
      canvas.drawPath(
        edge
          ..lineTo(1, 1)
          ..lineTo(0, 1)
          ..close(),
        paint
          ..style = PaintingStyle.fill
          ..color = PoolPainter.midwater.withValues(alpha: .85 * t),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(IcePainter old) =>
      old.outline != outline ||
      old.warmth != warmth ||
      warmth > 0 && old.time != time ||
      old.age != age ||
      old.water != water;
}

/// Adjacent submerged cells share one gradient. Only a free surface
/// has a crest, so the water flows visually through the opening.
class SeaSquare extends CustomPainter {
  const SeaSquare(
    this.col,
    this.row,
    this.rows,
    this.depth,
    this.time, {
    required this.coast,
    this.lava = const [],
  });
  final CoastSetting coast;
  final List<(Offset, double)> lava;
  final int col, row, rows;
  final double depth, time;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    final rect = Rect.fromLTWH(0, 1 - depth, 1, depth);
    canvas.clipRect(rect, doAntiAlias: false);
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, -row.toDouble()),
        Offset(0, rows - row.toDouble()),
        coast.waterColors,
        const [0, .46, 1],
      );
    canvas.drawPaint(paint);
    paint.shader = null;
    // Sample each shaft of light in room coordinates so it crosses
    // neighbouring squares without a visible seam.
    final drift = .08 * math.sin(time * .7);
    final slope = coast == CoastSetting.frozenWreck ? .24 : -.35;
    paint.color = coast.sunlight.withValues(
      alpha: coast == CoastSetting.volcanicShelf ? .055 : .095,
    );
    for (var beam = -2; beam < 8; beam++) {
      final x = .7 + 1.83 * beam - col + slope * row + drift;
      final width = (beam.isEven ? .16 : .32) + row * .012;
      if (x + width + .4 < 0 || x > 1.4) continue;
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x + width, 0)
          ..lineTo(x + slope + width + .012, 1)
          ..lineTo(x + slope, 1)
          ..close(),
        paint,
      );
    }
    // The glow is clipped to the liquid and fades with the lava's heat.
    const radius = 2.6;
    for (final (source, heat) in lava) {
      final center = source - Offset(col.toDouble(), row.toDouble());
      if (center.dx < -radius ||
          center.dx > 1 + radius ||
          center.dy < -radius ||
          center.dy > 1 + radius) {
        continue;
      }
      paint
        ..color = const Color(0xffffffff)
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            const Color(0xffff954c).withValues(alpha: .72 * heat),
            const Color(0xffff5a40).withValues(alpha: .23 * heat),
            const Color(0x00ff5a40),
          ],
          const [0, .48, 1],
        );
      canvas.drawPaint(paint);
      paint.shader = null;
    }
    final seed = (col * 47 + row * 71) % 37;
    for (var i = 0; i < 4; i++) {
      final x = .08 + ((seed + 13 * i) % 30) / 36;
      final y = 1 - ((seed * .13 + i * .31 + time * .045) % 1);
      final point = Offset(x + .027 * math.sin(time + i + seed), y);
      canvas.drawCircle(
        point,
        i == 0 ? .041 : .014,
        paint
          ..color = const Color(0x77a8effb)
          ..style = i == 0 ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = .012,
      );
    }
    if (depth < 1) {
      canvas.drawLine(
        rect.topLeft,
        rect.topRight,
        paint
          ..strokeWidth = .046
          ..color = PoolPainter.crest,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SeaSquare old) =>
      coast != old.coast ||
      !listEquals(lava, old.lava) ||
      col != old.col ||
      row != old.row ||
      rows != old.rows ||
      depth != old.depth ||
      time != old.time;
}

/// Crystals climb around Nib while it lingers in a single cell.
class IceWarning extends CustomPainter {
  const IceWarning(this.beats, this.trapped);
  final int beats;
  final bool trapped;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    canvas.translate(.5, .6);
    final spread = trapped ? 1.0 : ((beats - 3) / 10).clamp(.1, .9);
    final edge = Paint()
      ..color = const Color(0xffffffff)
      ..strokeWidth = .025
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: .37),
      math.pi * (.5 - spread),
      math.pi * 2 * spread,
      false,
      edge,
    );
    for (int i = -5; i <= 5; i++) {
      if (i.abs() > spread * 5) continue;
      canvas.save();
      canvas.rotate(i * math.pi / 5);
      canvas.drawPath(
        Path()
          ..moveTo(-.069, .36)
          ..lineTo(0, .5)
          ..lineTo(.069, .36)
          ..close(),
        Paint()..color = frostBlue,
      );
      canvas.drawLine(const Offset(0, .35), const Offset(0, .49), edge);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(IceWarning old) =>
      beats != old.beats || trapped != old.trapped;
}

/// Draw the actual free surface and clip the bands and bubbles to the bed.
/// All lengths are measured in cells, independent of how much liquid remains.
class PoolPainter extends CustomPainter {
  static const crest = Color(0xfffff9ea);
  static const shallows = Color(0xffa7b4c1);
  static const midwater = Color(0xff798ba0);
  static const drop = Color(0xff52657c);

  PoolPainter(this.depth, this.time, this.intensity, this.hits, this.column);
  final double depth, time;
  final int column;
  final double intensity;
  bool get boiling => intensity > 0;
  final List<SurfaceImpact> hits;

  List<Path> _waves(double width, List<double> offsets) {
    final top = 1 - depth;
    // Sample all visible layers together. Only the two longer waves
    // vary by layer, and only the surface and its highlights ripple.
    final paths = [for (final _ in offsets) Path()];
    final scale = math.min(1.0, depth * 6);
    for (var i = 0; i <= 96; i++) {
      final x = width * i / 96;
      final worldX = column + x;
      final shortWave = .008 * math.cos(21 * worldX + time * 5);
      final boil = boiling
          ? intensity *
                .018 *
                math.sin(math.pi * x) *
                math.sin(worldX * 34 + time * 11)
          : 0.0;
      var ripple = 0.0;
      for (final hit in hits) {
        final age = time - hit.step / HeatEngine.hz;
        if (age < 0) continue;
        final wave = (worldX - hit.x).abs() - 1.35 * age;
        if (wave.abs() > .38) continue;
        ripple +=
            hit.amplitude *
            math.cos(wave * 21) *
            math.exp(-32 * wave * wave - 3.8 * age);
      }
      ripple = ripple.clamp(-.1, .1);
      for (var band = 0; band < offsets.length; band++) {
        final offset = offsets[band];
        final swell =
            .021 * math.sin(6.4 * worldX + time * 2.4 + offset * 7) +
            .013 * math.sin(11 * worldX - time * 3.6 + offset * 3) +
            shortWave;
        final y =
            top + offset + (swell + boil + (offset < .1 ? ripple : 0)) * scale;
        if (i == 0) {
          paths[band].moveTo(x, y);
        } else {
          paths[band].lineTo(x, y);
        }
      }
    }
    return paths;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.height);
    final width = size.width / size.height;
    canvas.clipRect(Rect.fromLTWH(0, 0, width, 1));
    final paint = Paint();
    final top = 1 - depth;
    const surface = [0.0, .01, .043];
    const bands = [(.12, shallows), (.41, midwater), (.73, Color(0xff535f70))];
    final paths = _waves(width, [
      ...surface,
      for (final (offset, _) in bands)
        if (offset <= depth + .05) offset,
    ]);
    final pool = paths.first
      ..lineTo(width, 1)
      ..lineTo(0, 1)
      ..close();
    canvas.clipPath(pool);
    // Flat bands echo the glass and timber beside the pool. Keep a lighter
    // edge at the surface even when only a shallow strip of water remains.
    canvas.drawColor(const Color(0xffc8cdd2), BlendMode.srcOver);
    for (final (index, band) in paths.skip(surface.length).indexed) {
      final ink = bands[index].$2;
      canvas.drawPath(
        band
          ..lineTo(width, 1)
          ..lineTo(0, 1)
          ..close(),
        paint..color = ink,
      );
    }
    if (boiling) {
      canvas.drawRect(
        Rect.fromLTWH(0, top, width, depth),
        paint
          ..shader = ui.Gradient.radial(Offset(0, top + .12), .9, [
            const Color(0xffffb851).withValues(alpha: .8 * intensity),
            const Color(0x00fcc473),
          ]),
      );
    }
    paint
      ..shader = null
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < (5 + (28 * intensity).round()); i++) {
      // Heat changes the population, never the position of an existing
      // bubble. Multiplying elapsed time by current heat made them jump.
      final rate = i < 5 ? .11 + .028 * (i % 3) : .67 + .13 * (i % 5);
      final progress = (column * .237 + i * .367 + time * rate) % 1;
      final x =
          .06 + (i * .713) % (width - .12) + .035 * math.sin(9 * progress + i);
      final y = 1 - progress;
      if (y < top - .03) continue;
      final radius = (.011 + .011 * (i % 4)) * (1 + .35 * progress);
      final point = Offset(x, y);
      canvas.drawCircle(
        point,
        radius,
        paint
          ..strokeWidth = .009
          ..color = const Color(0x99f8f8fc),
      );
      canvas.drawArc(
        Rect.fromCircle(center: point, radius: radius * .76),
        3.6,
        1.36,
        false,
        paint
          ..color = crest
          ..strokeWidth = .012,
      );
    }
    // Keep the boundary between adjacent water cells visible at equal depth.
    canvas.drawLine(
      Offset(0, top),
      const Offset(0, 1),
      paint
        ..color = const Color(0x99323745)
        ..strokeWidth = .04,
    );
    canvas.drawLine(
      Offset(width, top),
      Offset(width, 1),
      paint
        ..color = const Color(0x77e8e8ed)
        ..strokeWidth = .035,
    );
    canvas.drawPath(
      paths[1],
      paint
        ..color = crest
        ..strokeWidth = .029,
    );
    canvas.drawPath(
      paths[2],
      paint
        ..color = const Color(0x84e8e8ed)
        ..strokeWidth = .009,
    );
    canvas.restore();

    // Two small flecks leave the crest and return to the moving surface.
    // Paint them once, in the cell where the glass entered.
    for (final hit in hits) {
      if (hit.returned != 0 || hit.x.floor() != column) continue;
      final age = time - hit.step / HeatEngine.hz;
      final progress = age / .34;
      if (progress < 0 || progress >= 1) continue;
      final lift = hit.amplitude * math.min(1, depth * 6);
      for (final side in [-1, 1]) {
        final x = hit.x - column + side * (.06 + .19 * progress);
        final y = top - lift * (9 + side) * progress * (1 - progress);
        final r = size.height * lift * (.44 - .16 * progress);
        final at = Offset(x, y) * size.height;
        canvas.drawCircle(
          at,
          r,
          paint
            ..style = PaintingStyle.fill
            ..color = midwater,
        );
        canvas.drawCircle(
          at - Offset(.18, .25) * r,
          r * .62,
          paint..color = crest,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PoolPainter old) =>
      old.depth != depth ||
      old.time != time ||
      old.intensity != intensity ||
      old.column != column;
}

// Each simultaneous draw needs its own uniforms. Reuse the slots on later
// frames without retaining references to previous attempts.
class _ShaderSlots {
  _ShaderSlots(this.program);
  final ui.FragmentProgram program;
  final _slots = <ui.FragmentShader>[];
  ui.FragmentShader operator [](int index) {
    if (index == _slots.length) _slots.add(program.fragmentShader());
    return _slots[index];
  }

  void dispose() {
    for (final shader in _slots) {
      shader.dispose();
    }
  }
}

class MaterialShaders {
  MaterialShaders._(this._vapour, this._slag);
  final _ShaderSlots _vapour, _slag;
  static Future<MaterialShaders> load() async {
    final programs = await Future.wait([
      for (final name in ['vapour', 'slag'])
        ui.FragmentProgram.fromAsset('shaders/$name.frag'),
    ]);
    return MaterialShaders._(
      _ShaderSlots(programs.first),
      _ShaderSlots(programs.last),
    );
  }

  void dispose() {
    _vapour.dispose();
    _slag.dispose();
  }
}

void _shade(
  Canvas canvas,
  ui.FragmentShader shader,
  Rect area,
  List<double> uniforms,
) {
  for (final (i, value) in uniforms.indexed) {
    shader.setFloat(i, value);
  }
  canvas.drawRect(area, Paint()..shader = shader);
}

void drawMist(
  Canvas canvas,
  ChamberView v,
  Cavern cave,
  HeatEngine world,
  double time,
  double blend,
  MaterialShaders? shaders,
) {
  if (world.mist.isEmpty) return;
  // One continuous plume per connected band of vapour. Colour and
  // coverage follow the water mass, independently of parcel count or source.
  final groups = <(int, int), List<Condensate>>{};
  final paint = Paint();
  final films = <AirCell, double>{};
  for (final p in world.mist) {
    final y = ui.lerpDouble(p.previousY, p.y, blend)!;
    if (p.phase == Phase.vapour &&
        p.parent.sea &&
        world.bodies.any(
          (b) =>
              b.sea &&
              b.property == Property.liquid &&
              b.column == p.x.floor() &&
              b.row == y.floor() &&
              y >= b.faceTop,
        )) {
      final centre = v.position(p.x, y);
      final r = v.cell * .43 * math.sqrt(p.mass);
      canvas.drawCircle(
        centre,
        r,
        paint
          ..style = PaintingStyle.fill
          ..color = const Color(0x554fbde9),
      );
      canvas.drawCircle(
        centre,
        r,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = v.cell * .018
          ..color = const Color(0xc2bcf8ff),
      );
      canvas.drawCircle(
        centre - Offset(r * .36, r * .4),
        r * .22,
        paint
          ..style = PaintingStyle.fill
          ..color = const Color(0xeeffffff),
      );
      continue;
    }
    if (p.phase == Phase.vapour) {
      groups.putIfAbsent((p.x.floor(), p.parent.row), () => []).add(p);
    }
    final release = p.evaporation;
    final left = 1 - _released(p, time);
    if (p.phase == Phase.bead ||
        (release != null && p.condensedAt != null && left > 0)) {
      final cell = (column: p.x.floor(), row: (release?.y ?? p.y).floor());
      final since = time - (p.condensedAt ?? 0) / HeatEngine.hz;
      final gathered = Curves.easeInOut.transform(
        (since / .16).clamp(0.0, 1.0),
      );
      films[cell] = (films[cell] ?? 0) + p.mass * gathered * left;
    }
    if (p.phase != Phase.falling) continue;
    final row = y.floor();
    // Ease out the seeded ceiling offset as a bead falls.
    final clearance = y - row;
    var offset = 0.0;
    if (row > 0 && clearance < .6 && world.walls[row - 1][p.x.floor()]) {
      final fall = ((clearance - .08) / .52).clamp(0.0, 1.0);
      offset =
          (cave.ceilingAt(p.x, row) - row) *
          (1 - Curves.easeInOut.transform(fall));
    }
    final centre = v.position(p.x, y + offset);
    final radius = v.cell * .044 * math.sqrt(p.mass * 16);
    canvas.drawOval(
      Rect.fromCenter(
        center: centre,
        width: radius * 2,
        height: radius * (2.1 + .52 * p.vy),
      ),
      paint..color = PoolPainter.drop,
    );
  }
  if (shaders != null) {
    var index = 0;
    double height(Condensate p) => ui.lerpDouble(p.previousY, p.y, blend)!;
    for (final group in groups.entries) {
      final column = group.key.$1;
      final origin = v.position(column + .5, 0);
      final parcels = group.value..sort((a, b) => a.y.compareTo(b.y));
      final pool = parcels.first.parent;
      int i = 0;
      while (i < parcels.length) {
        final front = height(parcels[i]);
        var back = front, mass = 0.0, mixing = 0.0;
        var lip = front.floor();
        while (i < parcels.length && height(parcels[i]) - back < .8) {
          final p = parcels[i++];
          back = height(p);
          final visible = p.mass * _released(p, time);
          mass += visible;
          final share = visible * p.spreadAt(time * HeatEngine.hz, back);
          if (share > 0) lip = p.evaporation!.y.floor();
          mixing += share;
        }
        if (mass <= 0) continue;
        final spread = mixing / mass;
        double drift(int side) =>
            spread > 0 &&
                world.openAir(column + side, lip + (side == 0 ? 1 : 0))
            ? spread
            : 0;
        final reach = .48 + .58 * spread;
        final bounds = Rect.fromLTRB(
          origin.dx - v.cell * reach,
          origin.dy + (front - .08) * v.cell,
          origin.dx + v.cell * reach,
          origin.dy + (back + .8 + .64 * spread) * v.cell,
        );
        _shade(canvas, shaders._vapour[index++], bounds, [
          origin.dx,
          origin.dy,
          v.cell,
          time,
          front,
          back,
          (mass / (.36 + .12 * (back - front))).clamp(0.0, 1.0) *
              _exitFade(back),
          pool.topAt(blend) + pool.gap,
          column * 1.27,
          drift(-1),
          drift(0),
          drift(1),
          lip.toDouble(),
        ]);
      }
    }
  }
  for (final entry in films.entries) {
    _film(canvas, paint, v, cave, world, entry.key, entry.value);
  }
}

// The parcels share one continuous skin. Water collects in two uneven
// lobes instead of drawing a separate bead for every unit of heat.
void _film(
  Canvas canvas,
  Paint paint,
  ChamberView v,
  Cavern cave,
  HeatEngine world,
  AirCell cell,
  double mass,
) {
  final col = cell.column, row = cell.row;
  final rock = row > 0 && world.walls[row - 1][col];
  final origin = v.position(col.toDouble(), row.toDouble());
  canvas.save();
  canvas.translate(origin.dx, origin.dy);
  canvas.scale(v.cell);
  final fill = math.sqrt((mass / .45).clamp(0.0, 1.0));
  final edge = .46 - .44 * fill;
  final skin = Path(), lip = Path();
  // Fixed samples keep the contour attached even on a sloping rock.
  for (int i = 0; i <= 64; i++) {
    final x = i / 64;
    final ceiling = rock ? cave.ceilingAt(col + x, row) - row : 0.0;
    double bulge(double centre, double radius) {
      final u = (x - centre) / radius;
      final cap = math.max(0.0, 1 - u * u);
      return cap * cap * (1 + 1.4 * u * u);
    }

    final taper = ((math.min(x, 1 - x) - edge) / .07).clamp(0.0, 1.0);
    final depth =
        fill *
        taper *
        (.034 +
            .006 * math.sin(16 * x) +
            .123 * bulge(.34, .133) +
            .081 * bulge(.73, .096));
    if (i == 0) {
      skin.moveTo(x, ceiling);
      lip.moveTo(x, ceiling);
    }
    skin.lineTo(x, ceiling + depth);
    lip.lineTo(x, ceiling + depth);
  }
  for (int i = 64; i >= 0; i--) {
    final x = i / 64;
    skin.lineTo(x, rock ? cave.ceilingAt(col + x, row) - row : 0);
  }
  canvas.drawPath(skin, paint..color = PoolPainter.shallows);
  canvas.clipPath(skin);
  canvas.drawPath(
    lip,
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = .048
      ..color = PoolPainter.drop,
  );
  paint.style = PaintingStyle.fill;
  canvas.restore();
}

double _exitFade(double y) => ((y - .08) / .25).clamp(0.0, 1.0);

double _released(Condensate p, double time) {
  final release = p.evaporation;
  if (release == null) return p.phase == Phase.vapour ? 1 : 0;
  final phase = (time * HeatEngine.hz - release.step) / HeatEngine.beat;
  return Curves.easeInOut.transform(phase.clamp(0.0, 1.0));
}

/// One interpolated pose for the shader, inspector and hit testing.
extension RunoffPose on Runoff {
  double heightAt(double blend) => ui.lerpDouble(previousY, y, blend)!;
  double radiusAt(double sample) =>
      radius *
      Curves.easeOut.transform(
        ((sample - releasedAt) / (.14 * HeatEngine.hz)).clamp(0.0, 1.0),
      );
}

/// Evaluate one smooth surface per softening body. Each droplet begins in
/// contact with the sheet before the connecting neck pinches off.
class FlowPainter extends CustomPainter {
  FlowPainter(
    this.run,
    this.view,
    this.blend,
    this.phase,
    this.shaders, {
    this.flameCentre,
    this.flameScale = 1,
  });
  final Offset? flameCentre;
  final double flameScale;
  final HeatEngine run;
  final ChamberView view;
  final double blend, phase;
  final MaterialShaders shaders;
  @override
  void paint(Canvas canvas, Size size) {
    final v = view;
    final sample = motionStep(run, blend);
    final t = sample / HeatEngine.hz;
    var slot = 0;
    for (final body in run.bodies) {
      if (body.property != Property.meltable ||
          body.meltsToWater ||
          body.received == 0) {
        continue;
      }
      final amount = body.softnessAt(phase);
      if (amount == 0) continue;
      final f = run.flows.where((f) => f.parent == body).firstOrNull;
      final fall = f == null
          ? 0.0
          : ((sample - f.releasedAt) / (.48 * HeatEngine.hz)).clamp(0.0, 1.0);
      final drain = f == null
          ? 0.0
          : ui.lerpDouble(f.previousDrain, f.drain, blend)!;
      final hit = f?.shed == true ? null : f?.caughtAt;
      final contact = hit != null && sample >= hit;
      final spread = contact
          ? Curves.easeOut.transform(
              ((sample - hit) / (.27 * HeatEngine.hz)).clamp(0.0, 1.0),
            )
          : 0.0;
      final px = f?.x ?? body.column + .5;
      final nibY = run.outcome == Outcome.escaped
          ? run.y
          : ui.lerpDouble(run.previousY, run.y, blend)!;
      final landed = f?.settledAt;
      final settled = landed == null || contact
          ? 0.0
          : Curves.easeOut.transform(((sample - landed) / 36).clamp(0.0, 1.0));
      final y = f == null
          ? body.topAt(blend) + .5
          : contact
          ? nibY + f.impactOffset
          : ui.lerpDouble(f.previousY, f.y, blend)! +
                .35 * (1 - f.liquid) * settled;
      final c = v.position(px, y);
      // Only the clinging film moves with the visible flame. Released
      // drops retain their world positions, even when Nib turns or tucks.
      var offset = Offset.zero;
      if (contact && drain < 1) {
        final flame =
            flameCentre ??
            v.position(ui.lerpDouble(run.previousX, run.x, blend)!, nibY);
        offset = (flame - c) / v.cell;
      }
      final coords = <double>[];
      var bottom = 1.65;
      double since(int? start, double seconds) => start == null
          ? 0
          : ((sample - start) / (HeatEngine.hz * seconds)).clamp(0.0, 1.0);
      final immersion = List<double>.filled(4, 0);
      final resting = List<double>.filled(4, 0);
      for (int i = 0; i < 4; i++) {
        if (f == null || i >= f.rivulets.length) {
          coords.addAll(const [9.0, 9.0, 0.0]);
          continue;
        }
        final drop = f.rivulets[i];
        immersion[i] = since(drop.submergedAt, .16);
        resting[i] = since(drop.landedAt, .19);
        final dy = drop.heightAt(blend) - y;
        bottom = math.max(bottom, dy + .4);
        coords.addAll([drop.x - px, dy, drop.radiusAt(sample)]);
      }
      if (landed != null && !contact) bottom = f!.y.ceil() - y;
      _shade(
        canvas,
        shaders._slag[slot++],
        Rect.fromLTRB(
          c.dx + math.min(-.65, offset.dx - .55) * v.cell,
          c.dy - .81 * v.cell,
          c.dx + math.max(.65, offset.dx + .55) * v.cell,
          c.dy + bottom * v.cell,
        ),
        [
          c.dx,
          c.dy,
          v.cell,
          t,
          amount,
          fall,
          spread,
          offset.dx,
          offset.dy,
          flameScale,
          drain,
          settled,
          ...coords,
          ...immersion,
          ...resting,
          since(f?.submergedAt, .24),
          f?.warmthAt(phase) ?? 1.0,
        ],
      );
    }
  }

  @override
  bool shouldRepaint(FlowPainter old) => true;
}
