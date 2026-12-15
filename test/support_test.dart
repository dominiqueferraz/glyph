import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/shaft.dart';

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
    final cave = Cavern(level.grid, level.seed);
    final x = run.x.floor(), y = run.y.floor();
    // Verify the physical neighbours before the empty-program check runs.
    for (final (dx, dy) in const [(0, -1), (1, 0), (0, 1), (-1, 0)]) {
      expect(run.openAir(x + dx, y + dy), isFalse);
    }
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
      for (var row = 0; row < y; row++) {
        expect(run.walls[row][c], isTrue);
      }
    }
  });

  for (final level in Level.values) {
    test('${level.title} has one rock mass and supported starting cells', () {
      final run = Attempt(level);
      final grid = level.grid;
      final cave = Cavern(grid, level.seed);
      expect(cave.rock.computeMetrics().length, 1);
      for (final b in run.bodies.where((b) => b.solid)) {
        expect(run.attached(b), isTrue, reason: '${b.column}, ${b.row}');
      }
      bool rock(int x, int y) =>
          x < 0 ||
          x >= grid.first.length ||
          y >= grid.length ||
          y >= 0 && grid[y][x] == '#';
      final origin = Offset(470 - grid.first.length * 72.0, 370);
      for (final (y, row) in grid.indexed) {
        for (final (x, cell) in row.split('').indexed) {
          final centre = origin + Offset(144.0 * x + 72, 144.0 * y + 72);
          expect(cave.rock.contains(centre), cell == '#');
          expect(cave.lips.contains(centre), isFalse);
          if ('.#P'.contains(cell)) continue;
          if ('HF'.contains(cell)) {
            expect(
              rock(x - 1, y) ||
                  rock(x + 1, y) ||
                  rock(x, y - 1) ||
                  rock(x, y + 1),
              isTrue,
              reason: 'Iron at ($x,$y) needs a rock face',
            );
          }
          if ('Ws_IL'.contains(cell)) {
            expect(
              rock(x, y + 1) || 'LHF'.contains(grid[y + 1][x]),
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
            expect(cave.lips.contains(centre + direction * 57), isFalse);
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
    link.received = link.heatLimit;
    while (link.solid && run.step < 60) {
      run.advance();
      expect(tail.top, 3);
    }
    expect(run.attached(tail), isFalse);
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
