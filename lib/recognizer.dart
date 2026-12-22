import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/rendering.dart' show Matrix4;

/// Symbols in the drawing vocabulary. No room or slot supplies a hint.
enum GlyphStroke {
  give,
  take,
  transfer,
  hot,
  flammable,
  ahead,
  nearby,
  up,
  upRight,
  right,
  downRight,
  down,
  downLeft,
  left,
  upLeft,
  bracket,
  liquid,
  meltable,
  push,
  pull,
  pickUp,
  drop,
  heavy,
  wait1,
  wait2,
  wait3,
  bolt,
  loose,
  charged,
  chargeable,
  pressurized,
  refillable,
  wet,
  bind,
}

// Use the same paths for the assembly palette and the templates.
Path strokePath(GlyphStroke stroke) => switch (stroke) {
  GlyphStroke.bind =>
    Path()
      ..moveTo(20, 16)
      ..lineTo(6, 16)
      ..lineTo(6, 48)
      ..lineTo(20, 48)
      ..lineTo(44, 16)
      ..lineTo(58, 16)
      ..lineTo(58, 48)
      ..lineTo(44, 48),
  GlyphStroke.push =>
    Path()
      ..moveTo(12, 6)
      ..lineTo(52, 32)
      ..lineTo(12, 58),
  GlyphStroke.pull =>
    Path()
      ..moveTo(52, 6)
      ..lineTo(12, 32)
      ..lineTo(52, 58),
  GlyphStroke.pickUp =>
    Path()
      ..moveTo(6, 8)
      ..lineTo(6, 55)
      ..lineTo(58, 55)
      ..lineTo(58, 8),
  GlyphStroke.drop =>
    Path()
      ..moveTo(8, 8)
      ..lineTo(56, 8)
      ..lineTo(8, 56)
      ..lineTo(56, 56),
  GlyphStroke.bolt =>
    Path()
      ..moveTo(46, 3)
      ..lineTo(14, 35)
      ..lineTo(50, 29)
      ..lineTo(18, 61),
  GlyphStroke.loose =>
    Path()
      ..moveTo(55, 12)
      ..quadraticBezierTo(47, 5, 32, 5)
      ..cubicTo(16, 5, 5, 16, 5, 32)
      ..cubicTo(5, 48, 16, 59, 32, 59)
      ..quadraticBezierTo(47, 59, 55, 52),
  GlyphStroke.charged =>
    Path()
      ..moveTo(5, 56)
      ..lineTo(5, 8)
      ..lineTo(59, 56)
      ..lineTo(59, 8),
  GlyphStroke.chargeable =>
    Path()
      ..moveTo(5, 8)
      ..lineTo(5, 56)
      ..lineTo(59, 8)
      ..lineTo(59, 56),
  GlyphStroke.pressurized =>
    Path()
      ..moveTo(6, 58)
      ..lineTo(6, 32)
      ..lineTo(58, 32)
      ..lineTo(58, 6),
  GlyphStroke.refillable =>
    Path()
      ..moveTo(6, 6)
      ..lineTo(6, 32)
      ..lineTo(58, 32)
      ..lineTo(58, 58),
  GlyphStroke.heavy => Path()..addRect(const Rect.fromLTWH(6, 6, 52, 52)),
  GlyphStroke.wait1 =>
    Path()
      ..moveTo(12, 5)
      ..lineTo(12, 55)
      ..lineTo(52, 55),
  GlyphStroke.wait2 =>
    Path()
      ..moveTo(7, 6)
      ..lineTo(7, 54)
      ..lineTo(32, 54)
      ..lineTo(32, 6)
      ..lineTo(57, 6),
  GlyphStroke.wait3 =>
    Path()
      ..moveTo(5, 6)
      ..lineTo(5, 54)
      ..lineTo(23, 54)
      ..lineTo(23, 6)
      ..lineTo(41, 6)
      ..lineTo(41, 54)
      ..lineTo(59, 54),
  GlyphStroke.give =>
    Path()
      ..moveTo(32, 33)
      ..cubicTo(32, 31, 36, 30.5, 36, 28)
      ..cubicTo(36, 24, 28, 22, 28, 18)
      ..cubicTo(28, 15.5, 32, 15, 32, 13),
  GlyphStroke.take =>
    Path()
      ..moveTo(22, 16)
      ..lineTo(32, 30)
      ..lineTo(42, 16),
  GlyphStroke.transfer =>
    Path()
      ..moveTo(21, 23)
      ..cubicTo(23, 20, 24, 18, 26.5, 18)
      ..cubicTo(30, 18, 34, 28, 37.5, 28)
      ..cubicTo(40, 28, 41, 26, 43, 23),
  GlyphStroke.hot =>
    Path()
      ..moveTo(32, 11)
      ..lineTo(51, 44)
      ..lineTo(13, 44)
      ..close(),
  GlyphStroke.flammable =>
    Path()
      ..moveTo(15.5, 48)
      ..lineTo(21, 39)
      ..lineTo(26.5, 48)
      ..lineTo(32, 39)
      ..lineTo(37.5, 48)
      ..lineTo(43, 39)
      ..lineTo(48.5, 48),
  GlyphStroke.bracket =>
    Path()
      ..moveTo(4, 52)
      ..lineTo(4, 5)
      ..lineTo(60, 5)
      ..lineTo(60, 52),
  GlyphStroke.liquid =>
    Path()
      ..moveTo(32, 14)
      ..cubicTo(28, 23, 16, 29, 16, 40)
      ..arcTo(const Rect.fromLTWH(16, 24, 32, 32), math.pi, -math.pi, false)
      ..cubicTo(48, 30, 36, 23, 32, 14)
      ..close(),
  GlyphStroke.wet =>
    Path()
      ..moveTo(32, 32)
      ..cubicTo(23, 26, 16, 22, 16, 16)
      ..quadraticBezierTo(16, 5, 32, 5)
      ..quadraticBezierTo(48, 5, 48, 16)
      ..cubicTo(48, 22, 41, 26, 32, 32)
      ..cubicTo(23, 38, 14, 42, 14, 48)
      ..quadraticBezierTo(14, 59, 32, 59)
      ..quadraticBezierTo(50, 59, 50, 48)
      ..cubicTo(50, 42, 41, 38, 32, 32)
      ..close(),
  GlyphStroke.meltable =>
    Path()
      ..moveTo(32, 14)
      ..lineTo(53, 35)
      ..lineTo(32, 56)
      ..lineTo(11, 35)
      ..close(),
  GlyphStroke.up => _arrow(0),
  GlyphStroke.upRight => _arrow(1),
  GlyphStroke.right => _arrow(2),
  GlyphStroke.downRight => _arrow(3),
  GlyphStroke.down => _arrow(4),
  GlyphStroke.downLeft => _arrow(5),
  GlyphStroke.left => _arrow(6),
  GlyphStroke.upLeft => _arrow(7),
  GlyphStroke.ahead =>
    Path()..addArc(const Rect.fromLTWH(3, 5, 58, 58), math.pi, math.pi),
  GlyphStroke.nearby => Path()..addOval(const Rect.fromLTWH(2, 2, 60, 60)),
};

