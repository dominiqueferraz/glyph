import 'dart:ui' show Size, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/shaft.dart';

// Gale encloses its passage. Tanks can support interior rock that is
// separate from the outer pumice in the drawing but fixed in the simulation.
int galeOutlines(List<String> grid) {
  final rock = {
    for (final (y, row) in grid.indexed)
      for (var x = 0; x < row.length; x++)
        if (row[x] == '#') (x, y),
  };
  var outlines = 2; // Outer wall and the passage inside it.
  while (rock.isNotEmpty) {
    final pending = [rock.first];
    var exterior = false;
    while (pending.isNotEmpty) {
      final cell = pending.removeLast();
      if (!rock.remove(cell)) continue;
      final (x, y) = cell;
      if (x == 0 ||
          y == 0 ||
          x == grid.first.length - 1 ||
          y == grid.length - 1) {
        exterior = true;
      }
      pending.addAll([(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]);
    }
    if (!exterior) outlines++;
  }
  return outlines;
}

void main() {
  test('the outline rejects a rock island', () {
    expect(
      () => Cavern(['##.##', '#...#', '#.#.#', '#...#'], 17),
      throwsArgumentError,
    );
  });

  test('Three Chimneys seals every way out and has three separate mouths', () {
    const level = Level.threeChimneys;
    final run = Attempt(level);
    final cave = Cavern.forLevel(level);
    expect((run.x, run.y), (5.5, 5.5));
    expect(run.openAir(4, 5), isTrue);
    expect(run.openAir(4, 6), isFalse);
    expect(run.openAir(4, 3), isFalse);
    expect(run.clear, isFalse);
    expect(cave.lights, hasLength(3));
    for (var c = 0; c < level.grid.first.length; c++) {
      final open = const [0, 2, 4].contains(c);
      expect(run.isOutlet(c), open);
      if (open) {
        final light = cave.lightAt(c);
        expect(light.dx, 470 + (c + .5 - level.grid.first.length / 2) * 144);
        expect(cave.rock.contains(light), isFalse);
      }
    }
    for (final c in [1, 3]) {
      for (var row = 0; row < 6; row++) {
        expect(run.walls[row][c], isTrue);
      }
    }
  });

  test(
    'unequal solid margins on all four sides do not move or resize play',
    () {
      const size = Size(390, 640);
      final plain = ChamberView(size, ['..', 'P.', '.I']);
      final padded = ChamberView(size, [
        '#####',
        '#####',
        '##..#',
        '##P.#',
        '##.I#',
        '#####',
      ]);
      expect(padded.cell, closeTo(plain.cell, .001));
      expect(
        (padded.position(2, 2) - plain.position(0, 0)).distance,
        lessThan(.001),
      );
      expect(
        (padded.position(4, 5) - plain.position(2, 3)).distance,
        lessThan(.001),
      );
    },
  );

  for (final level in Level.values) {
    test('${level.title} centres the complete route between the bars', () {
      final cave = Cavern.forLevel(level);
      for (final size in const [
        Size(320, 399),
        Size(390, 606),
        Size(430, 760),
      ]) {
        final view = ChamberView(size, level.grid);
        Rect? bounds;
        for (final (y, row) in level.grid.indexed) {
          for (var x = 0; x < row.length; x++) {
            if (row[x] == '#') continue;
            final cell = Rect.fromCenter(
              center: view.position(x + .5, y + .5),
              width: view.cell,
              height: view.cell,
            );
            bounds = bounds?.expandToInclude(cell) ?? cell;
          }
        }
        final cells = bounds!;
        final route = cave.lights.fold<Rect>(cells, (rect, light) {
          return rect.expandToInclude(
            Rect.fromCircle(
              center: view.at(light.dx, light.dy),
              radius: Cavern.lightRadius * view.scale,
            ),
          );
        });
        expect(route.left, closeTo(size.width - route.right, .01));
        expect(route.top, closeTo(size.height - route.bottom, .01));
        expect(route.left, greaterThan(0));
        expect(route.top, greaterThan(0));
        if (level.index < 4) {
          expect(size.height - route.bottom, greaterThanOrEqualTo(66));
        }
      }
    });
    final wall = switch (level.form) {
      NibForm.frost => 'continuous banks between open exit tunnels',
      NibForm.spark => 'separate steel panels',
      NibForm.lodestone => 'an enclosed magnetite passage',
      NibForm.gale => 'an enclosed pumice passage',
      _ => 'one rock mass',
    };
    test('${level.title} has $wall and supported starting cells', () {
      final run = Attempt(level);
      final grid = level.grid;
      final cave = Cavern.forLevel(level);
      final outlines = switch (level.form) {
        // Each outward tunnel cuts the background all the way to the frame.
        NibForm.frost => level.outlets.length,
        NibForm.spark => '#'.allMatches(grid.join()).length,
        NibForm.lodestone || NibForm.gale => galeOutlines(grid),
        _ => 1,
      };
      expect(cave.rock.computeMetrics().length, outlines);
      expect(run.spillRisks, isEmpty);
      for (final entry in run.banks.entries) {
        final (x, y) = entry.key;
        final base = Offset(
          470 + (x - grid.first.length / 2) * 144,
          370 + (y + 1) * 144.0,
        );
        for (final h in [0.0, .5, .95]) {
          expect(
            cave.retainingRock.contains(
              base.translate(0, -h * entry.value * 144),
            ),
            isTrue,
            reason:
                'The wall at ($x,$y) must reach from the bed to the liquid surface',
          );
        }
        expect(
          cave.rock.contains(base.translate(-4, 4)) ||
              cave.rock.contains(base.translate(4, 4)) ||
              // A fixed thermal cell can form the bed under a bank.
              run.sources.any(
                (s) =>
                    !s.isLava &&
                    s.row == y + 1 &&
                    (s.column == x - 1 || s.column == x),
              ) ||
              run.banks[(x, y + 1)] == 1,
          isTrue,
        );
      }
      for (final b in run.bodies.where((b) => b.solid)) {
        expect(
          run.attached(b),
          run.hasProperty(b, Property.needsAttachment),
          reason: '${b.column}, ${b.row}',
        );
      }
      bool rock(int x, int y) =>
          x < 0 ||
          x >= grid.first.length ||
          y >= grid.length ||
          y < 0 && level.outlets.isNotEmpty ||
          y >= 0 && grid[y][x] == '#';
      final origin = Offset(470 - grid.first.length * 72.0, 370);
      for (final (y, row) in grid.indexed) {
        for (final (x, cell) in row.split('').indexed) {
          final centre = origin + Offset(144.0 * x + 72, 144.0 * y + 72);
          expect(cave.rock.contains(centre), cell == '#');
          expect(cave.lips.contains(centre), isFalse);
          if ('<>v^↑←→↓'.contains(cell)) {
            final p = level.outlets.singleWhere((p) => p.x == x && p.y == y);
            expect(cave.rock.contains(cave.openings[p]!), isFalse);
            continue;
          }
          if (level.spark) {
            final fixed = '#MCKOrRDHBTWSFnaefghjkAå»«øÜüößñ'.contains(cell);
            expect(run.walls[y][x], fixed);
            expect(run.hasProperty((x, y), Property.heavy), fixed);
            expect(
              run.hasProperty((x, y), Property.electrical),
              '#CKOrRSnefhkAå»«ü'.contains(cell) ||
                  cell == 'Ü' && 'öß'.contains(grid[y + 1][x]),
            );
            if ('JVbcd'.contains(cell)) expect(run.walls[y + 1][x], isTrue);
            continue;
          }
          if ('.#P'.contains(cell)) continue;
          if ('HFK'.contains(cell)) {
            expect(
              rock(x - 1, y) ||
                  rock(x + 1, y) ||
                  rock(x, y - 1) ||
                  rock(x, y + 1),
              isTrue,
              reason: 'Conductor at ($x,$y) needs a rock face',
            );
          }
          if (level.frost && cell == '_') {
            // The empty bed can drain into the next connected square once
            // the timber gives way. Check the whole column down to its base.
            var below = y + 1;
            while (below < grid.length &&
                run.bodies.any(
                  (b) => b.column == x && b.row == below && b.sea,
                )) {
              below++;
            }
            expect(run.walls[below][x], isTrue);
          } else if ('Ws_IL'.contains(cell)) {
            expect(
              rock(x, y + 1) || 'LHFKZ'.contains(grid[y + 1][x]),
              isTrue,
              reason: 'No bed under $cell at ($x,$y)',
            );
          }
          for (final (dx, dy) in const [(0, -1), (0, 1), (-1, 0), (1, 0)]) {
            if (cell == 'R' && dy != -1) continue;
            final direction = Offset(dx.toDouble(), dy.toDouble());
            expect(
              cave.lips.contains(centre + direction * 69),
              rock(x + dx, y + dy),
              reason: '$cell ($x,$y) side ($dx,$dy)',
            );
            expect(
              cave.lips.contains(centre + direction * 57),
              cell == 'R' && dy == -1 && rock(x, y - 1),
            );
          }
        }
      }
    });
  }

  Body rope(int x, int y) => Body(
    x,
    y,
    property: Property.flammable,
    heatLimit: 4,
    mass: 2,
    batches: 8,
    hangs: true,
  );
  HeatEngine shaft(List<Body> bodies) => HeatEngine(
    x: 3.5,
    y: 6.5,
    startingHeat: 10,
    capacity: 10,
    walls: [
      [true, true, false, false],
      for (var i = 0; i < 6; i++) [true, false, false, false],
    ],
    exitLeft: 3,
    exitRight: 4,
    bodies: bodies,
    program: [],
  );

  test('a side wall cannot hold a cut rope or a diagonal neighbour', () {
    final top = rope(1, 1),
        link = rope(1, 2),
        tail = rope(1, 3),
        diagonal = rope(2, 4);
    final run = shaft([tail, diagonal, link, top]);
    expect(run.attached(tail), isTrue);
    expect(run.attached(diagonal), isFalse);
    expect(run.thermalMounts, {(1, 1): (1, 0), (1, 2): (1, 1), (1, 3): (1, 2)});
    link.received = link.heatLimit;
    while (link.solid && run.step < 60) {
      run.advance();
      expect(tail.top, 3);
    }
    expect(run.attached(tail), isFalse);
    expect(run.thermalMounts, {(1, 1): (1, 0)});
    expect(diagonal.top, greaterThan(4));
    run.advance();
    expect(tail.falling, isTrue);
    for (var i = 0; i < 200; i++) {
      run.advance();
    }
    expect(top.top, 1);
    expect(tail.top, 6);
    expect(diagonal.top, 6);
    expect(tail.falling, isFalse);
  });

  test('a hanging bend stays up until its last ceiling strand burns', () {
    final left = rope(1, 1), right = rope(2, 1), end = rope(2, 2);
    final run = shaft([end, left, right]);
    run.walls[0][2] = true;
    left.received = left.heatLimit;
    for (var i = 0; i < 60; i++) {
      run.advance();
    }
    expect(run.attached(end), isTrue);
    right.received = right.heatLimit;
    for (var i = 0; i < 60; i++) {
      run.advance();
    }
    expect(end.top, greaterThan(2));
  });
}
