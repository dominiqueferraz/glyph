import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';

import 'cavern.dart';
import 'inscription.dart';
import 'recognizer.dart';

const _side = 300.0;

// Centre the rectangular pad in the square used for saved glyphs. Input and
// painting use the same scale on both axes so circles stay round in the slot.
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

/// The editor shows every stroke reading. Only a transfer colours a saved slot.
class Handwriting extends CustomPainter {
  const Handwriting.editor(this.lines, {this.live, this.candidate})
    : editing = true,
      highlight = 0;
  const Handwriting.slot(this.lines, this.highlight)
    : editing = false,
      candidate = null,
      live = null;

  final InkLines lines;
  final bool editing;
  final InkStroke? candidate;
  final List<Offset>? live;
  final double highlight;

  Color get color => live == null ? paper : basalt;

  Color strokeColor(InkStroke line) {
    final small = live == null;
    final accent = switch (line.symbol) {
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
    return editing ? accent : Color.lerp(color, accent, highlight)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final square = _inkSquare(size);
    final scale = square.width / _side;
    canvas.translate(square.left, square.top);
    canvas.scale(scale);
    final width = live == null
        ? 1.9 / scale
        : 5.0 * size.shortestSide / square.width;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void draw(List<Offset> points, Color ink, double emphasis) {
      if (points.isEmpty) return;
      final path = Path()..addPolygon(points, false);
      pen
        ..color = ink
        ..strokeWidth = width * (1 + .14 * emphasis);
      canvas.drawPath(path, pen);
      if (points.every((p) => p == points.first)) {
        canvas.drawCircle(points.first, width / 2, Paint()..color = ink);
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
    for (final line in lines) {
      draw(line.points, strokeColor(line), line.symbol == null ? 0 : highlight);
    }
    if (live != null && candidate == null) draw(live!, color, 0);
  }

  @override
  bool shouldRepaint(Handwriting old) =>
      lines != old.lines ||
      editing != old.editing ||
      candidate != old.candidate ||
      live != old.live ||
      highlight != old.highlight;
}
