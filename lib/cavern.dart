import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

const displayFont = 'Alegreya';
const paper = Color(0xfffdf1df);
const basalt = Color(0xff1f1a19);
const amber = Color(0xffffa11b);
const teal = Color(0xff147276);
const pipArt = 'concepts/sprites/png/wisp.png';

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
    final dice = WallDice(seed);
    // Use a separate sequence so small facets don't move the larger bends.
    final facetsDice = WallDice(seed ^ 0x539);
    final basins = grid.last.contains('W');
    final edges = <(int, int), _Edge>{};
    bool open(int x, int y) =>
        y >= 0 &&
        y < grid.length &&
        x >= 0 &&
        x < grid[y].length &&
        grid[y][x] != '#';
    final ox = 470.0 - 72 * grid.first.length;
    int? mouth;
    int end = 0;
    for (final (y, row) in grid.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (!open(x, y)) continue;
        if (y == 0) {
          mouth ??= x;
          end = x + 1;
        }
        for (final (a, b, dx, dy) in const [
          (0, 0, 0, 1),
          (0, 1, 1, 0),
          (1, 1, 0, -1),
          (1, 0, -1, 0),
        ]) {
          if (open(x - dy, y + dx) || (y == 0 && dx == -1)) continue;
          final key = (x + a, y + b);
          if (edges.containsKey(key)) {
            throw ArgumentError('Diagonal join at $key');
          }
          final locked = !'.P'.contains(row[x]);
          edges[key] = (dx: dx, dy: dy, locked: locked);
        }
      }
    }
    var x = mouth!, y = 0;
    final corners = <_Corner>[];
    _Edge? prev;
    while (true) {
      final next = edges.remove((x, y));
      var px = ox + 144 * x, py = 370.0 + 144 * y;
      final fixed = prev == null || next == null || prev.locked || next.locked;
      var bevel = 0;
      var radius = fixed ? 0.0 : 21.0;
      if (!fixed) {
        final bend = prev.dx * next.dy - prev.dy * next.dx;
        final span = bend > 0 ? 17 : (basins ? 29 : 51);
        final a = 10 + dice.next(span),
            b = bend == 0 ? 0 : 10 + dice.next(span);
        if (bend > 0) bevel = 35 + dice.next(45);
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
      corners.add((point: Offset(px, py), radius: radius, bevel: bevel));
      if (next == null) break;
      // Break up even a single exposed rock face. Leave the straight seams
      // against the glass and liquids intact, including both divider banks.
      if (basins && !next.locked) {
        final along = 46.0 + facetsDice.next(53);
        final crown = next.dx == 1 && y == grid.length - 1;
        final cut = crown ? -10 - facetsDice.next(14) : 3 + facetsDice.next(21);
        corners.add((
          point: Offset(
            (ox + 144 * x + along * next.dx - cut * next.dy).clamp(12, 928),
            370 + 144 * y + along * next.dy + cut * next.dx,
          ),
          radius: 12.0 + facetsDice.next(18),
          bevel: 0,
        ));
      }
      x += next.dx;
      y += next.dy;
      prev = next;
    }
    if (edges.isNotEmpty || x != end || y != 0) {
      throw ArgumentError('Expected one connected cavern with one mouth');
    }
    final facets = <(Offset, double)>[];
    for (final (i, c) in corners.indexed) {
      if (c.bevel == 0) {
        facets.add((c.point, c.radius));
      } else {
        for (final j in [i - 1, i + 1]) {
          facets.add((
            _toward(c.point, corners[j].point, c.bevel.toDouble(), .73),
            c.radius,
          ));
        }
      }
    }
    final a = 184.0 + dice.next(124), b = 176.0 + dice.next(134);
    final left = ox + 144 * mouth, right = ox + 144 * end;
    sunlight = Offset((left + right) / 2, 180);
    final bank = Offset((left * .65).roundToDouble(), a - 39 + dice.next(69));
    final rim = Offset(
      (right + (940 - right) * .4).roundToDouble(),
      b + dice.next(53),
    );
    rock.moveTo(-1800, a - 85);
    rock.lineTo(0, a);
    rock.lineTo(bank.dx, bank.dy);
    for (final (i, (p, radius)) in facets.indexed) {
      if (radius == 0) {
        rock.lineTo(p.dx, p.dy);
      } else {
        final u = _toward(p, facets[i - 1].$1, radius, .32);
        final v = _toward(p, facets[i + 1].$1, radius, .32);
        rock.lineTo(u.dx, u.dy);
        rock.quadraticBezierTo(p.dx, p.dy, v.dx, v.dy);
      }
    }
    rock.lineTo(rim.dx, rim.dy);
    rock.lineTo(940, b);
    rock.lineTo(2740, b - 85);
    rock.lineTo(2740, 1672);
    rock.lineTo(-1800, 1672);
    rock.close();
    for (final t in [.33, .78]) {
      plants.add((Offset.lerp(Offset(0, a), bank, t)!, t == .33 ? .65 : 1));
      plants.add((Offset.lerp(Offset(940, b), rim, t)!, t == .33 ? 1 : .7));
    }
  }
  final int seed;
  final List<String> grid;
  late final Offset sunlight;
  final rock = Path();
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
    canvas.drawCircle(cave.sunlight, 40, Paint()..color = amber);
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
