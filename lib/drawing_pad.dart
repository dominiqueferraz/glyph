import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';

import 'cavern.dart';
import 'engine.dart' show Spell;
import 'inscription.dart';
import 'recognizer.dart';

const _side = 300.0;

// Input and live painting share one undistorted coordinate system.
Rect _inkSquare(Size size) => Rect.fromCenter(
  center: size.center(Offset.zero),
  width: size.longestSide,
  height: size.longestSide,
);

const heatInk = Color(0xffd55a05);
const flammableInk = Color(0xffc5202b);

/// Finish one stroke on lift. The complete drawing is parsed on confirmation.
class DrawingPad extends StatefulWidget {
  const DrawingPad({
    super.key,
    required this.lines,
    required this.onStroke,
    required this.onRemove,
  });
  final InkLines lines;
  final ValueChanged<InkStroke> onStroke, onRemove;

  @override
  State<DrawingPad> createState() => _DrawingPadState();
}

class _DrawingPadState extends State<DrawingPad> {
  int? pointer;
  InkStroke? candidate;
  double get scale => _side / context.size!.longestSide;

  // Work in the same square as the ink, with a constant finger tolerance.
  // Test the segments as well as their endpoints. Last drawn wins ties.
  InkStroke? nearest(Offset point) {
    final tolerance = 12 * scale;
    var best = tolerance * tolerance;
    InkStroke? result;
    for (final line in widget.lines) {
      if (line.points.isEmpty) continue;
      var start = line.points.first;
      for (final end in line.points) {
        final edge = end - start;
        final d = point - start;
        final t = edge.distanceSquared == 0
            ? 0.0
            : ((d.dx * edge.dx + d.dy * edge.dy) / edge.distanceSquared).clamp(
                0.0,
                1.0,
              );
        final distance = (d - edge * t).distanceSquared;
        if (distance <= best) {
          best = distance;
          result = line;
        }
        start = end;
      }
    }
    return result;
  }

  void remove(InkStroke line) {
    widget.onRemove(line);
    HapticFeedback.selectionClick();
  }

  void hold(LongPressStartDetails details) {
    if (pointer == null || moved) return;
    final line = candidate;
    clear();
    if (line != null && widget.lines.contains(line)) remove(line);
  }

  bool moved = false;
  final ink = <Offset>[];

  void clear() => setState(() {
    pointer = null;
    candidate = null;
    ink.clear();
  });

  Offset position(PointerEvent event) {
    final size = context.size!;
    final p = event.localPosition;
    final point = Offset(p.dx.clamp(0, size.width), p.dy.clamp(0, size.height));
    return (point - _inkSquare(size).topLeft) * scale;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Drawing area',
    value: widget.lines.isEmpty
        ? 'Blank'
        : [
            for (final (index, line) in widget.lines.indexed)
              'Stroke ${index + 1}, ${line.symbol?.name ?? 'unrecognised'}',
          ].join('. '),
    hint: widget.lines.isEmpty ? null : 'Long press a stroke to erase it',
    customSemanticsActions: {
      for (final (index, line) in widget.lines.indexed)
        CustomSemanticsAction(
          label:
              'Erase stroke ${index + 1}, ${line.symbol?.name ?? "unrecognised"}',
        ): () =>
            remove(line),
    },
    liveRegion: true,
    child: GestureDetector(
      excludeFromSemantics: true,
      onLongPressStart: hold,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (event) {
          if (pointer != null) return;
          pointer = event.pointer;
          moved = false;
          final point = position(event);
          candidate = nearest(point);
          setState(() => ink.add(point));
        },
        onPointerMove: (event) {
          if (pointer == event.pointer) {
            final point = position(event);
            if ((point - ink.first).distance > 8 * scale) {
              moved = true;
              candidate = null;
            }
            setState(() => ink.add(point));
          }
        },
        onPointerUp: (event) {
          if (pointer != event.pointer) return;
          ink.add(position(event));
          widget.onStroke(InkStroke(ink));
          clear();
        },
        onPointerCancel: (event) {
          if (pointer == event.pointer) clear();
        },
        child: CustomPaint(
          painter: Handwriting.editor(
            widget.lines,
            live: List.of(ink),
            candidate: candidate,
          ),
        ),
      ),
    ),
  );
}

