import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'bench_banks.dart';
import 'thaw_test.dart' show totals;

// Each word denotes one editor slot. Uppercase gives the operation,
// lowercase selects a reach, and a digit is a fixed Wait.
Inscription glyph(String code) {
  // P/L mean Loose, PA/LA mean Loose or Heavy. C means Pick up Loose.
  // PI/LI select Electrical, PE/LE select Loose + Electrical.
  // T takes two letters, donor then recipient. An optional direction follows.
  const heat = {
    'L': Property.liquid,
    'H': Property.hot,
    'F': Property.flammable,
    'W': Property.wetFlammable,
    'M': Property.meltable,
  };
  // Two-letter resource codes name the actual glyph action and target.
  // G gives, A takes, and L/M/F/H stand for Liquid/Meltable/Flammable/Hot.
  final explicit = code.startsWith('G') || code.startsWith('A');
  final transfer = code.startsWith('T');
  final GlyphAction op = switch (code[0]) {
    'W' || 'K' || 'F' || 'A' => HeatAction.take,
    'G' => HeatAction.give,
    'T' => HeatAction.transfer,
    'M' || 'B' || 'Q' => HeatAction.give,
    'J' => PhysicalAction.bind,
    'P' => PhysicalAction.push,
    'L' => PhysicalAction.pull,
    'C' => PhysicalAction.pickUp,
    'D' => PhysicalAction.drop,
    '1' => PhysicalAction.wait1,
    '2' => PhysicalAction.wait2,
    '3' => PhysicalAction.wait3,
    _ => throw ArgumentError(code),
  };
  return Inscription.assembled((
    action: op,
    source: transfer ? heat[code[1]] : null,
    target: switch (code[0]) {
      'G' || 'A' => code[1] == 'L' ? Property.liquid : heat[code[1]]!,
      'K' => code.startsWith('KH') ? Property.hot : Property.liquid,
      'F' => Property.meltable,
      'C' => Property.loose,
      'P' || 'L' when code.contains('A') => Property.looseOrHeavy,
      'P' || 'L' when code.contains('W') => Property.looseWet,
      'P' || 'L' when code.contains('I') => Property.electrical,
      'P' || 'L' when code.contains('E') => Property.looseElectrical,
      'J' || 'P' || 'L' when code.contains('H') => Property.heavy,
      'J' || 'P' || 'L' => Property.loose,
      'T' => heat[code[2]],
      'M' => Property.meltable,
      'B' => Property.flammable,
      'Q' => Property.chargeable,
      'W' => Property.charged,
      _ => null,
    },
    reach: op is PhysicalAction && !op.needsReach
        ? null
        : switch (code.substring(
            transfer
                ? 3
                : explicit ||
                      code.contains('H') ||
                      code.contains('E') ||
                      code.contains('I') ||
                      code.startsWith('PA') ||
                      code.startsWith('LA') ||
                      code.startsWith('PW') ||
                      code.startsWith('LW')
                ? 2
                : 1,
          )) {
            'r' => Spell.right,
            'l' => Spell.left,
            'u' => Spell.up,
            'd' => Spell.down,
            'z' => Spell.downLeft,
            'c' => Spell.downRight,
            'x' => Spell.nearby,
            'q' => Spell.upLeft,
            'e' => Spell.upRight,
            '' => Spell.ahead,
            _ => throw ArgumentError(code),
          },
  ));
}

List<Inscription> marks(String code) =>
    code.isEmpty ? [] : code.split(' ').map(glyph).toList();

void advance(HeatEngine a, int beats) {
  final end = a.step + beats * HeatEngine.beat;
  while (a.outcome == null && a.step < end) {
    a.advance();
  }
}

Attempt run(Level level, String program) {
  final a = Attempt(level, marks(program));
  advance(a, 200);
  return a;
}