// One continuous arrow. Trace the shaft, then both wings via the tip.
Path _arrow(int eighths) {
  final path = Path()
    ..moveTo(0, 23)
    ..lineTo(0, -23)
    ..lineTo(-16, -7)
    ..lineTo(0, -23)
    ..lineTo(16, -7);
  return path
      .transform(Matrix4.rotationZ(eighths * math.pi / 4).storage)
      .shift(const Offset(32, 32));
}

const _steps = 32;

// Scale each axis independently, then walk equal distances along the ink.
// A pause, a fast corner or a change of drawing size should not change a mark.
List<Offset> _sample(Path path) {
  final bounds = path.getBounds();
  final unit = path
      .shift(-bounds.topLeft)
      .transform(
        Matrix4.diagonal3Values(
          100 / bounds.width,
          100 / bounds.height,
          1,
        ).storage,
      );
  final curve = unit.computeMetrics().first;
  return [
    for (var i = 0; i <= _steps; i++)
      curve.getTangentForOffset(curve.length * i / _steps)!.position / 100,
  ];
}

final _templates = {
  for (final stroke in GlyphStroke.values) stroke: _sample(strokePath(stroke)),
};

// A handwritten C can stop at the poles or curl farther around the right.
// Keep these open arcs in the same competition as Pull and the other signs.
final _looseArcs = [
  for (final sweep in [math.pi, 14 * math.pi / 9])
    _sample(
      Path()..addArc(
        const Rect.fromLTWH(0, 0, 100, 100),
        math.pi + sweep / 2,
        -sweep,
      ),
    ),
];

