import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'bench_banks.dart';
import 'deepworks_test.dart' show advance, marks, run;
import 'thaw_test.dart' show totals;

Body water(int x, int y, {int missing = 0}) => Body(
  x,
  y,
  sea: true,
  property: Property.liquid,
  heatLimit: Body.waterLimit,
  warmup: Body.waterWarmup,
  missing: missing,
);

HeatEngine tank(
  List<Body> cells, {
  List<Rule> rules = const [],
  List<HeatSource> sources = const [],
  Set<(int, int)> sockets = const {},
}) => HeatEngine(
  x: 3.5,
  y: 2.5,
  startingHeat: 0,
  capacity: 12,
  frost: true,
  walls: List.generate(5, (_) => List.filled(7, false)),
  exitLeft: 0,
  exitRight: 0,
  bodies: cells,
  program: rules,
  banks: benchBanks(sources),
  sources: sources,
  sockets: sockets,
);

Body ice(int x, int y) => Body(
  x,
  y,
  sea: true,
  property: Property.meltable,
  heatLimit: 8,
  meltsToWater: true,
);

void main() {
  test('a sea bed or a diagonal is not a mounting for a wall', () {
    final island = ice(2, 2);
    final a = tank(
      [ice(1, 0), ice(1, 1), water(1, 2), island],
      sockets: {(1, 0), (1, 1), (2, 2)},
    );
    expect(a.attached(island), isFalse);
    expect(() => a.validateLayout('Island'), throwsStateError);
  });

  test('breaking the last joint releases ice into water or air', () {
    for (final wet in [true, false]) {
      final neck = ice(2, 2)..received = 7 * quanta;
      final piece = ice(2, 3);
      final a = tank(
        [
          ice(2, 0),
          ice(2, 1),
          neck,
          piece,
          water(2, 4, missing: wet ? 0 : Body.waterLatent),
          water(3, 1),
        ],
        sockets: {(2, 0), (2, 1), (2, 2), (2, 3)},
        rules: [for (final m in marks('GLu AMl 3 3')) m.compile()!],
      );
      expect(a.attached(piece), isTrue);
      advance(a, 1);
      expect(neck.property, Property.liquid);
      expect(a.attached(piece), isFalse);
      if (!wet) neck.missing = Body.waterLatent;
      a.advance();
      expect(piece.detached, isTrue);
      expect(piece.top, wet ? lessThan(3) : greaterThan(3));
      expect(piece.rising, wet);
      expect(piece.falling, !wet);
      final cells = a.bodies.where(
        (b) => b.column == 2 && b.property == Property.liquid,
      );
      expect(
        cells.fold<int>(0, (n, b) => n + b.liquidUnits),
        wet ? 2 * Body.waterLatent : 0,
      );
      if (wet) {
        advance(a, 3);
        expect(piece.top, lessThan(3));
        expect(
          cells.singleWhere((b) => b.row == 3).liquidDepth,
          greaterThan(0),
        );
        expect(
          cells.fold<double>(0, (n, b) => n + b.displaced),
          closeTo(1, .0001),
        );
      }
    }
  });

  test('a loose piece thaws into the water it now displaces', () {
    final piece = ice(2, 2);
    final upper = water(2, 1);
    final a = tank(
      [upper, piece, water(2, 3), water(3, 1)],
      sockets: {(2, 2)},
      rules: [for (final m in marks('GLu GLu AMl AMl 3')) m.compile()!],
    );
    for (var i = 0; i < HeatEngine.beat - 1; i++) {
      a.advance();
    }
    expect(piece.rising, isTrue);
    expect(upper.displaced, greaterThan(0));
    expect(
      a.bodies
          .where((b) => b.column == 2)
          .map((b) => b.liquidUnits)
          .reduce((a, b) => a + b),
      2 * Body.waterLatent,
    );
    a.advance();
    expect(piece.solid, isFalse);
    final column = a.bodies.where(
      (b) => b.column == 2 && b.property == Property.liquid,
    );
    expect(column, hasLength(3));
    expect(column.map((b) => b.displaced), everyElement(0));
    expect(column.map((b) => b.liquidDepth), everyElement(1));
  });

  test('loose ice settles partly above the connected surface', () {
    final piece = ice(1, 2);
    final a = tank(
      [
        piece,
        for (var x = 0; x < 3; x++)
          for (var y = 0; y < 5; y++)
            if (x != 1 || y != 2)
              water(x, y, missing: y < 2 ? Body.waterLatent : 0),
      ],
      sockets: {(1, 2)},
    );
    final neighbour = a.bodies.singleWhere((b) => b.column == 0 && b.row == 2);
    advance(a, 50);
    expect(piece.top, lessThan(neighbour.faceTop));
    expect(piece.bottom - neighbour.faceTop, closeTo(.92, .0001));
    expect(a.attached(piece), isFalse);
  });

  test('Breakwater releases the central tongue while the ceiling holds', () {
    final a = Attempt(Level.breakwater, marks('GLl Jx AMr'));
    final tip = a.bodies.singleWhere((b) => b.column == 5 && b.row == 5);
    final ceiling = a.bodies.singleWhere((b) => b.column == 5 && b.row == 0);
    expect(a.attached(tip), isTrue);
    advance(a, 31);
    expect(a.attached(ceiling), isTrue);
    expect(ceiling.top, 0);
    expect(a.attached(tip), isFalse);
    expect(tip.solid, isFalse);
    expect(tip.top, 5);
    expect(tip.property, Property.liquid);
    advance(a, 100);
    expect(a.escapedThrough?.dx, 1);
  });

  test('displacing a full square still gives buoyancy on the first step', () {
    for (final mass in [.38, 2.0]) {
      final block = Body(
        1,
        2,
        property: Property.loose,
        heatLimit: 24,
        free: true,
        mass: mass,
      );
      final middle = water(1, 2, missing: Body.waterLatent);
      final a = tank([water(1, 1), middle, water(1, 3), block]);
      expect(middle.liquidUnits, 0);
      expect(middle.displaced, 1);
      a.advance();
      expect(block.top, mass < 1 ? lessThan(2) : greaterThan(2));
    }
  });

  test('ice outnumbers fixed rock in every Frost maze', () {
    final coast = Level.values.where((l) => l.frost);
    expect(coast, hasLength(50));
    final mouths = coast.expand((l) => l.outlets.map((p) => l.grid[p.y][p.x]));
    expect(mouths, containsAll(['<', '>', '^', 'v', '←', '→', '↑', '↓']));
    for (final level in coast) {
      final layout = level.grid.join();
      if (level == Level.kilnMouth || level == Level.doubleWash) {
        // Dry starts with catch beds along the lower passage.
        expect('P'.allMatches(layout), hasLength(1));
        expect(layout, isNot(contains('p')));
        final run = Attempt(level);
        for (final (y, row) in level.grid.indexed) {
          for (final (x, tile) in row.split('').indexed) {
            if (!'_PS'.contains(tile)) continue;
            final bed = run.waters.singleWhere(
              (b) => b.row == y && b.column == x,
            );
            if (y >= 3 || tile == 'P') expect(bed.liquidDepth, 0);
          }
        }
        expect(
          run.waters.any((b) => b.liquidDepth > 0),
          level == Level.doubleWash,
        );
      } else if (level == Level.twinBells) {
        expect(layout, isNot(contains(RegExp(r'[.pWws]'))));
        expect('P'.allMatches(layout), hasLength(1));
        final beds = Attempt(level).waters;
        expect(beds, hasLength(7));
        expect(beds.every((bed) => bed.liquidDepth == 0), isTrue);
      } else {
        expect(
          layout,
          isNot(contains(RegExp(r'[.PWw_s]'))),
          reason: level.title,
        );
        expect('p'.allMatches(layout), hasLength(1), reason: level.title);
      }
      expect(level.outlets, isNotEmpty);
      expect(
        level.outlets.every((p) => '↑↓←→^v<>'.contains(level.grid[p.y][p.x])),
        isTrue,
      );

      final ice = 'i'.allMatches(layout).length;
      final rock = '#'.allMatches(layout).length;
      expect(ice, greaterThan(rock), reason: level.title);
      expect(level.banks, isEmpty);
      final run = Attempt(level);
      expect(run.waters.every((b) => b.sea), isTrue, reason: level.title);
      final grid = level.grid;
      for (final (y, row) in grid.indexed) {
        for (var x = 0; x < row.length; x++) {
          if (y == 0 || y == grid.length - 1 || x == 0 || x == row.length - 1) {
            expect(
              '~pb'.contains(row[x]),
              isFalse,
              reason: '${level.title} ($x,$y)',
            );
          }
          if (!'i↑↓←→'.contains(row[x])) continue;
          final wall = run.bodies.singleWhere(
            (b) => b.column == x && b.row == y,
          );
          expect(run.hasProperty(wall, Property.meltable), isTrue);
          expect(wall.meltsToWater, isTrue);
          expect(run.canPass(wall), isFalse);
        }
      }
      if (level.index < Level.buoyancy.index) {
        expect(layout.contains('B'), level.coast == CoastSetting.frozenWreck);
      }
      // The shelf has two double reservoirs and two single-cell cups.
      final lava = run.sources.where((s) => s.isLava);
      expect(
        lava,
        hasLength(switch (level) {
          Level.shortPool || Level.breakwater => 1,
          _ when level.coast == CoastSetting.volcanicShelf => 2,
          _ => 0,
        }),
        reason: level.title,
      );
    }
  });

  test(
    'scooping at depth lowers only the shared surface and a drop refills it',
    () {
      final a = Attempt(Level.coldSpark, marks('Cd Cd 2 D 3 3'));
      final (energy, mass) = totals(a);
      advance(a, 1);
      expect(a.cargo!.volume, .5);
      final surface = a.waters.where((b) => b.row == 1);
      expect(surface.fold<double>(0, (n, b) => n + b.gap), closeTo(.5, 1e-7));
      expect(a.waters.where((b) => b.row > 1).every((b) => b.gap == 0), isTrue);
      expect(a.waters.first.basin, unorderedEquals(a.waters));
      advance(a, 4);
      expect(a.cargo, isNull);
      expect(a.released, isEmpty);
      expect(a.waters.every((b) => b.gap == 0), isTrue);
      expect(totals(a).$2, closeTo(mass, 1e-7));
      expect(totals(a).$1, closeTo(energy, 1e-7));
    },
  );

  test('a thin shelf isolates the lower volume until the same shelf thaws', () {
    final stack = [for (int y = 0; y < 5; y++) water(3, y)];
    final a = tank(
      stack,
      rules: [
        const Rule(Property.liquid, Spell.down, action: HeatAction.give),
        const Rule(Property.liquid, Spell.down, action: PhysicalAction.wait1),
        const Rule(Property.liquid, Spell.down, action: HeatAction.take),
      ],
    );
    expect(stack.first.basin, hasLength(5));
    advance(a, 1);
    expect(stack[3].iceDepth, .5);
    expect(stack[3].basin, hasLength(4));
    expect(stack.last.basin.single, same(stack.last));
    advance(a, 1);
    expect(stack[3].iceDepth, 0);
    expect(stack.first.basin, hasLength(5));
  });

  test('a shared bed communicates around a rock but never across a corner', () {
    final bed = [
      water(0, 0, missing: Body.waterLatent),
      water(0, 1),
      water(1, 1),
      water(2, 1),
      water(2, 0),
    ];
    final corner = water(3, 2);
    tank([...bed, corner]);
    expect(bed.first.basin, hasLength(5));
    expect(bed.first.gap, .5);
    expect(bed.last.gap, .5);
    expect(corner.basin.single, same(corner));
    expect(corner.gap, 0);
  });

  test('a rising bubble displaces water, hits an ice ceiling and condenses locally', () {
    final a = Attempt(Level.coldSpark, [
      ...marks('GLu GLu'),
      for (var i = 0; i < 2; i++)
        const Inscription.assembled((
          action: HeatAction.take,
          source: null,
          target: Property.liquid,
          reach: Spell.down,
        )),
      ...marks('3 3 3 3'),
    ]);
    final (energy, mass) = totals(a);
    advance(a, 1);
    final below = a.bodies.singleWhere((b) => b.column == 4 && b.row == 6);
    final middle = a.bodies.singleWhere((b) => b.column == 4 && b.row == 5);
    expect(below.displaced, .25);
    expect(below.liquidDepth, .75);
    expect(a.mist, hasLength(4));
    var rose = false;
    for (var i = 0; i < 235 && a.mist.isNotEmpty; i++) {
      a.advance();
      if (middle.displaced == .25) {
        rose = true;
        expect(below.liquidDepth, 1);
      }
      expect(a.waters.every((b) => b.gap == 0), isTrue);
      expect(a.mist.every((p) => p.y >= 5), isTrue);
      final (e, m) = totals(a);
      expect(e, closeTo(energy, 1e-7));
      expect(m, closeTo(mass, 1e-7));
    }
    expect(rose, isTrue);
    expect(a.mist, isEmpty);
    expect(middle.returned, 4 * quanta);
    expect(middle.liquidDepth, 1);
    // Continue through later cycles. A second boil can expose a low
    // shelf before the last bubble condenses and covers it again.
    for (var i = 0; i < 1200 && a.outcome == null; i++) {
      a.advance();
      expect(totals(a).$2, closeTo(mass, 1e-7));
      expect(totals(a).$1, closeTo(energy, 1e-7));
    }
  });

  test('granite displaces its volume and water fills the vacated bed', () {
    final a = Attempt(Level.letItSink, marks('GLl Pr AMr AMr 2'));
    final initial = totals(a);
    final bed = a.waters.singleWhere((b) => b.column == 4 && b.row == 4);
    expect(bed.liquidDepth, 0);
    expect(bed.displaced, 1);
    for (var i = 0; i < 432; i++) {
      a.advance();
      expect(totals(a).$2, closeTo(initial.$2, 1e-7));
      expect(
        a.waters.fold<double>(0, (n, b) => n + b.displaced),
        closeTo(1, 1e-4),
      );
    }
    expect(bed.liquidDepth, 1);
  });

  test(
    'a connected lava reserve shares extraction while separated lava stays hot',
    () {
      final sources = [
        for (final x in [1, 2, 3, 5]) HeatSource.lava(x, 4, supply: 30),
      ];
      final a = tank([], sources: sources);
      sources.first.supplied = 6 * quanta;
      advance(a, 1);
      expect(a.connectedTo(sources.first), hasLength(3));
      expect(sources.map((s) => s.heat ~/ quanta), [28, 28, 28, 30]);
      expect(sources.first.supplied, 6 * quanta);
      expect(sources.last.supplied, 0);
    },
  );

  test('burning the middle timber breaks the connection and releases the cantilever', () {
    final beam = [
      for (int x = 0; x < 3; x++)
        Body(
          x,
          1,
          property: Property.flammable,
          heatLimit: 12,
          mass: 42,
          batches: 4,
          chemicalHeat: 24,
          residue: .05,
          flameShare: .7,
        ),
    ];
    final a = tank(beam, sockets: {(0, 1), (1, 1), (2, 1)});
    expect(a.connectedTo(beam.last), hasLength(3));
    expect(a.attached(beam.last), isTrue);
    beam[1].received = beam[1].heatLimit;
    advance(a, 1);
    expect(beam[1].solid, isFalse);
    expect(beam.first.received, greaterThan(0));
    expect(beam.last.received, greaterThan(0));
    expect(a.connectedTo(beam.first).single, same(beam.first));
    expect(a.attached(beam.first), isTrue);
    expect(a.attached(beam.last), isFalse);
    advance(a, 1);
    expect(beam.last.top, greaterThan(1));
  });

  test('burning through the wreck opens a flooded shortcut under the arch', () {
    final direct = Attempt(Level.foothold, marks('GLu JH AFr AFr'));
    final beam = direct.bodies.singleWhere((b) => b.column == 4 && b.row == 5);
    final before = totals(direct);
    expect(beam.property, Property.flammable);
    while (beam.solid && direct.step < 600 && direct.outcome == null) {
      direct.advance();
    }
    expect(beam.property, Property.liquid);
    expect(beam.liquidDepth, greaterThan(0));
    expect(totals(direct).$2, closeTo(before.$2, 1e-7));
    final over = run(Level.foothold, 'GLu GLl AF AFr');
    expect(over.outcome, Outcome.escaped);
    expect(
      over.bodies.singleWhere((b) => b.column == 4 && b.row == 5).solid,
      isTrue,
    );
  });

  test('the flax chimney and ice passage lead to different exits', () {
    for (final (code, dx, dy) in [('GLu AMr', 1, 0), ('GLz TLFu', 0, -1)]) {
      final a = run(Level.tradingPlaces, code);
      expect(a.outcome, Outcome.escaped);
      expect((a.escapedThrough!.dx, a.escapedThrough!.dy), (dx, dy));
    }
  });
}
