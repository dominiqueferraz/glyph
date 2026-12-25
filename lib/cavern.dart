import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals, mapEquals;
import 'package:flutter/widgets.dart';

import 'containment.dart';
import 'shaft.dart'
    show
        CampaignRoom,
        CubeGate,
        SeedBed,
        CoastSetting,
        RoomPlan,
        Outlet,
        gridOutlets,
        Load,
        Property,
        Body;

part 'etched_stone.dart';
part 'campaign_story.dart';
part 'campaign_passages.dart';
part 'gale_walls.dart';
part 'coast.dart';
part 'spark_metal.dart';
part 'specimen.dart';

const displayFont = 'Alegreya';
const paper = Color(0xfffdf1df);
const basalt = Color(0xff1f1a19);
// The neutral midpoint of the modulated grain, also used by the room controls.
const rockBase = Color(0xff0e0e0e);
const amber = Color(0xffffa11b);
const silver = Color(0xffd7d6df);
const teal = Color(0xff147276);
const nibArt = 'concepts/sprites/png/wisp.png';
const frostBlue = Color(0xff91e9ff);

/// Keep the wisp's silhouette and eyes. Stored heat warms the pale centre.
class FrostNib extends StatelessWidget {
  const FrostNib({super.key, this.charge = 0});
  final double charge;

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: ColorFilter.matrix([
      .06,
      .18 + charge * .32,
      .84,
      0,
      0,
      .26,
      1,
      .03,
      0,
      0,
      1.1,
      0,
      -charge * .45,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ]),
    child: Image.asset(nibArt, excludeFromSemantics: true),
  );
}

// Keep the same drawing from the miniature through to the spent material.
String spriteRoot(String tile, int column, int row) {
  const base = 'concepts/sprites';
  const variants = ['$base/variants/b', base, '$base/variants/c'];
  return switch (tile) {
    'B' => variants[(column + row - 1) % variants.length],
    'G' || 'L' when (column + row).isOdd => '$base/variants/b',
    'W' || 's' || 'ash' => variants[(column + row) % variants.length],
    _ => base,
  };
}

// Fit full-bleed block artwork inside its cell. Apply this to the visual
// layers only so the square hit area and the mount across it stay intact.
Widget fittedSprite(String sprite, Widget art) {
  if (sprite != 'glass' && sprite != 'iron' && sprite != 'wood') return art;
  return ClipPath(
    clipper: const _BlockCorners(),
    child: sprite == 'glass' ? Opacity(opacity: .64, child: art) : art,
  );
}

class _BlockCorners extends CustomClipper<Path> {
  const _BlockCorners();

  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height, cut = size.shortestSide * .105;
    return Path()
      ..moveTo(cut, 0)
      ..lineTo(w - cut, 0)
      ..lineTo(w, cut)
      ..lineTo(w, h - cut)
      ..lineTo(w - cut, h)
      ..lineTo(cut, h)
      ..lineTo(0, h - cut)
      ..lineTo(0, cut)
      ..close();
  }

  @override
  bool shouldReclip(_BlockCorners oldClipper) => false;
}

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
  int _sample() {
    state = (state + 0x6d2b79f5).toUnsigned(32);
    var z = ((state ^ (state >>> 15)) * (state | 1)).toUnsigned(32);
    z = (z ^ (z + ((z ^ (z >>> 7)) * (z | 61)))).toUnsigned(32);
    return z ^ (z >>> 14);
  }

  int next(int count) => (_sample() * count) >>> 32;
  double range(double min, double max) =>
      min + (max - min) * (_sample() / 0x100000000);
}

typedef _Edge = ({int dx, int dy, bool locked});
typedef _Corner = (Offset point, double radius);

/// Seeded cutout in the study's 144-unit cell coordinates. Only decoration
/// consumes random numbers. Movement and heat use the authored cells.
class Cavern {
  static const gridTop = 370.0;
  static const sunlightY = 180.0;
  static const lightRadius = 40.0;
  static const passageReach = 178.0;