// A bump adds travel without changing the intended shape. Try a symmetric
// three-point average on the recognition copy only, keeping both ends fixed.
List<Offset> _steady(List<Offset> ink) {
  // Allow more than four segments per slope of a three-peak sign before
  // smoothing. Ignore stationary samples from pauses and the final lift.
  const minSamples = 26;
  if (ink.length < minSamples) return ink;
  final points = [
    ink.first,
    for (var i = 1; i < ink.length; i++)
      if (ink[i] != ink[i - 1]) ink[i],
  ];
  if (points.length < minSamples) return ink;

  const maxShift = 6.0; // 2% of the drawing pad's 300-unit reference square.
  final filtered = [points.first];
  var length = 0.0;
  var filteredLength = 0.0;
  for (var i = 1; i < points.length; i++) {
    final p = points[i];
    var next = p;
    if (i + 1 < points.length) {
      final average = (points[i - 1] + p * 2 + points[i + 1]) / 4;
      if ((average - p).distanceSquared <= maxShift * maxShift) next = average;
    }
    length += (p - points[i - 1]).distance;
    filteredLength += (next - filtered.last).distance;
    filtered.add(next);
  }
  // Leave clean contours alone. Even slight rounding can turn a diamond
  // into a circle or flatten the peaks of a compact sign.
  return filteredLength < length * .9 ? filtered : ink;
}

// Undo tilt before stretching the axes. Once stretched, even a slightly
// tilted square looks round and the corners of a V move off its template.
GlyphStroke? _tiltedMatch(Path path, bool closed) {
  const loops = [
    GlyphStroke.nearby,
    GlyphStroke.hot,
    GlyphStroke.liquid,
    GlyphStroke.wet,
    GlyphStroke.heavy,
    GlyphStroke.meltable,
  ];
  final candidates = closed
      ? loops
      : [
          GlyphStroke.take,
          GlyphStroke.bracket,
          GlyphStroke.give,
          GlyphStroke.transfer,
          for (final s in GlyphStroke.values.skip(GlyphStroke.push.index))
            if (s != GlyphStroke.heavy && s != GlyphStroke.wet) s,
        ];
  final scores = <GlyphStroke, double>{};
  for (var degrees = -30; degrees <= 30; degrees += 5) {
    final level = path.transform(
      Matrix4.rotationZ(degrees * math.pi / 180).storage,
    );
    final box = level.getBounds();
    final aspect = box.size.aspectRatio;
    if (box.shortestSide < 4 || aspect < .32 || aspect > 3.5) continue;
    final ink = _sample(level);
    final back = ink.reversed.toList();
    for (final s in candidates) {
      // A square and a diamond are only 45 degrees apart.
      if ((s == GlyphStroke.heavy || s == GlyphStroke.meltable) &&
          degrees.abs() > 20) {
        continue;
      }
      if (s == GlyphStroke.give && aspect > .8 ||
          s == GlyphStroke.transfer && aspect < 1.25) {
        continue;
      }
      if (s.index >= GlyphStroke.push.index && (aspect < .42 || aspect > 2.1)) {
        continue;
      }
      final error = closed
          ? _loopError(ink, s, slack: 2)
          : math.min(_error(ink, s), _error(back, s));
      // Prefer the smaller correction when two orientations fit equally well.
      final score = error + degrees.abs() * .0005;
      scores[s] = math.min(scores[s] ?? double.infinity, score);
    }
  }
  if (scores.isEmpty) return null;
  final ranked = scores.keys.toList()
    ..sort((a, b) => scores[a]!.compareTo(scores[b]!));
  final best = scores[ranked.first]!;
  if (best > (closed ? _loopTolerance : .075)) return null;
  if (ranked.length > 1 &&
      scores[ranked[1]]! - best < (closed ? _loopMargin : .01)) {
    return null;
  }
  return ranked.first;
}

List<Offset> _rotate(List<Offset> points, double angle) {
  final x = math.cos(angle), y = math.sin(angle);
  return [
    for (final p in points) Offset(x * p.dx - y * p.dy, y * p.dx + x * p.dy),
  ];
}