// Check the ledger at every beat and on the exit step. A coating of
// molten glass adds inertia but does not occupy the cargo compartment.
Attempt checkedRun(Level level, String program) {
  final a = Attempt(level, marks(program));
  final (energy, mass) = totals(a);
  for (var i = 0; i < 200 && a.outcome == null; i++) {
    advance(a, 1);
    final reason = '$program at step ${a.step}';
    final now = totals(a);
    expect(now.$1, closeTo(energy, 1e-7), reason: 'heat $reason');
    expect(now.$2, closeTo(mass, 1e-7), reason: 'mass $reason');
    expect(a.cargo?.mass ?? 0, lessThanOrEqualTo(.5 + 1e-9), reason: reason);
    expect(a.cargo?.volume ?? 0, lessThanOrEqualTo(.5 + 1e-9), reason: reason);
    for (final b in a.bodies.where((b) => b.poreCapacity > 0)) {
      expect(b.boundWater, inInclusiveRange(0, b.poreCapacity), reason: reason);
    }
  }
  return a;
}

// No exits or flight target. Measure the change on the exact cast step.
HeatEngine bench(List<Body> pieces, String code, {bool wall = false}) {
  final a = HeatEngine(
    x: 2.5,
    y: 2.5,
    startingHeat: 12,
    capacity: 12,
    walls: List.generate(
      4,
      (y) => List.generate(6, (x) => y == 3 || wall && y == 2 && x == 3),
    ),
    exitLeft: 0,
    exitRight: 0,
    banks: benchBanks(pieces),
    bodies: pieces,
    program: [for (final mark in marks(code)) mark.compile()!],
  );
  advance(a, 1);
  return a;
}

Body block(double mass, {double bulk = 1}) => Body(
  3,
  2,
  property: Property.loose,
  heatLimit: 12,
  free: true,
  mass: mass,
  bulk: bulk,
);

const north = (0, -1), south = (0, 1), west = (-1, 0), east = (1, 0);
const routes = {
  Level.corkLift: {'PAr': north, 'PAl PAr': north},
  Level.interval: {'PAl 2': west, 'Pl': west},
  Level.kickoff: {'PAr 3 Cr': east, 'B Cr': east, 'B PAl Cr': east},
  Level.drawbridge: {'LAc': east, 'LAc 3': east},
  Level.elbow: {'Md 3 LAu': south, 'Bz': south},
  Level.lastGrain: {'Cl': west, 'Bq': west},
  Level.drySpan: {'LAr Mx 3 Cd': south, 'Cd B': south},
  Level.spillway: {'Cz 2 D': south, 'Cz 2 LAr D': south},
  Level.counterweight: {'Cr PAl 2 LAl D Bc': east, 'Cr Be': north},
  Level.undercroft: {'Mx 2 LAu': west, 'PAl 3 Mx': south, 'Mx PAx': west},
  Level.rainRoom: {'Cd Bd': south, 'Br Cr': east, 'Br PAx Cr LA': east},
  Level.skatingHall: {
    'Cz D': west,
    'Bu M': north,
    'Cd 1 PAl B': west,
    'Cd Bu M': north,
  },
  Level.copperTree: {'Mc Cr': east, 'Ml Cd': south},
  Level.cathedral: {
    'THMx AHe Mu': north,
    'Cl Bl': west,
    'Cr Br': east,
    'Cz D Cd': south,
  },
};