/// Recognised strokes keep their colours only in the editor and its preview.
class Handwriting extends CustomPainter {
  const Handwriting.editor(this.lines, {this.live, this.candidate})
    : editing = true;
  const Handwriting.slot(this.lines)
    : editing = false,
      candidate = null,
      live = null;

  final InkLines lines;
  final bool editing;
  final InkStroke? candidate;
  final List<Offset>? live;

  Color get color => live == null ? paper : basalt;

  Color strokeColor(InkStroke line) {
    if (!editing) return paper;
    final small = live == null;
    return switch (line.symbol) {
      GlyphStroke.bolt ||
      GlyphStroke.heavy => small ? const Color(0xff7fe6d3) : teal,
      GlyphStroke.push ||
      GlyphStroke.pull ||
      GlyphStroke.pickUp ||
      GlyphStroke.drop ||
      GlyphStroke.wait1 ||
      GlyphStroke.wait2 ||
      GlyphStroke.wait3 ||
      GlyphStroke.give ||
      GlyphStroke.take ||
      GlyphStroke.transfer => small ? amber : heatInk,
      GlyphStroke.flammable => small ? const Color(0xffff6868) : flammableInk,
      GlyphStroke.hot ||
      GlyphStroke.meltable ||
      GlyphStroke.liquid => small ? const Color(0xff7fe6d3) : teal,
      GlyphStroke.upLeft ||
      GlyphStroke.upRight ||
      GlyphStroke.downLeft ||
      GlyphStroke.downRight ||
      GlyphStroke.up ||
      GlyphStroke.down ||
      GlyphStroke.left ||
      GlyphStroke.right ||
      GlyphStroke.nearby ||
      GlyphStroke.ahead ||
      GlyphStroke.bracket =>
        small ? const Color(0xffb7bcff) : const Color(0xff5356ac),
      null => color,
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final square = _inkSquare(size);
    Offset Function(Offset) mapPoint = (point) => point;
    final double width;
    if (live != null) {
      canvas.translate(square.left, square.top);
      canvas.scale(square.width / _side);
      width = 5.0 * size.shortestSide / square.width;
    } else {
      // Fit the whole drawing on both axes before stroking, so the pen and
      // clearance stay round even for narrow or off-centre handwriting.
      Rect? bounds;
      for (final line in lines) {
        for (final point in line.points) {
          final dot = Rect.fromPoints(point, point);
          bounds = bounds?.expandToInclude(dot) ?? dot;
        }
      }
      if (bounds == null) return;
      width = 1.9;
      final available = size.shortestSide - 2.2;
      if (available <= 0) return;
      final centre = bounds.center;
      final sx = bounds.width == 0 ? 0.0 : available / bounds.width;
      final sy = bounds.height == 0 ? 0.0 : available / bounds.height;
      final target = size.center(Offset.zero);
      mapPoint = (p) => target + (p - centre).scale(sx, sy);
    }
    List<Offset> mapped(List<Offset> points) =>
        live != null ? points : points.map(mapPoint).toList();
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void draw(List<Offset> points, Color ink) {
      if (points.isEmpty) return;
      final path = Path()..addPolygon(mapped(points), false);
      pen
        ..color = ink
        ..strokeWidth = width;
      canvas.drawPath(path, pen);
      if (points.every((p) => p == points.first)) {
        canvas.drawCircle(
          mapPoint(points.first),
          width / 2,
          Paint()..color = ink,
        );
      }
    }

    if (candidate case final selected?) {
      final cue = Paint()
        ..color = amber.withValues(alpha: .38)
        ..strokeWidth = width + 11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(Path()..addPolygon(selected.points, false), cue);
    }
    // Separate settled ink without moving the samples used for recognition
    // and erasing. Clear only our ink layer so the guide and paper survive.
    final joined =
        lines.wetFuelSigns &&
            !lines.any((l) => l.symbol == GlyphStroke.transfer)
        ? lines.joinSegment
        : null;
    final pair = joined == null
        ? const <InkStroke>[]
        : lines.materialSigns.toList();
    final separate = lines.length > (joined == null ? 1 : 2);
    if (separate) {
      canvas.saveLayer(
        (live == null
                ? Offset.zero & size
                : const Rect.fromLTWH(0, 0, _side, _side))
            .inflate(width),
        Paint(),
      );
    }
    final gap = live == null ? width : width * 1.4;
    final clearance = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = width + 2 * gap
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void clearAround(InkStroke line) {
      if (line.points.isNotEmpty) {
        canvas.drawPath(
          Path()..addPolygon(mapped(line.points), false),
          clearance,
        );
      }
    }

    for (final line in lines) {
      if (pair.contains(line)) continue;
      if (separate) clearAround(line);
      draw(line.points, strokeColor(line));
    }
    if (joined != null) {
      final a = mapPoint(joined.$1), b = mapPoint(joined.$2);
      final centre = (a + b) / 2;
      if (separate) {
        for (final line in pair) {
          clearAround(line);
        }
        canvas.drawLine(a, b, clearance);
        canvas.drawCircle(
          centre,
          width * .86 + gap,
          Paint()..blendMode = BlendMode.clear,
        );
      }
      for (final line in pair) {
        draw(line.points, strokeColor(line));
      }
      final join = editing ? (live == null ? amber : teal) : paper;
      canvas.drawLine(
        a,
        b,
        pen
          ..color = join
          ..strokeWidth = width,
      );
      canvas.drawCircle(centre, width * .86, Paint()..color = join);
    }
    if (separate) canvas.restore();
    if (live != null && candidate == null) draw(live!, color);
  }

  @override
  bool shouldRepaint(Handwriting old) =>
      lines != old.lines ||
      editing != old.editing ||
      candidate != old.candidate ||
      live != old.live;
}

/// Trace the same paths as the recognizer. The guide never adds ink.
class StrokeGuide extends StatelessWidget {
  const StrokeGuide(this.example, this.lines, {super.key});
  final Composition example;
  final InkLines lines;