/// Reject uncertain shapes instead of guessing based on the missing layer.
GlyphStroke? recognizeStroke(List<Offset> points) {
  if (points.length < 3) return null;
  points = _steady(points);
  final path = Path()..addPolygon(points, false);
  final box = path.getBounds();
  // Apply the same noise floor to compact, carefully drawn signs in either
  // orientation. A shallow arch or a row of peaks can be only a few units high.
  if (box.longestSide < 14 || box.shortestSide < 4) return null;
  final aspect = box.size.aspectRatio;
  final gap = points.last - points.first;
  final separation = Offset(gap.dx / box.width, gap.dy / box.height);
  final tilted = _tiltedMatch(path, separation.distance < .52);
  if (tilted != null) return tilted;
  if (aspect >= .42 && aspect <= 2.1) {
    final sample = _sample(path), back = sample.reversed.toList();
    var best = .098;
    GlyphStroke? result;
    for (final s in GlyphStroke.values.skip(GlyphStroke.push.index)) {
      if (s == GlyphStroke.wet) continue;
      final error = math.min(_error(sample, s), _error(back, s));
      if (error < best) {
        best = error;
        result = s;
      }
    }
    if (result != null) return result;
  }
  if (points.length >= 5) {
    final forward = _arrowAxis(points);
    final reverse = _arrowAxis(points.reversed.toList());
    if (forward != null && reverse != null) return null;
    final axis = forward ?? reverse;
    if (axis != null) return _arrowDirection(axis);
  }
  if (separation.distance < .52) {
    if (aspect < .35 || aspect > 1.8) return null;
    final ink = _sample(path);
    final loop = _matchLoop(ink) ?? _crossedTriangle(ink);
    // A drop drawn around a slim wave can be taller than the other loops.
    return aspect >= .55 ||
            loop == GlyphStroke.liquid ||
            loop == GlyphStroke.wet
        ? loop
        : null;
  }
  // A leaning wave still needs a clear axis. A diagonal cannot choose
  // between Give and Transfer merely by being a pixel taller than wide.
  const maxLean = .8;
  if (separation.dy.abs() > .72 && gap.dx.abs() < gap.dy.abs() * maxLean) {
    if (aspect < .055 || aspect > 1.1) return null;
    return _heatWave(points, box.width) ? GlyphStroke.give : null;
  }
  if (aspect < .55 || aspect > 14) return null;
  final ink = _sample(path);
  final line = gap.dx > 0 ? ink : ink.reversed.toList();
  if (line.first.dx > .2 || line.last.dx < .8) return null;

  final arch = _error(line, GlyphStroke.ahead);
  final bracket = _error(line, GlyphStroke.bracket);
  final nearReach = math.min(arch, bracket) <= .13;
  if (nearReach && (arch - bracket).abs() < .025) return null;

  // Uneven peaks can also trace a wave. Check all candidates before
  // choosing so that the order of the checks never breaks a tie.
  var peaks = aspect >= 1.25 ? _peaks(points, box) : null;
  if (peaks == null &&
      points.length >= 6 &&
      gap.dy.abs() < gap.dx.abs() * maxLean) {
    for (final degrees in [-10, 10, -20, 20, -30, 30]) {
      final rotated = _rotate(points, degrees * math.pi / 180);
      final bounds = (Path()..addPolygon(rotated, false)).getBounds();
      if (bounds.height < 4 || bounds.size.aspectRatio < 1.25) continue;
      peaks = _peaks(rotated, bounds);
      if (peaks != null) break;
    }
  }
  final matches = [
    if (peaks != null) GlyphStroke.flammable,
    if (aspect <= 3.8 && _error(line, GlyphStroke.take) < .125)
      GlyphStroke.take,
    if (peaks != _Peaks.flatFinish &&
        aspect >= .9 &&
        gap.dy.abs() < gap.dx.abs() * maxLean &&
        _heatWave(points.map((p) => Offset(p.dy, p.dx)), box.height))
      GlyphStroke.transfer,
    if (nearReach) arch < bracket ? GlyphStroke.ahead : GlyphStroke.bracket,
  ];
  if (matches.isNotEmpty) return matches.length == 1 ? matches.single : null;

  // Level the feet of an arch after ruling out competing readings.
  final baseline = gap.dx > 0 ? gap : -gap;
  if (baseline.direction.abs() > math.pi / 6 + 1e-8 || baseline.dy == 0) {
    return null;
  }
  final level = path.transform(Matrix4.rotationZ(-baseline.direction).storage);
  final bounds = level.getBounds();
  if (bounds.height < 4 || bounds.size.aspectRatio > 14) return null;
  final aligned = _sample(level);
  final upright = gap.dx > 0 ? aligned : aligned.reversed.toList();
  final error = _error(upright, GlyphStroke.ahead);
  return error <= .13 && _error(upright, GlyphStroke.bracket) - error >= .025
      ? GlyphStroke.ahead
      : null;
}