  // The Etched stone study used variation 17 and one-based room numbers.
  // Keep that pattern independent of the paper tile used by each room.
  Cavern.forLevel(RoomPlan plan)
    : this(
        plan.grid,
        plan.profile.seed,
        seedBed: plan is CampaignRoom ? plan.seedBed : null,
        campaignRoom: plan is CampaignRoom && plan.passages.isNotEmpty,
        metal: plan.profile.spark,
        frost: plan.profile.frost,
        gale: plan.profile.form.usesStores,
        lodestone: plan.profile.lodestone,
        stoneSeed: 17 * 3719 + (plan.profile.index + 1) * 149,
      );

  final bool gale, lodestone, frost, campaignRoom;

  Cavern(
    this.grid,
    this.seed, {
    int? stoneSeed,
    this.campaignRoom = false,
    SeedBed? seedBed,
    bool metal = false,
    this.frost = false,
    this.gale = false,
    this.lodestone = false,
  }) {
    if (metal) {
      _stoneSeed = stoneSeed ?? seed;
      for (var x = 0; x < grid.first.length; x++) {
        if (grid.first[x] != '.') continue;
        _lights[x] = Offset(
          470 + 144 * (x + .5 - grid.first.length / 2),
          sunlightY,
        );
      }
      sunlight = _lights.values.first;
      for (final (y, row) in grid.indexed) {
        for (var x = 0; x < row.length; x++) {
          if (row[x] == '#') {
            rock.addRect(
              Rect.fromLTWH(
                470 + 144 * (x - row.length / 2),
                gridTop + 144 * y,
                144,
                144,
              ),
            );
          }
        }
      }
      return;
    }
    final banks = seedBed?.banks(grid) ?? containerWalls(grid);
    // Rooms share paper textures. Mix in the layout so they can have
    // different silhouettes, even when their entrance spans match.
    final shape = grid
        .join('/')
        .codeUnits
        .fold<int>(seed, (hash, unit) => (hash * 31 + unit).toUnsigned(32));
    _stoneSeed = stoneSeed ?? shape;
    final faces = WallDice(_stoneSeed);
    final skyline = WallDice(shape ^ 0x49ac);
    final seams = WallDice(shape ^ 0xbead);
    final sockets = WallDice(shape ^ 0x5e47);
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
    final ports = gridOutlets(grid);
    if (ports.isNotEmpty) {
      _carve(grid, ports, ox, banks, seams, sockets, seedBed);
      return;
    }
    final mouths = RegExp(r'[^#]+').allMatches(grid.first).toList();
    final sky = mouths[mouths.length ~/ 2];
    final mouth = sky.start, end = sky.end;
    for (final span in mouths) {
      final centre = ox + 72 * (span.start + span.end);
      final light = Offset(centre, span == sky ? sunlightY : 308);
      for (var col = span.start; col < span.end; col++) {
        _lights[col] = light;
      }
    }
    sunlight = _lights[mouth]!;
    for (final (y, row) in grid.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (!open(x, y)) continue;
        final corner =
            (!open(x - 1, y) || !open(x + 1, y)) &&
            ((y > 0 && !open(x, y - 1)) || !open(x, y + 1));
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
              sockets,
              row[x],
              corner: corner,
            );
          }
          edges[key] = (dx: dx, dy: dy, locked: locked);
        }
      }
    }
    // Build the banks from the same faces checked by the simulation.
    // Each upright grows out of its bed. A stack shares one continuous wall.
    for (final entry in banks.entries) {
      final (x, y) = entry.key;
      if (entry.value == 1 && banks.containsKey((x, y - 1))) continue;
      var floor = y;
      while (banks[(x, floor + 1)] == 1) {
        floor++;
      }
      final cx = ox + 144 * x;
      final base = 370.0 + 144 * (floor + 1);
      final crown = base - (floor - y + entry.value) * 144;
      final foot = entry.value < 1 ? 19.0 : 23.0;
      final offset = grid[y][x - 1] == 'L'
          ? -6.0
          : grid[y][x] == 'L'
          ? 6.0
          : 0.0;
      final mid = cx + offset;
      retainingRock
        ..moveTo(mid - foot, base + 6)
        ..lineTo(mid - 14, base - (base - crown) * .5)
        ..lineTo(mid - 12, crown + 5)
        ..quadraticBezierTo(mid - 9, crown - 9, mid + 6, crown - 4)
        ..lineTo(mid + 11, crown + 4)
        ..lineTo(mid + 13, base - (base - crown) * .38)
        ..lineTo(mid + foot, base + 6)
        ..close();
    }
    final corners = <_Corner>[];
    var x = mouth, y = 0;
    _Edge? prev;
    while (true) {
      final next = edges.remove((x, y));
      final px = ox + 144 * x, py = 370.0 + 144 * y;
      if (y == 0 && next?.dx == -1) {
        final arch = mouths.singleWhere((span) => span.end == x);
        final left = ox + 144 * arch.start;
        final centre = _lights[x - 1]!.dx;
        corners.addAll([
          (Offset(px, 370), 24),
          (Offset(px - 5, 278), 42),
          (Offset(centre, 234), 42),
          (Offset(left + 5, 278), 42),
          (Offset(left, 370), 24),
        ]);
        for (var col = arch.start + 1; col < x; col++) {
          edges.remove((col, 0));
        }
        x = arch.start;
        prev = null;
        continue;
      }
      if (y != 0 || corners.isEmpty || next == null) {
        var radius = 0.0;
        if (prev != null &&
            next != null &&
            !prev.locked &&
            !next.locked &&
            prev.dx != next.dx) {
          // A rightward edge supports ash. Keep its full landing width.
          radius = prev.dx == 1 || next.dx == 1 ? 4 : 57;
        }
        corners.add((Offset(px, py), radius));
      }
      if (next == null) break;
      // Shape an entire exposed face at once. A cell boundary in the
      // middle of a cliff shouldn't force a change of direction.
      final crest = basins && next.dx == 1 && y == grid.length - 1;
      if (!next.locked && crest) {
        corners.add((
          Offset(px + 47 + seams.next(51), py - 10 - seams.next(14)),
          42,
        ));
      } else if (!next.locked && next.dx != 1) {
        var length = 144.0;
        while (edges[(x + next.dx, y + next.dy)] == next) {
          x += next.dx;
          y += next.dy;
          edges.remove((x, y));
          length += 144;
        }
        var along = faces.range(39, 74);
        var raised = faces.range(0, 1) > .28;
        while (along < length - 28) {
          final depth = raised ? faces.range(15, 32) : faces.range(-21, -9);
          corners.add((
            Offset(
              px + along * next.dx + depth * next.dy,
              py + along * next.dy - depth * next.dx,
            ),
            92,
          ));
          raised = !raised;
          along += faces.range(70, 151);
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
    for (final (i, (p, radius)) in corners.indexed) {
      final incoming = radius == 0 ? p : _toward(p, corners[i - 1].$1, radius);
      rock.lineTo(incoming.dx, incoming.dy);
      if (radius > 0) {
        final outgoing = _toward(p, corners[i + 1].$1, radius);
        rock.quadraticBezierTo(p.dx, p.dy, outgoing.dx, outgoing.dy);
      }
    }
    final lip = Offset.lerp(rim, Offset(right, 370), .25)!;
    rock.quadraticBezierTo(right, 332, lip.dx, lip.dy);
    final rise = Offset.lerp(Offset(940, b), rim, .85)!;
    rock.quadraticBezierTo(rim.dx, rim.dy, rise.dx, rise.dy);
    hillside(rise, Offset(940, b), .72);
    rock.lineTo(2740, b - 85);
    rock.lineTo(2740, 3600);
    rock.lineTo(-1800, 3600);
    rock.close();
  }
  final int seed;
  late final int _stoneSeed;
  final _iceCuts = <(int, int), Path>{};
  Path iceOutline(int column, int row) => _iceCuts.putIfAbsent((
    column,
    row,
  ), () => _cutIce(_stoneSeed, column, row));

  late final _EtchedStone _etching = _EtchedStone(
    rock,
    WallDice(_stoneSeed ^ 0xe21a),
  );
  final List<String> grid;
  // A cut on any edge uses the same board coordinates as the solver.
  // Frost cuts every exit through the backdrop. Gale ends each shaft
  // in a lit pocket. Older stone rooms leave
  // their first arch open to the edge of the screen.
  final openings = <Outlet, Offset>{};
  Offset getLight(Outlet? port, int column) =>
      openings[port] ?? lightAt(column);
  void _carve(
    List<String> grid,
    List<Outlet> ports,
    double ox,
    Map<(int, int), double> banks,
    WallDice seams,
    WallDice sockets,
    SeedBed? seedBed,
  ) {
    final air = Path();
    if (seedBed != null) {
      air.addPath(SeedChannel.nook(seedBed, grid.first.length), Offset.zero);
    }
    bool open(int x, int y) =>
        x >= 0 &&
        y >= 0 &&
        y < grid.length &&
        x < grid.first.length &&
        grid[y][x] != '#';
    for (final (y, line) in grid.indexed) {
      for (var x = 0; x < line.length; x++) {
        if (!open(x, y)) continue;
        final pos = Offset(ox + x * 144, gridTop + y * 144);
        final tile = line[x];
        final port = ports.where((p) => p.x == x && p.y == y).firstOrNull;
        if (campaignRoom && '.P<>^v'.contains(tile)) {
          bool free(int dx, int dy) =>
              open(x + dx, y + dy) ||
              port != null && port.dx == dx && port.dy == dy;
          Radius corner(int dx, int dy) => !free(dx, 0) && !free(0, dy)
              ? const Radius.circular(54)
              : Radius.zero;
          air.addRRect(
            RRect.fromRectAndCorners(
              pos & const Size.square(144),
              topLeft: corner(-1, -1),
              topRight: corner(1, -1),
              bottomRight: corner(1, 1),
              bottomLeft: corner(-1, 1),
            ),
          );
          // Ease exposed faces outward. Keep load-bearing seams intact.
          for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
            if (free(dx, dy)) continue;
            final mid = pos + Offset(72.0 * (1 + dx), 72.0 * (1 + dy));
            final normal = Offset(dx.toDouble(), dy.toDouble());
            final tangent = Offset(-normal.dy, normal.dx);
            final a = mid - tangent * (free(dy, -dx) ? 89 : 43) - normal * 21;
            final b = mid + tangent * (free(-dy, dx) ? 89 : 43) - normal * 21;
            final p = a + normal * seams.range(21, 46),
                q = b + normal * seams.range(20, 42);
            air.addPath(
              Path()
                ..moveTo(a.dx, a.dy)
                ..cubicTo(p.dx, p.dy, q.dx, q.dy, b.dx, b.dy)
                ..close(),
              Offset.zero,
            );
          }
          // Curl around an exposed corner without rounding off an ice joint.
          for (final (dx, dy) in const [(1, 1), (-1, 1), (-1, -1), (1, -1)]) {
            if (!open(x + dx, y) ||
                !open(x, y + dy) ||
                open(x + dx, y + dy) ||
                !'.P<>^v'.contains(grid[y][x + dx]) ||
                !'.P<>^v'.contains(grid[y + dy][x])) {
              continue;
            }
            final joint = pos + Offset(72.0 * (1 + dx), 72.0 * (1 + dy));
            final horizontal = Offset(dx * 53.0, -dy * 2.0),
                vertical = Offset(-dx * 2.0, dy * 53.0);
            // Preserve the stock's winding when reflecting this corner.
            final (start, end) = dx == dy
                ? (horizontal, vertical)
                : (vertical, horizontal);
            air.addPath(
              Path()
                ..moveTo(-2.0 * dx, -2.0 * dy)
                ..lineTo(start.dx, start.dy)
                ..quadraticBezierTo(0, 0, end.dx, end.dy)
                ..close(),
              joint,
            );
          }
          continue;
        }
        final path = Path();
        for (final (i, (a, b, dx, dy)) in const [
          (0, 0, 1, 0),
          (1, 0, 0, 1),
          (1, 1, -1, 0),
          (0, 1, 0, -1),
        ].indexed) {
          final pt = pos + Offset(a * 144.0, b * 144.0);
          final axis = Offset(dx.toDouble(), dy.toDouble());
          final normal = Offset(axis.dy, -axis.dx);
          final free =
              open(x + dy, y - dx) ||
              port != null && port.dx == dy && port.dy == -dx;
          if (i == 0) path.moveTo(pt.dx, pt.dy);
          final end = pt + axis * 144;
          if (!free && lodestone && '.P<>^v'.contains(tile)) {
            final bevel = normal * seams.range(-12, 12);
            for (final d in [24.0, 120.0]) {
              final corner = pt + axis * d + bevel;
              path.lineTo(corner.dx, corner.dy);
            }
            path.lineTo(end.dx, end.dy);
          } else if (!free && '.P<>^v'.contains(tile)) {
            final middle = pt + axis * 72 + normal * (seams.range(-13, 18));
            path.quadraticBezierTo(
              pt.dx + axis.dx * 24,
              pt.dy + axis.dy * 24,
              middle.dx,
              middle.dy,
            );
            path.quadraticBezierTo(
              end.dx - axis.dx * 28,
              end.dy - axis.dy * 28,
              end.dx,
              end.dy,
            );
          } else {
            path.lineTo(end.dx, end.dy);
            final spillway =
                seedBed != null &&
                y == seedBed.row &&
                x + 1 == seedBed.soil &&
                dy == 1;
            if (!free && !spillway && (tile != 'R' || dx == 1)) {
              _lip(end, -axis, seams, sockets, tile, corner: false);
            }
          }
        }
        air.addPath(path..close(), Offset.zero);
      }
    }
    for (final (i, p) in ports.indexed) {
      final centre = Offset(ox + (p.x + .5) * 144, gridTop + (p.y + .5) * 144);
      final dir = Offset(p.dx.toDouble(), p.dy.toDouble());
      final light = centre + dir * (campaignRoom ? passageReach : 166);
      openings[p] = light;
      _lights[i] = light;
      if (campaignRoom) {
        // Curve the cut past the grid seam. Inside the grid the entire
        // cell remains open so the drawn path fits the swept core.
        final normal = Offset(-dir.dy, dir.dx);
        Offset at(double d, double w) => centre + dir * d + normal * w;
        air.addPolygon([
          centre - normal * 72,
          at(72, -72),
          at(72, 72),
          centre + normal * 72,
        ], true);
        final throat = Path()..moveTo(at(64, -72).dx, at(64, -72).dy);
        void curve(Offset a, Offset b, Offset end) =>
            throat.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        curve(at(127, -72), at(119, -84), at(176, -83));
        curve(at(284, -82), at(292, 86), at(173, 83));
        curve(at(124, 82), at(111, 72), at(64, 72));
        air.addPath(throat..close(), Offset.zero);
      } else {
        final outer = centre + dir * (!gale && (frost || i == 0) ? 6000 : 175);
        final cut = Rect.fromPoints(centre, outer).inflate(72);
        air.addRRect(RRect.fromRectAndRadius(cut, const Radius.circular(62)));
      }
    }
    sunlight = openings.values.first;
    // With every exit enclosed, the passage is a hole in the outer wall.
    // Preserve that hole when copying the combined contours into rock.
    if (gale || campaignRoom) rock.fillType = PathFillType.evenOdd;
    rock.addPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(const Rect.fromLTRB(-2200, -2300, 3200, 4800)),
        air,
      ),
      Offset.zero,
    );
    for (final entry in banks.entries) {
      final (x, y) = entry.key;
      final base = Offset(ox + 144 * x, gridTop + (y + 1) * 144);
      if (seedBed != null && (x, y) == (seedBed.column, seedBed.row)) {
        final top = -entry.value * 144;
        retainingRock.addPath(
          Path()
            ..moveTo(-49, 10)
            ..cubicTo(-48, -14, -26, -18, -28, -56)
            ..cubicTo(-29, -83, -17, top, -7, top)
            ..quadraticBezierTo(9, top, 9, top + 11)
            ..cubicTo(9, -84, 3, -28, 18, 10)
            ..close(),
          base,
        );
        continue;
      }
      retainingRock.addRRect(
        RRect.fromLTRBR(
          base.dx - 10,
          base.dy - entry.value * 144 - 1,
          base.dx + 10,
          base.dy + 9,
          const Radius.circular(5),
        ),
      );
    }
  }

  late final Offset sunlight;
  final _lights = <int, Offset>{};
  Iterable<Offset> get lights => _lights.values.toSet();
  Offset lightAt(int column) => _lights[column] ?? sunlight;
  final rock = Path();
  final lips = Path();
  final retainingRock = Path();

  void paintRock(Canvas canvas, {ui.Image? grain}) {
    canvas.drawPath(rock, _rockInk(grain));
    canvas.save();
    canvas.clipPath(rock);
    _etching.paint(canvas);
    canvas.restore();
  }

  // Cross the sprite boundary by a few pixels. The ends tuck into the
  // original rock so antialiasing cannot expose paper at a join.
  void _lip(
    Offset origin,
    Offset along,
    WallDice dice,
    WallDice sockets,
    String material, {
    required bool corner,
  }) {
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
    // Cut each fixing independently of the seam and the cavern silhouette.
    void socket(double t, double extent, double depth) {
      final tilt = sockets.range(-.32, .32);
      final points = [
        at(t - extent, -4),
        at(t - extent * sockets.range(.52, .85), depth * (.71 - tilt / 2)),
        at(t + extent * tilt, depth),
        at(t + extent * sockets.range(.52, .85), depth * (.71 + tilt / 2)),
        at(t + extent, -4),
      ];
      lips.addPolygon(points, true);
    }

    if (material == 'R') {
      // Keep the full width of the strand inside the fixing.
      socket(
        sockets.range(66, 78),
        sockets.range(32, 44),
        sockets.range(24, 32),
      );
    } else if (socketTiles.contains(material)) {
      // A corner already grips two edges. Use just one tab per face there.
      final first = sockets.next(2);
      for (var i = 0; i < (corner ? 1 : 2); i++) {
        final radius = sockets.range(14, 23);
        final inset = sockets.range(radius + (corner ? 12 : 5), 68 - radius);
        socket(i == first ? inset : 144 - inset, radius, sockets.range(16, 25));
      }
    }
  }

  final plants = <(Offset, double)>[];

  // Condensation clings to the drawn ceiling on either side of the grid line.
  final _ceilings = <(double, int), double>{};
  double ceilingAt(double x, int row) => _ceilings.putIfAbsent((x, row), () {
    final px = 470 + 144 * (x - grid.first.length / 2);
    var low = row - .5, high = row + .25;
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

  static Offset _toward(Offset p, Offset q, double distance) =>
      Offset.lerp(p, q, math.min(.49, distance / (q - p).distance))!;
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

// Neutralise the warm paper grain for the cave without tinting the launch art.
Paint _rockInk(ui.Image? grain) {
  if (grain == null) return Paint()..color = rockBase;
  return stoneInk(grain)
    ..colorFilter = const ColorFilter.mode(
      Color(0xff748a8f),
      BlendMode.modulate,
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
  // Ignore solid margins and keep the framing fixed as materials move.
  factory ChamberView(
    Size size,
    List<String> grid, {
    bool reservePrompt = false,
    bool separateControls = false,
    bool frost = false,
    double verticalInset = 0,
  }) {
    final columns = grid.first.length;
    int left = columns, top = grid.length, right = 0, bottom = 0;
    for (final (y, row) in grid.indexed) {
      for (int x = 0; x < columns; x++) {
        if (row[x] == '#') continue;
        left = math.min(left, x);
        top = math.min(top, y);
        right = math.max(right, x + 1);
        bottom = math.max(bottom, y + 1);
      }
    }
    // Nib travels all the way to the light. The side exits sit lower
    // and inside the outer columns, so only the sky exit extends the box.
    final x0 = 470 - 72.0 * columns;
    final ports = gridOutlets(grid);
    if (ports.isNotEmpty) {
      var bounds = Rect.fromLTRB(
        x0 + 144 * left,
        Cavern.gridTop + 144 * top,
        x0 + 144 * right,
        Cavern.gridTop + 144 * bottom,
      );
      for (final p in ports) {
        bounds = bounds.expandToInclude(
          Rect.fromCircle(
            center: Offset(
              x0 + (p.x + .5) * 144 + p.dx * 166,
              Cavern.gridTop + (p.y + .5) * 144 + p.dy * 166,
            ),
            radius: frost ? 144 * .43 : Cavern.lightRadius,
          ),
        );
      }
      // Keep a low exit clear of the opening lesson. Preserve the same
      // centre and scale after the first slot is filled and on replays.
      final margin = reservePrompt && ports.any((p) => p.dy > 0)
          ? math.min(70.0, size.height * .21)
          : 0.0;
      // A frozen wall is part of the puzzle all the way to its outer face.
      // Keep exit lights inside the control dividers.
      final height = math.max(
        size.height * .5,
        size.height - 2 * verticalInset,
      );
      final scale = math.min(
        size.width / (bounds.width + (frost ? 20 : 96)),
        math.min(
          height / (bounds.height + (frost ? 20 : 126)),
          (height - 2 * margin) / bounds.height,
        ),
      );
      return ChamberView._(
        columns,
        scale,
        size.center(Offset.zero) - bounds.center * scale,
      );
    }
    final bounds = Rect.fromLTRB(
      x0 + 144 * left,
      Cavern.sunlightY + 144 * top - Cavern.lightRadius,
      x0 + 144 * right,
      Cavern.gridTop + 144 * bottom,
    );
    // With guidance in the panel only the stone rim needs clearance.
    final inset = separateControls ? 24.0 : math.min(70.0, size.height * .18);
    final scale = math.min(
      size.width / (bounds.width + 2 * 38),
      (size.height - 2 * inset) / bounds.height,
    );
    return ChamberView._(
      columns,
      scale,
      size.center(Offset.zero) - bounds.center * scale,
    );
  }

  // Use spare space below the puzzle first. Only shrink if sliding the
  // board down would put a playable square or exit through the footer.
  ChamberView clearControls(
    Size size,
    Cavern cave,
    Rect left,
    Rect right, {
    required double bottomInset,
  }) {
    final middle = size.width / 2;
    final open = RegExp('[^#]');
    final lastRow = cave.grid.lastIndexWhere(open.hasMatch);
    var anchor = position(0, lastRow + 1.0).dy;
    var bottom = anchor;
    final lights = cave.lights.map((p) => at(p.dx, p.dy)).toList();
    final radius = math.max(24.0, cell / 2);
    for (final light in lights) {
      anchor = math.max(anchor, light.dy);
      bottom = math.max(bottom, light.dy + radius);
    }
    final spare = math.max(0.0, size.height - bottomInset - bottom);
    var shift = 0.0, fraction = 1.0;
    // Scaling about the lowest row or light moves points towards the
    // centre. Include that path and keep the full exit tap radius clear.
    void protect(double x0, double x1, double y, double r) {
      void clear(double edge, bool overlaps) {
        final needed = edge + r - y;
        if (needed <= 0) return;
        if (overlaps) shift = math.max(shift, needed);
        if (needed > spare && anchor > y) {
          final fit = (anchor + spare - edge - r) / (anchor - y);
          if (fit > 0) fraction = math.min(fraction, fit);
        }
      }

      if (math.min(x0, middle) - r < left.right) {
        clear(left.bottom, x0 - r < left.right);
      }
      if (math.max(x1, middle) + r > right.left) {
        clear(right.bottom, x1 + r > right.left);
      }
    }

    for (final light in lights) {
      protect(light.dx, light.dx, light.dy, radius);
    }
    for (final (y, line) in cave.grid.indexed) {
      final row = position(0, y.toDouble());
      if (row.dy >= math.max(left.bottom, right.bottom)) break;
      final first = line.indexOf(open);
      if (first < 0) continue;
      protect(
        row.dx + first * cell,
        row.dx + (line.lastIndexOf(open) + 1) * cell,
        row.dy,
        0,
      );
    }
    if (shift == 0) return this;
    if (shift <= spare) return shifted(Offset(0, shift));
    final pivot = Offset(middle, anchor);
    return ChamberView._(
      columns,
      scale * fraction,
      pivot + (origin - pivot) * fraction + Offset(0, spare),
    );
  }

  // Front elevation looking along the shaft. Allow space behind the floor
  // for the north threshold and to either side for the recessed galleries.
  factory ChamberView.opening(
    Size size,
    CampaignRoom room, {
    double meterHeight = 0,
  }) {
    // Center the whole silhouette, including asymmetric side passages.
    // Use the union of the idle and raised mechanism so opening the doors
    // and dismissing a prompt never move a touch target.
    final columns = room.grid.first.length;
    final left = 470 - 72.0 * columns;
    var bounds = Rect.fromLTWH(
      left,
      Cavern.gridTop,
      columns * 144.0,
      room.grid.length * 144.0,
    );
    for (final link in room.passages) {
      final port = room.port(link.side);
      final p = Offset(
        left + (port.x + .5) * 144 + port.dx * Cavern.passageReach,
        Cavern.gridTop + (port.y + .5) * 144 + port.dy * Cavern.passageReach,
      );
      bounds = bounds.expandToInclude(Rect.fromCircle(center: p, radius: 89));
      if (link.gate == CubeGate.shoot) {
        // Include the end of the rack at full lift and the open leaf.
        bounds = bounds.expandToInclude(
          Rect.fromLTRB(p.dx - 115, p.dy - 168, p.dx + 212, p.dy + 90),
        );
      }
    }
    final area = Rect.fromLTRB(0, meterHeight, size.width, size.height);
    final scale = math.min(
      (area.width - 24) / bounds.width,
      (area.height - 28) / bounds.height,
    );
    return ChamberView._(columns, scale, area.center - bounds.center * scale);
  }

  const ChamberView._(this.columns, this.scale, this.origin);
  final int columns;
  final double scale;
  final Offset origin;
  ChamberView shifted(Offset delta) =>
      ChamberView._(columns, scale, origin + delta);
  double get cell => 144 * scale;
  Offset at(double x, double y) => origin + Offset(x, y) * scale;
  Offset position(double x, double y) =>
      at(470 + 144 * (x - columns / 2), Cavern.gridTop + 144 * y);
  void transform(Canvas canvas) {
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(scale);
  }
}

class CavernPainter extends CustomPainter {
  const CavernPainter(this.cave, this.view, this.grain, {this.coast});
  final CoastSetting? coast;
  final ChamberView view;
  final Cavern cave;
  final ui.Image? grain;
  @override
  void paint(Canvas canvas, Size size) {
    if (coast != null) {
      _tunnels(canvas, size);
      canvas.save();
      view.transform(canvas);
      cave.paintRock(canvas, grain: grain);
      canvas.restore();
      return;
    }
    const sky = paper;
    canvas.drawColor(sky, BlendMode.src);
    canvas.save();
    view.transform(canvas);
    if (!cave.campaignRoom) {
      for (final light in cave.lights) {
        canvas.drawCircle(light, Cavern.lightRadius, Paint()..color = amber);
      }
    }
    final line = Paint()
      ..color = const Color(0xffefdec7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final fill = Paint()..color = sky;
    final bottom = 370.0 + 144 * cave.grid.length;
    final left = 470.0 - 72 * cave.grid.first.length;
    for (double y = 514; y < bottom; y += 144) {
      canvas.drawLine(Offset(left, y), Offset(940 - left, y), line);
    }
    final crossing = Path()
      ..moveTo(0, -14)
      ..quadraticBezierTo(0, 0, 14, 0)
      ..quadraticBezierTo(0, 0, 0, 14)
      ..quadraticBezierTo(0, 0, -14, 0)
      ..quadraticBezierTo(0, 0, 0, -14);
    for (
      double x = 470.0 - 72 * cave.grid.first.length;
      x < 940 - left;
      x += 144
    ) {
      canvas.drawLine(Offset(x, 514), Offset(x, bottom), line);
      for (double y = 658; y < bottom; y += 144) {
        final p = crossing.shift(Offset(x, y));
        canvas.drawPath(p, fill);
        canvas.drawPath(p, line);
      }
    }
    if (cave.gale) {
      _paintGaleWalls(canvas, size, cave, view, grain);
    } else {
      cave.paintRock(canvas, grain: grain);
    }
    if (cave.campaignRoom) {
      _mortar(canvas, (-view.origin / view.scale) & (size / view.scale), cave);
    }
    for (final (p, s) in cave.plants) {
      grass(canvas, p, s);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CavernPainter old) =>
      coast != old.coast ||
      cave != old.cave ||
      grain != old.grain ||
      view.scale != old.view.scale ||
      view.origin != old.view.origin;
}

/// The opaque material sprites sit between the wall and its exposed rim.
class RockLips extends CustomPainter {
  const RockLips(this.cave, this.view, {this.grain});
  final Cavern cave;
  final ChamberView view;
  final ui.Image? grain;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    view.transform(canvas);
    final ink = _rockInk(grain);
    canvas.drawPath(cave.lips, ink);
    canvas.drawPath(cave.retainingRock, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(RockLips old) =>
      old.cave != cave ||
      old.grain != grain ||
      old.view.scale != view.scale ||
      old.view.origin != view.origin;
}
