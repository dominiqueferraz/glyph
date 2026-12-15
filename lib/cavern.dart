import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

const displayFont = 'Alegreya';
const paper = Color(0xfffdf1df);
const basalt = Color(0xff1f1a19);
const amber = Color(0xffffa11b);
const teal = Color(0xff147276);
const pipArt = 'concepts/sprites/png/wisp.png';

// Follow the adjoining fibres, retaining a separate knot in each cell.
// Cut the two arms of a bend from the same full-sized sprite.
Widget ropeCell(
  List<String> grid,
  int x,
  int y,
  Widget sprite, {
  bool Function(int, int)? connected,
}) {
  bool fibre(int x, int y) =>
      y >= 0 &&
      y < grid.length &&
      x >= 0 &&
      x < grid[y].length &&
      'RMDB'.contains(grid[y][x]) &&
      (connected?.call(x, y) ?? true);
  final left = fibre(x - 1, y), right = fibre(x + 1, y);
  if (!left && !right) return sprite;
  final horizontal = RotatedBox(quarterTurns: 1, child: sprite);
  final up = fibre(x, y - 1) || (y > 0 && grid[y - 1][x] == '#'),
      down = fibre(x, y + 1);
  if (!up && !down) return horizontal;
  Widget arm(Widget image, Alignment alignment, double width, double height) =>
      Align(
        alignment: alignment,
        child: ClipRect(
          child: Align(
            alignment: alignment,
            widthFactor: width,
            heightFactor: height,
            child: image,
          ),
        ),
      );
  return Stack(
    fit: StackFit.expand,
    children: [
      arm(
        horizontal,
        left ? Alignment.centerLeft : Alignment.centerRight,
        left && right ? 1 : .5,
        1,
      ),
      arm(
        sprite,
        up ? Alignment.topCenter : Alignment.bottomCenter,
        1,
        up && down ? 1 : .7,
      ),
    ],
  );
}

// Match the unsigned 32-bit generator in concepts/walls/walls.mjs.
class WallDice {
  WallDice(this.state);
  int state;
  int next(int count) {
    state = (state + 0x6d2b79f5).toUnsigned(32);
    var z = ((state ^ (state >>> 15)) * (state | 1)).toUnsigned(32);
    z = (z ^ (z + ((z ^ (z >>> 7)) * (z | 61)))).toUnsigned(32);
    return ((z ^ (z >>> 14)) * count) >>> 32;
  }
}

typedef _Edge = ({int dx, int dy, bool locked});
typedef _Corner = ({Offset point, double radius, int bevel});