GlyphStroke? _arrowDirection(Offset axis) {
  // Accept up to 21° from a compass point, leaving 3° around each tie.
  final heading = axis.direction * 4 / math.pi;
  if ((heading - heading.round()).abs() > 21 / 45 + 1e-9) return null;
  const compass = [
    GlyphStroke.right,
    GlyphStroke.downRight,
    GlyphStroke.down,
    GlyphStroke.downLeft,
    GlyphStroke.left,
    GlyphStroke.upLeft,
    GlyphStroke.up,
    GlyphStroke.upRight,
  ];
  return compass[heading.round() % 8];
}

// Project the stroke onto its shaft. Two wings must turn back from the
// same tip on opposite sides. Either wing can be drawn first.
Offset? _arrowAxis(List<Offset> points) {
  final tail = points.first;
  var tip = 0;
  for (var i = 1; i < points.length; i++) {
    if ((points[i] - tail).distanceSquared >
        (points[tip] - tail).distanceSquared) {
      tip = i;
    }
  }
  // The return to the tip can overshoot the initial turn.
  final farthest = points[tip] - tail;
  for (var i = 1; i < tip; i++) {
    if ((points[i + 1] - tail).distanceSquared <
            (points[i] - tail).distanceSquared &&
        (points[i] - points[tip]).distanceSquared <
            .045 * farthest.distanceSquared) {
      tip = i;
      break;
    }
  }
  if (tip == 0 || tip > points.length - 4) return null;
  final axis = points[tip] - tail;
  final length = axis.distanceSquared;
  var wing = 0;
  var wingBase = 1.0;
  var returned = false;
  Offset? secondWing;
  for (final (i, point) in points.indexed) {
    final v = point - tail;
    final along = (axis.dx * v.dx + axis.dy * v.dy) / length;
    final across = (axis.dx * v.dy - axis.dy * v.dx) / length;
    if (i < tip) {
      if (across.abs() > .20) return null;
      continue;
    }
    if (along < .28 || across.abs() > .75) return null;

    // A rounded return can miss the tip. Require actual travel back
    // towards it so a straight line across the shaft isn't two wings.
    if (wing != 0 &&
        !returned &&
        along > wingBase + .06 &&
        (v - axis).distanceSquared < .09 * length) {
      returned = true;
    }
    if (across.abs() < .115 || along > .9) continue;
    if (wing == 0) wing = across.sign.toInt();
    if (!returned && across.sign == wing) wingBase = math.min(wingBase, along);
    if (returned && across.sign == -wing) secondWing = point;
  }
  // Allow a short curl at lift-off without losing the last wing.
  if (secondWing == null ||
      (points.last - secondWing).distanceSquared > .016 * length) {
    return null;
  }
  return axis;
}

// Read along y (swap axes for Transfer). Counting bends relative to the
// line joining the ends allows either direction, lean and uneven spacing.
// Ignore tremor near the axis and reject retracing or a zigzag across the ends.
bool _heatWave(Iterable<Offset> points, double width) {
  final start = points.first;
  final span = points.last - start;
  final threshold = math.max(1.5, width * .16);
  var progress = 0.0;
  var side = 0;
  var bends = 0;
  for (final p in points) {
    final t = (p.dy - start.dy) / span.dy;
    if (t < progress - .15) return false;
    progress = math.max(progress, t);
    final dx = p.dx - (start.dx + t * span.dx);
    if (dx.abs() < threshold) continue;
    if ((t < .06 || t > .94) && dx.abs() > width * .55) return false;
    final next = dx > 0 ? 1 : -1;
    if (next != side) {
      side = next;
      bends++;
    }
  }
  return bends >= 2 && bends <= 4;
}

double _error(List<Offset> ink, GlyphStroke stroke) {
  var best = _distance(ink, _templates[stroke]!);
  if (stroke == GlyphStroke.loose) {
    for (final arc in _looseArcs) {
      best = math.min(best, _distance(ink, arc));
    }
  }
  return best;
}

double _distance(List<Offset> ink, List<Offset> template) {
  var error = 0.0;
  for (var i = 0; i < ink.length; i++) {
    error += (ink[i] - template[i]).distanceSquared;
  }
  return math.sqrt(error / ink.length);
}

enum _Peaks { full, flatFinish }

