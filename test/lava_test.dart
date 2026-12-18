import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/containment.dart';
import 'package:glyph/inspection.dart';
import 'package:glyph/shaft.dart';

HeatEngine shaft(List<HeatSource> lava, {List<Body> bodies = const []}) =>
    HeatEngine(
      x: 3.5,
      y: 6.5,
      startingHeat: 10,
      capacity: 10,
      walls: [
        for (var row = 0; row < 7; row++) [true, row == 6, false, false],
      ],
      exitLeft: 3,
      exitRight: 4,
      sockets: {for (final b in bodies) (b.column, b.row)},
      bodies: bodies,
      sources: lava,
      program: const [],
    );

void main() {
  test('a sound floor does not close an exposed side', () {
    final lava = HeatSource.lava(1, 5, supply: 30);
    final run = shaft([lava]);
    expect(run.hasProperty(lava, Property.spillable), isTrue);
    expect(
      run.hasProperty(HeatSource(1, 5, supply: 30), Property.spillable),
      isFalse,
    );
    expect(Property.heatTargets, isNot(contains(Property.spillable)));
    expect(run.spillRisks, [(column: 1, row: 5, face: 'right')]);
    run.walls[5][2] = true;
    expect(run.spillRisks, isEmpty);
    run.walls[5][0] = false;
    expect(run.spillRisks, [(column: 1, row: 5, face: 'left')]);
    run.walls[6][1] = false;
    expect(run.spillRisks.map((risk) => risk.face), ['left', 'bottom']);
  });

  test('containers use the terrain and never divide adjacent lava', () {
    expect(containerWalls(['#LL#', '####']), isEmpty);
    expect(containerWalls(['.LL.', '####']), {(1, 0): 1.0, (3, 0): 1.0});
    expect(containerWalls(['#L.', '#L.', '###']), {(2, 0): 1.0, (2, 1): 1.0});
    expect(containerWalls(['.L.', '...']), isEmpty);
    expect(
      containerWalls(['#I__P', '#####'])[(4, 0)],
      inInclusiveRange(1 / 3, .4),
    );
    expect(containerWalls(['#W.R', '####']), {(2, 0): 1.0});
    expect(containerWalls(['MWWD']), {(1, 0): 1.0, (3, 0): 1.0});
  });

  test('water is spillable only while present, even below a passable gap', () {
    final pool = Body(
      1,
      5,
      property: Property.liquid,
      heatLimit: 16,
      missing: 12 * quanta,
    );
    final run = shaft([], bodies: [pool]);
    expect(pool.passable, isTrue);
    expect(run.spillRisks.single.face, 'right');
    expect(run.hasProperty(pool, Property.spillable), isTrue);
    pool.missing = 16 * quanta;
    expect(run.hasProperty(pool, Property.spillable), isFalse);
    expect(run.spillRisks, isEmpty);
  });

  test('the inspector names the qualifier on liquid cells', () {
    final run = Attempt(Level.siphon);
    for (final cell in [...run.sources, ...run.waters]) {
      expect(inspectItem(run, cell).state, contains('Spillable'));
    }
    expect(
      inspectItem(run, run.panes.first).state,
      isNot(contains('Spillable')),
    );
  });

  test('inspection distinguishes the two cells of a vertical stack', () {
    final run = Attempt(Level.frozenSill);
    expect(run.sources.map((s) => nameOf(run, s)), [
      'Upper lava',
      'Lower lava',
    ]);
  });

  test('a side wall cannot hold lava, and stacked cells stay distinct', () {
    final upper = HeatSource.lava(1, 1, supply: 30);
    final lower = HeatSource.lava(1, 2, supply: 30);
    final run = shaft([upper, lower]);
    run.walls[4][2] = run.walls[5][2] = true;
    run.advance();
    expect(lower.falling, isTrue);
    expect(upper.top, greaterThan(1));
    for (var i = 0; i < 3 * HeatEngine.hz; i++) {
      run.advance();
      expect(upper.bottom, lessThanOrEqualTo(lower.top + 1e-9));
      expect(lower.bottom, lessThanOrEqualTo(6));
      expect(upper.remaining + lower.remaining, 60 * quanta);
    }
    expect((upper.top, lower.top), (4, 5));
    expect(run.openAir(1, 1), isTrue);
    expect(run.openAir(1, 2), isTrue);
    expect(run.openAir(1, 4), isFalse);
    expect(run.openAir(1, 5), isFalse);
    expect(upper.falling || lower.falling, isFalse);
  });

  test('lava follows a burned support down and heats its new neighbour', () {
    final lava = HeatSource.lava(1, 1, supply: 30);
    final timber = Body(
      1,
      2,
      property: Property.flammable,
      heatLimit: 12,
      mass: 2,
      batches: 8,
    )..received = 12 * quanta;
    final pane = Body(2, 5, property: Property.meltable, heatLimit: 32);
    final run = shaft([lava], bodies: [timber, pane]);
    run.walls[1][2] = run.walls[6][2] = true;
    for (var i = 0; i < 60 && timber.solid; i++) {
      run.advance();
      expect(lava.top, 1);
    }
    expect(timber.solid, isFalse);
    expect(pane.heat, 0);
    run.advance();
    expect(lava.falling, isTrue);
    for (var i = 0; i < 3 * HeatEngine.hz; i++) {
      run.advance();
    }
    expect(lava.top, 5);
    expect(lava.falling, isFalse);
    expect(run.openAir(1, 1), isTrue);
    expect(pane.conducted, greaterThan(0));
    expect(lava.remaining + pane.heat, 30 * quanta);
  });

  test('a falling source stops supplying Nearby after leaving the 3×3', () {
    final lava = HeatSource.lava(2, 1, supply: 30);
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 32);
    final run = HeatEngine(
      x: 1.5,
      y: 1.82,
      startingHeat: 10,
      capacity: 10,
      walls: List.generate(7, (y) => [y == 0, false, false, false]),
      sockets: const {(1, 0)},
      exitLeft: 1,
      exitRight: 2,
      bodies: [pane],
      sources: [lava],
      program: const [
        Rule(
          Property.meltable,
          Spell.nearby,
          action: HeatAction.transfer,
          source: Property.hot,
        ),
      ],
    );
    int? suppliedOnLeaving;
    while (run.outcome == null && run.step < 4 * HeatEngine.hz) {
      run.advance();
      if (lava.row > run.y.floor() + 1) {
        suppliedOnLeaving ??= lava.supplied;
        expect(lava.supplied, suppliedOnLeaving);
      }
    }
    expect(suppliedOnLeaving, greaterThan(0));
    expect(lava.top, 6);
    expect(run.outcome, Outcome.stalled);
    expect(run.stallReason, StallReason.outOfReach);
    expect(run.heat, 10);
    expect(pane.heat, lava.supplied);
  });

  for (final level in Level.values.where(
    (l) => l.grid.any((row) => row.contains('L')),
  )) {
    test('${level.title} starts with every lava column on a bed', () {
      final run = Attempt(level);
      final lava = run.sources.where((s) => s.isLava).toList();
      expect(lava, isNotEmpty);
      for (final cell in lava) {
        var row = cell.row + 1;
        while (row < run.grid.length && run.grid[row][cell.column] == 'L') {
          row++;
        }
        expect(
          row == run.grid.length || '#HF'.contains(run.grid[row][cell.column]),
          isTrue,
          reason:
              'Lava at (${cell.column}, ${cell.row}) needs support directly below',
        );
      }
    });
  }
}