/// Seeded cutout in the study's 144-unit cell coordinates. Only decoration
/// consumes random numbers. Movement and heat use the authored cells.
class Cavern {
  Cavern(this.grid, this.seed) {
    // Rooms share paper textures. Mix in the layout so they can have
    // different silhouettes, even when their entrance spans match.
    final shape = grid
        .join('/')
        .codeUnits
        .fold<int>(seed, (hash, unit) => (hash * 31 + unit).toUnsigned(32));
    final dice = WallDice(shape);
    final facetsDice = WallDice(shape ^ 0x539);
    final skyline = WallDice(shape ^ 0x49ac);
    final seams = WallDice(shape ^ 0xbead);
    final depth = 20 + dice.next(22);
    final rounding = 16.0 + dice.next(27);
    final detail = 1 + dice.next(4);
    final basins = grid.last.contains('W');
    final edges = <(int, int), _Edge>{};
    bool open(int x, int y) =>
        y >= 0 &&
        y < grid.length &&
        x >= 0 &&
        x < grid[y].length &&
        grid[y][x] != '#';
    final ox = 470.0 - 72 * grid.first.length;
    // The middle shaft opens onto the skyline. Additional shafts end
    // in daylight arches cut into the hillside, keeping every divider
    // connected to the surrounding rock above the playable cells.
    final mouths = RegExp(r'[^#]+').allMatches(grid.first).toList();
    final sky = mouths[mouths.length ~/ 2];
    final mouth = sky.start, end = sky.end;
    for (final span in mouths) {
      final centre = ox + 72 * (span.start + span.end);
      final light = Offset(centre, span == sky ? 180 : 308);
      for (var col = span.start; col < span.end; col++) {
        _lights[col] = light;
      }
    }
    sunlight = _lights[mouth]!;
    for (final (y, row) in grid.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (!open(x, y)) continue;
        for (final (a, b, dx, dy) in const [
          (0, 0, 0, 1),
          (0, 1, 1, 0),
          (1, 1, 0, -1),
          (1, 0, -1, 0),
        ]) {
          final outlet = y == 0 && dx == -1;
          if (open(x - dy, y + dx) || (outlet && x >= mouth && x < end)) {
            continue;
          }
          final key = (x + a, y + b);
          if (edges.containsKey(key)) {
            throw ArgumentError('Diagonal join at $key');
          }
          // A slender rope has air along its sides. Only its fixing
          // needs a flush face against the ceiling.
          final locked = !'.PR'.contains(row[x]) || (row[x] == 'R' && dx == -1);
          if (locked && !outlet) {
            _lip(
              Offset(ox + 144 * key.$1, 370.0 + 144 * key.$2),
              Offset(dx.toDouble(), dy.toDouble()),
              seams,
            );
          }
          edges[key] = (dx: dx, dy: dy, locked: locked);
        }
      }
    }
    final corners = <_Corner>[];
    var x = mouth, y = 0;
    _Edge? prev;
    while (true) {
      final next = edges.remove((x, y));
      var px = ox + 144 * x, py = 370.0 + 144 * y;
      if (y == 0 && next?.dx == -1) {
        final arch = mouths.singleWhere((span) => span.end == x);
        final left = ox + 144 * arch.start;
        final centre = _lights[x - 1]!.dx;
        for (final p in [
          Offset(px, 370),
          Offset(px - 5, 278),
          Offset(centre, 234),
          Offset(left + 5, 278),
          Offset(left, 370),
        ]) {
          corners.add((point: p, radius: 42.0, bevel: 0));
        }
        for (var col = arch.start + 1; col < x; col++) {
          edges.remove((col, 0));
        }
        x = arch.start;
        prev = null;
        continue;
      }
      final fixed = prev == null || next == null || prev.locked || next.locked;
      var bevel = 0;
      var radius = fixed ? 0.0 : rounding;
      if (!fixed) {
        final bend = prev.dx * next.dy - prev.dy * next.dx;
        final span = bend > 0 ? 17 : depth;
        final a = 10 + dice.next(span),
            b = bend == 0 ? 0 : 10 + dice.next(span);
        if (bend > 0) bevel = 30 + dice.next(35);
        if (bend == 0) radius += 10;
        // A rightward edge supports the cell above it. Keep the same random
        // draws for the rest of the cave, but never lower a landing surface.
        final floor = prev.dx == 1 || next.dx == 1;
        // Keep a solid lip above the pool for drops near the cell edge.
        // A full bevel can leave them suspended in the air beside the rock.
        final overWater =
            (prev.dx == -1 && grid.last[x] == 'W') ||
            (next.dx == -1 && grid.last[x - 1] == 'W');
        if (bend > 0 && (floor || overWater)) {
          bevel = 0;
          radius = floor ? 4 : 16;
        } else {
          px = (px - a * prev.dy - b * next.dy).clamp(12, 928);
          if (floor) {
            radius = math.min(radius, (px - (ox + 144 * x)).abs());
          } else {
            py += a * prev.dx + b * next.dx;
          }
        }
      }
      if (y != 0 || corners.isEmpty || next == null) {
        corners.add((point: Offset(px, py), radius: radius, bevel: bevel));
      }
      if (next == null) break;
      // Vary the spacing, depth and rounding of each exposed face.
      // Leave landings level for ash and keep the raised pool divider.
      final crest = basins && next.dx == 1 && y == grid.length - 1;
      if (!next.locked && (next.dx != 1 || crest)) {
        final split = !crest && facetsDice.next(8) < detail;
        final first = split
            ? 39.0 + facetsDice.next(15)
            : 47.0 + facetsDice.next(51);
        for (final along in [first, if (split) 89.0 + facetsDice.next(17)]) {
          final cut = crest
              ? -10 - facetsDice.next(14)
              : 4 + facetsDice.next(depth * 2 ~/ 3);
          corners.add((
            point: Offset(
              (ox + 144 * x + along * next.dx - cut * next.dy).clamp(12, 928),
              370 + 144 * y + along * next.dy + cut * next.dx,
            ),
            radius: rounding + facetsDice.next(14),
            bevel: 0,
          ));
        }
      }
      x += next.dx;
      y += next.dy;
      prev = next;
    }
    if (x != end || y != 0 || edges.isNotEmpty) {
      throw ArgumentError(
        'Caverns cannot contain isolated rock or air pockets',
      );
    }