  @override
  Widget build(BuildContext context) {
    final remaining = [
      example.action!.stroke,
      if (example.reach case final reach?) reach.stroke,
    ]..removeWhere((sign) => lines.any((line) => line.symbol == sign));
    if (remaining.isEmpty) return const SizedBox.shrink();
    return TweenAnimationBuilder<double>(
      key: ValueKey(remaining.first),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1500),
      builder: (_, t, _) =>
          CustomPaint(painter: _Trace(remaining, example.reach != null, t)),
    );
  }
}

class _Trace extends CustomPainter {
  const _Trace(this.signs, this.hasArrow, this.progress);
  final List<GlyphStroke> signs;
  final bool hasArrow;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final sign in signs) {
      final arrow = Spell.reaches.any((reach) => reach.stroke == sign);
      final path = strokePath(sign);
      final bounds = path.getBounds();
      final scale =
          size.shortestSide *
          (arrow
              ? .25
              : hasArrow
              ? .46
              : .60) /
          bounds.longestSide;
      final center = Offset(
        size.width / 2,
        size.height *
            (arrow
                ? .21
                : hasArrow
                ? .64
                : .5),
      );
      final color = arrow ? basalt : heatInk;
      final pen = Paint()
        ..strokeWidth = 4 / scale
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: .29);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(scale);
      canvas.translate(-bounds.center.dx, -bounds.center.dy);
      canvas.drawPath(path, pen);
      final metric = path.computeMetrics().first;
      final start = metric.getTangentForOffset(0)!.position;
      if (sign == signs.first && progress < 1) {
        final distance = metric.length * progress;
        canvas.drawPath(
          metric.extractPath(0, distance),
          pen..color = color.withValues(alpha: .6),
        );
        canvas.drawCircle(
          metric.getTangentForOffset(distance)!.position,
          11 / scale,
          Paint()..color = color.withValues(alpha: .35),
        );
      }
      canvas.drawCircle(start, 5 / scale, Paint()..color = color);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Trace old) =>
      old.progress != progress ||
      old.signs != signs ||
      old.hasArrow != hasArrow;
}