// Measure each slope from its own turning point. A shallow valley can sit
// above the midpoint of the whole stroke. Use the stroke's corners because even
// spacing can skip a narrow peak. Always walk from left to right.
_Peaks? _peaks(List<Offset> points, Rect box) {
  final line = points.first.dx < points.last.dx ? points : points.reversed;
  if (line.first.dy < box.center.dy) return null;
  final threshold = box.height * .23;
  var turns = 0;
  double? crestStart;
  var extreme = line.first.dy;
  var right = line.first.dx;
  for (final p in line) {
    if (p.dx < right - box.width * .10) return null;
    right = math.max(right, p.dx);
    final rising = turns.isEven;
    if (rising ? p.dy > extreme : p.dy < extreme) {
      extreme = p.dy;
    } else if ((p.dy - extreme).abs() >= threshold) {
      turns++;
      extreme = p.dy;
    }
    if (turns == 5 && p.dy <= box.top + box.height * .3) {
      crestStart ??= p.dx;
    }
  }
  if (turns == 6 && line.last.dy >= box.center.dy) return _Peaks.full;
  // A long, nearly level third crest can end before the last downstroke.
  // The raised endpoint tilts the wave baseline through the first two peaks.
  if (turns == 5 &&
      crestStart != null &&
      line.last.dx - crestStart >= box.width * .15 &&
      line.last.dy - extreme <= box.height * .15) {
    return _Peaks.flatFinish;
  }
  return null;
}

const _loopTolerance = .09;
const _loopMargin = .015;

// Compare the ink as drawn. Adding a closing segment turns a small overlap
// into a backtrack and shifts every corner. Instead, walk a little less or
// more than one turn of the template, from any start and in either direction.
double _loopError(
  List<Offset> ink,
  GlyphStroke stroke, {
  int turns = 1,
  int slack = 5,
}) {
  final template = _templates[stroke]!;
  // Stop comparing as soon as this alignment cannot win or tie.
  const limit = _loopTolerance + _loopMargin;
  var best = limit * limit * ink.length;
  for (var start = 0; start < _steps; start++) {
    for (final direction in [1, -1]) {
      for (var extra = -slack; extra <= slack; extra++) {
        final span = direction * (_steps * turns + extra);
        var error = 0.0;
        for (var i = 0; i <= _steps; i++) {
          final index = (start + span * i / _steps) % _steps;
          final j = index.floor();
          final point = Offset.lerp(template[j], template[j + 1], index - j)!;
          error += (ink[i] - point).distanceSquared;
          if (error >= best) break;
        }
        best = math.min(best, error);
      }
    }
  }
  return math.sqrt(best / ink.length);
}

// A short hook past a corner stretches the bounding box. Only retry a
// triangle when the two ends actually cross within a tenth of the outline.
GlyphStroke? _crossedTriangle(List<Offset> ink) {
  double cross(Offset a, Offset b) => a.dx * b.dy - a.dy * b.dx;
  for (var i = 0; i < 3; i++) {
    final a = ink[i], u = ink[i + 1] - a;
    for (var j = _steps; j > _steps - 3; j--) {
      final b = ink[j], v = ink[j - 1] - b;
      final det = cross(u, v);
      if (det == 0) continue;
      final t = cross(b - a, v) / det, s = cross(b - a, u) / det;
      if (t < 0 || t > 1 || s < 0 || s > 1) continue;
      final corner = a + u * t;
      final outline = Path()
        ..addPolygon([corner, ...ink.sublist(i + 1, j), corner], false);
      if (outline.getBounds().isEmpty) return null;
      return _matchLoop(_sample(outline)) == GlyphStroke.hot
          ? GlyphStroke.hot
          : null;
    }
  }
  return null;
}

GlyphStroke? _matchLoop(List<Offset> ink) {
  final scores = {
    GlyphStroke.nearby: math.min(
      _loopError(ink, GlyphStroke.nearby),
      _loopError(ink, GlyphStroke.nearby, turns: 2),
    ),
    GlyphStroke.liquid: _loopError(ink, GlyphStroke.liquid),
    GlyphStroke.wet: _loopError(ink, GlyphStroke.wet),
    GlyphStroke.hot: _loopError(ink, GlyphStroke.hot),
    GlyphStroke.meltable: _loopError(ink, GlyphStroke.meltable),
  };
  final ranked = scores.keys.toList()
    ..sort((a, b) => scores[a]!.compareTo(scores[b]!));
  final best = scores[ranked.first]!;
  if (best > _loopTolerance || scores[ranked[1]]! - best < _loopMargin) {
    return null;
  }
  return ranked.first;
}