    final facets = <(Offset, double)>[];
    for (final (i, c) in corners.indexed) {
      if (c.bevel == 0) {
        facets.add((c.point, c.radius));
      } else {
        for (final j in [i - 1, i + 1]) {
          facets.add((
            _toward(c.point, corners[j].point, c.bevel.toDouble(), .68),
            c.radius,
          ));
        }
      }
    }
    // Keep a continuous lintel above the side openings.
    final roof = mouths.length > 1;
    final a = roof ? 154.0 : 184.0 + skyline.next(124);
    final b = roof ? 168.0 : 176.0 + skyline.next(134);
    final left = ox + 144 * mouth, right = ox + 144 * end;
    final bank = Offset(
      (left * (roof ? .75 : .46 + skyline.next(33) / 100)).roundToDouble(),
      a - 39 + skyline.next(69),
    );
    final rim = Offset(
      (right + (940 - right) * (roof ? .18 : .28 + skyline.next(29) / 100))
          .roundToDouble(),
      b - 24 + skyline.next(60),
    );
    // Let the hillside roll into the opening. Sample the same curves
    // for the grass roots so they stay planted on narrow banks too.
    void hillside(Offset from, Offset to, double scale) {
      final span = (to.dx - from.dx).abs();
      final mid = Offset.lerp(from, to, .52)!;
      final control = mid.translate(
        0,
        -math.min(18.0 + skyline.next(30), span * .14),
      );
      rock.quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
      if (span < 66) return;
      for (final t in [if (span > 160) .28, .69]) {
        final root = Offset.lerp(
          Offset.lerp(from, control, t),
          Offset.lerp(control, to, t),
          t,
        )!;
        plants.add((root, t == .28 ? .65 : scale));
      }
    }

    rock.moveTo(-1800, a - 85);
    rock.lineTo(0, a);
    final shoulder = Offset.lerp(bank, Offset(left, 370), .22)!;
    hillside(Offset(0, a), Offset.lerp(Offset(0, a), bank, .85)!, 1);
    rock.quadraticBezierTo(bank.dx, bank.dy, shoulder.dx, shoulder.dy);
    rock.quadraticBezierTo(left, 338, left, 370);
    for (final (i, (p, radius)) in facets.indexed) {
      final incoming = radius == 0
          ? p
          : _toward(p, facets[i - 1].$1, radius, .4);
      rock.lineTo(incoming.dx, incoming.dy);
      if (radius > 0) {
        final outgoing = _toward(p, facets[i + 1].$1, radius, .4);
        rock.quadraticBezierTo(p.dx, p.dy, outgoing.dx, outgoing.dy);
      }
    }
    final lip = Offset.lerp(rim, Offset(right, 370), .25)!;
    rock.quadraticBezierTo(right, 332, lip.dx, lip.dy);
    final rise = Offset.lerp(Offset(940, b), rim, .85)!;
    rock.quadraticBezierTo(rim.dx, rim.dy, rise.dx, rise.dy);
    hillside(rise, Offset(940, b), .72);
    rock.lineTo(2740, b - 85);
    rock.lineTo(2740, 1672);
    rock.lineTo(-1800, 1672);
    rock.close();
  }
  final int seed;
  final List<String> grid;
  late final Offset sunlight;
  final _lights = <int, Offset>{};
  Iterable<Offset> get lights => _lights.values.toSet();
  Offset lightAt(int column) => _lights[column] ?? sunlight;
  final rock = Path();
  final lips = Path();

  // Cross the sprite boundary by a few pixels. The ends tuck into the
  // original rock so antialiasing cannot expose paper at a join.
  void _lip(Offset origin, Offset along, WallDice dice) {
    final inward = Offset(along.dy, -along.dx);
    Offset at(double t, double depth) => origin + along * t + inward * depth;
    final start = at(0, -3);
    lips.moveTo(start.dx, start.dy);
    final peak = 26.0 + dice.next(23);
    final end = 96.0 + dice.next(21);
    for (final (control, point) in [
      (at(5, 5), at(peak, 7.0 + dice.next(7))),
      (at(69, 3.0 + dice.next(9)), at(end, 5.0 + dice.next(8))),
      (at(138, 7), at(144, -3)),
    ]) {
      lips.quadraticBezierTo(control.dx, control.dy, point.dx, point.dy);
    }
    lips.close();
  }

  final plants = <(Offset, double)>[];

  // Condensation clings to the drawn ceiling. The seeded contour may sit
  // above the cell boundary, so cache its height at each drip location.
  final _ceilings = <(double, int), double>{};
  double ceilingAt(double x, int row) => _ceilings.putIfAbsent((x, row), () {
    final px = 470 + 144 * (x - grid.first.length / 2);
    var low = row - .5, high = row.toDouble();
    while (high - low > .001) {
      final y = (low + high) / 2;
      if (rock.contains(Offset(px, 370 + 144 * y))) {
        low = y;
      } else {
        high = y;
      }
    }
    return high;
  });

  static Offset _toward(Offset p, Offset q, double distance, double limit) {
    final r = Offset.lerp(p, q, math.min(limit, distance / (q - p).distance))!;
    return Offset(r.dx.roundToDouble(), r.dy.roundToDouble());
  }
}