void main() {
  test('The Interval rewards two beats between actual pushes', () {
    for (final code in ['PA 2', 'B B', 'P', 'PA', 'ALx ALx ALx B']) {
      expect(
        run(Level.interval, code).outcome,
        isNot(Outcome.escaped),
        reason: code,
      );
    }
    for (final code in ['Pl', 'PAl 3', 'PAl 2']) {
      final a = run(Level.interval, code);
      expect(a.score(null)!.record.discovery, code == 'PAl 2', reason: code);
    }
  });

  test('two Gives in one beat overcome cooling in The Kickoff', () {
    final single = Attempt(Level.kickoff, marks('Br Cr'));
    final pair = Attempt(Level.kickoff, marks('Br Br Cr'));
    for (final a in [single, pair]) {
      // Nib starts one empty cell away from the cork.
      while (a.casts.isEmpty &&
          a.outcome == null &&
          a.step < 10 * HeatEngine.beat) {
        a.advance();
      }
      expect(a.casts, hasLength(a == pair ? 2 : 1));
      advance(a, 3);
      final cork = a.art.keys.singleWhere((b) => a.art[b] == Appearance.cork);
      expect(cork.lit, a == pair);
      expect(a.waters.any((water) => water.received > 0), isTrue);
      advance(a, 150);
    }
    expect(single.outcome, Outcome.extinguished);
    expect(pair.outcome, Outcome.escaped);
    expect(
      pair.art.keys.singleWhere((b) => pair.art[b] == Appearance.cork).solid,
      isFalse,
    );
    expect(pair.score(null)!.record.discovery, isTrue);
  });

  test('physical glyphs reach diagonally across a closed corner', () {
    for (final code in ['PHc', 'LHc', 'Cc', 'Cx']) {
      final pickup = code.startsWith('C');
      final pieces = [
        if (pickup)
          Body(
            3,
            3,
            property: Property.loose,
            heatLimit: 12,
            free: true,
            mass: .25,
            bulk: .25,
          ),
      ];
      final run = HeatEngine(
        x: 2.5,
        y: 2.5,
        startingHeat: 12,
        capacity: 12,
        walls: List.generate(
          5,
          (y) => List.generate(
            5,
            (x) =>
                y == 4 ||
                (x, y) == (3, 2) ||
                (x, y) == (2, 3) ||
                !pickup && (x, y) == (3, 3),
          ),
        ),
        exitLeft: 0,
        exitRight: 0,
        banks: benchBanks(pieces),
        bodies: pieces,
        program: [marks(code).single.compile()!],
      );
      advance(run, 1);
      expect(run.interactions.values, [(3.5, 3.5)], reason: code);
      if (pickup) {
        expect(run.cargo?.mass, .25);
      } else {
        expect(run.vx.sign, code == 'PHc' ? -1 : 1);
      }
    }
  });

  test('the complete delivery carries one portion to the pit and escapes', () {
    bool delivers(String program) {
      final a = run(Level.counterweight, program);
      return a.outcome == Outcome.escaped &&
          a.released.length == 1 &&
          a.released.single.mass == .25 &&
          a.released.single.y > 10;
    }

    const code = 'Cr PAl 2 LAl D Bc';
    expect(delivers(code), isTrue);
    for (int i = 0; i < 6; i++) {
      final short = code.split(' ')..removeAt(i);
      expect(
        delivers(short.join(' ')),
        isFalse,
        reason: 'removed slot ${i + 1}',
      );
    }
    for (final altered in [
      'Cr PAl 1 LAl D Bc',
      'Cr PAl 3 LAl D Bc',
      'Cr PAl 2 D LAl Bc',
    ]) {
      expect(delivers(altered), isFalse, reason: altered);
    }
  });
  test('Loose collects free pieces and liquid with the same sign', () {
    final water = Body(
      1,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
    );
    final piece = block(.2, bulk: .2);
    expect(bench([piece], 'Cr').cargo!.mass, .2);
    final run = bench([water], 'Cl');
    expect(run.cargo!.mass, .25);
    expect(run.hasProperty(water, Property.loose), isTrue);
    expect(run.hasProperty(water, Property.looseWet), isFalse);
  });
  test('Push and Pull move whole pieces without extracting liquid', () {
    for (final action in ['P', 'L']) {
      final pool = Body(
        3,
        2,
        property: Property.liquid,
        heatLimit: 20,
        warmup: 4,
      );
      final still = bench([pool], '${action}r');
      expect(still.interactions, isEmpty);
      expect(pool.gap, 0);
      final sponge = Body(
        3,
        2,
        property: Property.porous,
        free: true,
        mass: .25,
        heatLimit: 12,
        poreCapacity: .25,
        boundWater: .25,
      );
      final moved = bench([sponge], '${action}r');
      expect(moved.interactions, isNotEmpty);
      expect(sponge.boundWater, .25);
      expect(sponge.drift * sponge.movingMass, closeTo(-moved.vx, 1e-10));
      expect(moved.released, isEmpty);
    }
  });
  test('Loose skips walls and matches free blocks at either weight', () {
    for (final (verb, recoil) in [('P', -1), ('L', 1)]) {
      expect(bench([], '${verb}r', wall: true).vx, 0);
      expect(bench([], '${verb}Hr', wall: true).vx, recoil);
      for (final mass in [.38, 2.0]) {
        expect(bench([block(mass)], '${verb}r').vx, recoil);
        expect(bench([block(mass)], '${verb}Hr').vx, mass > .5 ? recoil : 0);
      }
    }
  });
  test('equal and opposite default impulses, fixed and free Heavy faces', () {
    expect(Mechanics.defaultMomentum, 1);
    final wall = bench([], 'PAr', wall: true);
    expect(wall.hasProperty((3, 2), Property.heavy), isTrue);
    expect(wall.vx, -1);
    expect(bench([], 'LAr', wall: true).vx, 1);
    expect(bench([], 'PAr').vx, 0);
    for (final m in [.38, 2.0]) {
      final body = block(m);
      final a = bench([body], 'PAr');
      expect(a.hasProperty(body, Property.heavy), m > .5);
      expect(a.vx, -1);
      expect(a.vx + m * body.drift, closeTo(0, 1e-10));
    }
  });
  test(
    'whole loads must fit both limits, and carried weight changes recoil',
    () {
      expect(bench([block(.38)], 'Cr').cargo, isNull);
      expect(bench([block(.6, bulk: .25)], 'Cr').cargo, isNull);
      for (final m in [.25, .5]) {
        final loose = Body(
          1,
          2,
          property: Property.loose,
          free: true,
          mass: m,
          bulk: .25,
          heatLimit: 12,
        );
        final a = bench([loose], 'Cl PAr D', wall: true);
        expect(a.vx, closeTo(-1 / (1 + m), 1e-10));
        expect(a.released.single.vx, a.vx);
        expect(a.released.single.mass, m);
        expect(loose.solid, isFalse);
      }
    },
  );
  test('one shared limit and one Drop for mixed matter', () {
    final pool = Body(
      1,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
    );
    final pile = Body(
      3,
      2,
      property: Property.loose,
      divisible: true,
      heatLimit: 4,
      mass: .6,
      bulk: .6,
    );
    final a = bench([pool, pile], 'Cl Cr Cl D');
    expect(a.cargo, isNull);
    expect(a.released.map((l) => l.mass), [.25, .25]);
    expect(pool.gap, .25);
    expect(pile.bulk, .35);
    expect(
      a.released.every(
        (l) => l.x == a.x && l.y == a.y && l.vx == a.vx && l.vy == a.velocity,
      ),
      isTrue,
    );
  });

  test('a dropped double scoop still takes two pickups and retains heat and momentum', () {
    for (final kind in [Property.liquid, Property.loose]) {
      final a = bench([], '1 Cr');
      final load = Load(kind, .5, .5, 1201, divisible: true)
        ..x = 3.3
        ..y = 2.1
        ..vx = .6;
      a.released.add(load);
      advance(a, 1);
      expect(a.released.single, same(load));
      expect(load.volume, .25);
      expect(load.mass, .25);
      final picked = a.cargo!.loads.single;
      expect(picked.volume, .25);
      expect(picked.mass, .25);
      expect(picked.heat + load.heat, 1201);
      expect(a.vx * 1.25 + load.mass * load.vx, closeTo(.3, 1e-9));
    }
  });

  test('a released solid must fit whole and cannot merge with grains', () {
    final a = bench([block(.4, bulk: .4)], 'Cr D Cx');
    expect(a.cargo!.loads.single.volume, .4);
    expect(a.released, isEmpty);
  });

  test('Nib prefers clear detours, then the shortest open route', () {
    const near = (x: 0, y: 2, dx: -1, dy: 0);
    const far = (x: 7, y: 2, dx: 1, dy: 0);
    for (final obstructed in [false, true]) {
      final a = HeatEngine(
        x: 2.5,
        y: 2.5,
        startingHeat: 12,
        capacity: 12,
        walls: List.generate(5, (row) => List.filled(8, row != 2)),
        exitLeft: 0,
        exitRight: 0,
        bodies: [
          if (obstructed)
            Body(1, 2, property: Property.loose, heatLimit: 12, mass: 2),
        ],
        program: const [],
        outlets: const [far, near],
      );
      advance(a, 100);
      expect(a.escapedThrough, obstructed ? far : near);
    }
  });

  test('a scoop frees pores and the next draw debits the pool', () {
    final pool = Body(
      4,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
    );
    final fuel = Body(
      3,
      2,
      property: Property.flammable,
      heatLimit: 8,
      mass: 1,
      batches: 4,
      poreCapacity: 1 / 8,
      boundWater: 1 / 8,
    );
    // Take the stored water, then leave the next two beats free for uptake.
    final run = bench([pool, fuel], 'Cr 3');
    expect(run.cargo!.mass, 1 / 8);
    expect(run.hasProperty(fuel, Property.wet), isFalse);
    expect(pool.gap, 0);
    advance(run, 1);
    expect(fuel.boundWater, 1 / 16);
    expect(run.hasProperty(fuel, Property.saturated), isFalse);
    advance(run, 1);
    expect(run.hasProperty(fuel, Property.saturated), isTrue);
    expect(run.hasProperty(fuel, Property.flammable), isTrue);
    expect(pool.gap, 1 / 8);
    expect(run.cargo!.mass + fuel.boundWater + 1 - pool.gap, 1 + 1 / 8);
  });

  test('a wick never rounds a partial space up past its capacity', () {
    final pool = Body(
      2,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
    );
    final unit = pool.volumeFor(1);
    final wick = Body(
      3,
      2,
      property: Property.porous,
      heatLimit: 12,
      poreCapacity: .25,
      boundWater: .25 - 1.75 * unit,
    );
    final before = wick.boundWater;
    bench([pool, wick], '');
    expect(pool.missing, 1);
    expect(wick.boundWater, closeTo(before + unit, 1e-12));
    expect(wick.boundWater, lessThanOrEqualTo(wick.poreCapacity));
  });

  test('the last fold clears only when no whole water quantum fits', () {
    final rush = Body(
      3,
      2,
      property: Property.porous,
      heatLimit: 12,
      poreCapacity: .25,
      contraction: 4,
    );
    rush.boundWater = .25 - 2 / Body.waterLatent;
    expect(rush.faceBottom, greaterThan(rush.top));
    rush.boundWater = .25 - .4 / Body.waterLatent;
    expect(rush.faceBottom, rush.top);
    expect(rush.boundWater, lessThan(rush.poreCapacity));
  });

  test('sand, cargo and released quantities conserve mass', () {
    final a = Attempt(Level.counterweight, marks('Cr PAl 2 LAl D Bc'));
    final pile = a.bodies.singleWhere((b) => b.divisible);
    final initial = pile.mass;
    for (var i = 0; i < 16; i++) {
      advance(a, 1);
      expect(
        pile.mass +
            (a.cargo?.mass ?? 0) +
            a.released.fold<double>(0, (s, l) => s + l.mass),
        closeTo(initial, 1e-9),
      );
    }
  });

  test('every Deepworks level has a verified route', () {
    expect(routes.keys, orderedEquals(Level.values.skip(14).take(14)));
  });
  for (final entry in routes.entries) {
    final level = entry.key;
    test(
      '${level.title} blocks an empty run and has escapes through every mouth',
      () {
        expect(
          level.slotCount,
          level.index < Level.counterweight.index ? 4 : 6,
        );
        expect(run(level, '').outcome, Outcome.stalled);
        expect(
          level.outlets.map((p) => (p.dx, p.dy)),
          unorderedEquals(entry.value.values.toSet()),
        );
        for (final route in entry.value.entries) {
          final a = checkedRun(level, route.key);
          expect(a.outcome, Outcome.escaped, reason: route.key);
          expect(
            (a.escapedThrough!.dx, a.escapedThrough!.dy),
            route.value,
            reason: route.key,
          );
        }
      },
    );
  }
  test(
    'the cathedral needs a donor above and a drained braid on the right',
    () {
      for (final code in ['Mu', 'THMx Mu', 'AHe Mu', 'Br', 'Cr', 'Br Cr']) {
        expect(
          run(Level.cathedral, code).outcome,
          isNot(Outcome.escaped),
          reason: code,
        );
      }
      for (final old in ['Cr D', 'Cz 2 D', 'Bl LAl Cl', 'Bl LAl Cl D']) {
        expect(
          run(Level.cathedral, old).outcome,
          isNot(Outcome.escaped),
          reason: old,
        );
      }
      expect(run(Level.cathedral, 'Cz D Cd').escapedThrough?.dy, 1);
    },
  );
  test('a shorter wait misses the elbow', () {
    expect(run(Level.elbow, 'Md 2 LAu').outcome, Outcome.extinguished);
  });
  test('pumice drains into a lower reservoir without a glyph', () {
    final a = Attempt(Level.rainRoom);
    final comb = a.art.keys.singleWhere((b) => a.art[b] == Appearance.pumice);
    advance(a, 3);
    expect(comb.boundWater, greaterThan(0));
    advance(a, 12);
    expect(
      a.waters
          .singleWhere((b) => b.column == comb.column && b.row == comb.row + 1)
          .gap,
      lessThan(1),
    );
  });
  test('Wait holds the cursor while the payload travels, then Drop releases it once', () {
    final a = Attempt(Level.counterweight, marks('Cr PAl 2 LAl D Bc'));
    advance(a, 1);
    expect(a.cargo!.mass, .25);
    expect(a.beatsLeft, 2);
    expect(a.waitingRule, same(a.instructions[2]));
    final start = a.x;
    advance(a, 1);
    expect(a.beatsLeft, 1);
    expect(a.interactions, isEmpty);
    expect(a.cargo!.mass, .25);
    expect(a.x, greaterThan(start));
    advance(a, 1);
    expect(a.waitingRule, isNull);
    expect(a.cargo, isNull);
    final fallen = a.released.single;
    expect(
      (fallen.x, fallen.y, fallen.vx, fallen.vy),
      (a.x, a.y, a.vx, a.velocity),
    );
    expect(fallen.mass, .25);
    final retry = Attempt(a.level, a.marks);
    expect(retry.beatsLeft, 0);
    expect(retry.cargo, isNull);
  });
  test(
    'picked-up water stays aboard through the new gap, even with no delay',
    () {
      final a = Attempt(Level.cathedral, marks('Cz'));
      advance(a, 1);
      expect(a.cargo?.volume, .25);
      advance(a, 2);
      expect(a.cargo?.volume, .5);
      expect(a.released, isEmpty);
      final immediate = Attempt(Level.cathedral, marks('Cz D'));
      advance(immediate, 1);
      expect(immediate.cargo, isNull);
      expect(immediate.released.single.volume, .25);
    },
  );
  test('missed Drop, adjacent delays, a trailing Wait and empty slots', () {
    final a = Attempt(Level.copperTree, marks('D 1 3'));
    advance(a, 1);
    expect(a.waitingRule, same(a.instructions[1]));
    advance(a, 1);
    expect(a.beatsLeft, 3);
    expect(a.waitingRule, same(a.instructions[2]));
    advance(a, 3);
    expect(a.waitingRule, same(a.instructions[1]));
    expect(run(Level.lastGrain, '2 3').outcome, Outcome.stalled);
  });
  test('picking up from below never releases into the newly open space', () {
    final a = Attempt(Level.skatingHall, marks('Cd 3 D'));
    final pile = a.bodies.singleWhere((b) => b.divisible);
    expect(pile.passable, isFalse);
    advance(a, 1);
    expect(pile.passable, isTrue);
    expect(a.cargo?.mass, .25);
    advance(a, 2);
    expect(a.cargo?.mass, .25);
    expect(a.released, isEmpty);
    advance(a, 1);
    expect(a.cargo, isNull);
    expect(a.released.single.mass, .25);
  });

  test('a final Wait spaces repeated pushes across empty slots', () {
    final a = bench([], 'PAr 3', wall: true);
    expect(a.beatsLeft, 3);
    advance(a, 2);
    expect(a.interactions, isEmpty);
    expect(a.beatsLeft, 1);
    advance(a, 1);
    expect(a.waitingRule, same(a.program.last));
    expect(a.interactions.containsKey(a.program.first), isTrue);
  });

  test('only Wait and Drop accept a bare action', () {
    for (final action in PhysicalAction.values) {
      expect(
        parseGlyph([action.stroke]),
        action.needsReach ? isNull : isNotNull,
      );
      expect(parseGlyph([action.stroke, Spell.down.stroke]), isNull);
    }
  });
}