/// Home and the corresponding room share a tile in Flutter's image cache.
class Grain extends StatefulWidget {
  const Grain({super.key, required this.seed, required this.builder});
  static String asset(int seed) => 'concepts/walls/grain/$seed.png';

  final int seed;
  final Widget Function(ui.Image?) builder;
  @override
  State<Grain> createState() => _GrainState();
}

class _GrainState extends State<Grain> {
  ImageInfo? image;
  late ImageStream stream;
  late final listener = ImageStreamListener((result, synchronous) {
    image?.dispose();
    setState(() => image = result);
  });

  void load() {
    stream = ExactAssetImage(Grain.asset(widget.seed))
        .resolve(ImageConfiguration.empty);
    stream.addListener(listener);
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(Grain oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed) {
      stream.removeListener(listener);
      image?.dispose();
      image = null;
      load();
    }
  }

  @override
  void dispose() {
    stream.removeListener(listener);
    image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(image?.image);
}

Paint stoneInk(ui.Image? grain) {
  if (grain == null) return Paint()..color = basalt;
  return Paint()
    ..shader = ImageShader(
      grain,
      TileMode.repeated,
      TileMode.repeated,
      Matrix4.identity().storage,
    );
}

void grass(Canvas canvas, Offset at, double scale) {
  canvas.save();
  canvas.translate(at.dx, at.dy + 1);
  canvas.scale(scale);
  canvas.drawPath(
    Path()
      ..quadraticBezierTo(-12, -31, 0, -55)
      ..quadraticBezierTo(12, -31, 0, 0)
      ..moveTo(-3, 0)
      ..quadraticBezierTo(-22, -16, -27, -35)
      ..quadraticBezierTo(-9, -28, -3, 0)
      ..moveTo(4, 0)
      ..quadraticBezierTo(11, -29, 28, -34)
      ..quadraticBezierTo(24, -16, 4, 0),
    Paint()..color = basalt,
  );
  canvas.restore();
}

class ChamberView {
  ChamberView(Size size, this.columns)
    : scale = math.min(size.width / 940, size.height / 1540),
      centre = size.bottomCenter(Offset.zero);
  final int columns;
  final double scale;
  final Offset centre;
  double get cell => 144 * scale;
  Offset at(double x, double y) => centre + Offset(x - 470, y - 1604) * scale;
  Offset position(double x, double y) =>
      at(470 + 144 * (x - columns / 2), 370 + 144 * y);
  void transform(Canvas canvas) {
    final origin = at(0, 0);
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
  }
}

class CavernPainter extends CustomPainter {
  const CavernPainter(this.cave, this.grain);
  final Cavern cave;
  final ui.Image? grain;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(paper, BlendMode.src);
    canvas.save();
    ChamberView(size, cave.grid.first.length).transform(canvas);
    for (final light in cave.lights) {
      canvas.drawCircle(light, 40, Paint()..color = amber);
    }
    final line = Paint()
      ..color = const Color(0xffefdec7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final fill = Paint()..color = paper;
    for (double y = 514; y < 1600; y += 144) {
      canvas.drawLine(Offset(0, y), Offset(940, y), line);
    }
    final crossing = Path()
      ..moveTo(0, -14)
      ..quadraticBezierTo(0, 0, 14, 0)
      ..quadraticBezierTo(0, 0, 0, 14)
      ..quadraticBezierTo(0, 0, -14, 0)
      ..quadraticBezierTo(0, 0, 0, -14);
    for (double x = 470.0 - 72 * cave.grid.first.length; x < 940; x += 144) {
      canvas.drawLine(Offset(x, 514), Offset(x, 1600), line);
      for (double y = 658; y < 1600; y += 144) {
        final p = crossing.shift(Offset(x, y));
        canvas.drawPath(p, fill);
        canvas.drawPath(p, line);
      }
    }
    canvas.drawPath(cave.rock, stoneInk(grain));
    for (final (p, s) in cave.plants) {
      grass(canvas, p, s);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CavernPainter old) =>
      cave != old.cave || grain != old.grain;
}

/// The opaque material sprites sit between the wall and its exposed rim.
class RockLips extends CustomPainter {
  const RockLips(this.cave, this.view, {this.grain, this.preview = false});
  final Cavern cave;
  final ChamberView view;
  final ui.Image? grain;
  final bool preview;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(0, size.height - view.centre.dy);
    view.transform(canvas);
    canvas.drawPath(
      cave.lips,
      preview ? (Paint()..color = const Color(0xff332926)) : stoneInk(grain),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(RockLips old) =>
      old.cave != cave ||
      old.grain != grain ||
      old.view.scale != view.scale ||
      old.view.centre != view.centre ||
      old.preview != preview;
}
