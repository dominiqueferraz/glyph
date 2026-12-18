import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/engine.dart';

import 'bench_banks.dart';

// No catalogue, sprites, level definitions or cell codes in these tests.
HeatEngine fixture(
  List<Body> bodies,
  List<Rule> program, {
  List<HeatSource> sources = const [],
}) => HeatEngine(
  x: 1.5,
  y: 1.82,
  startingHeat: 24,
  capacity: 24,
  // The thermal bench has a lip beside the top gate. Its stationary
  // donors have sockets. Individual tests supply any required pool bed.
  sockets: {
    for (final b in bodies)
      if (b.initialRow == 0) (b.column, 0),
    for (final s in sources)
      if (!s.isLava) (s.column, s.initialRow),
  },
  walls: List.generate(
    4,
    (y) => List.generate(
      3,
      (x) =>
          y == 0 &&
          x == 2 &&
          bodies.any((b) => b.initialRow == 0 && b.column == 1) &&
          !bodies.any((b) => b.initialRow == 0 && b.column == 2),
    ),
  ),
  exitLeft: 1,
  exitRight: 2,
  banks: benchBanks(bodies),
  bodies: bodies,
  program: program,
  sources: sources,
);

void beat(HeatEngine engine) {
  for (var i = 0; i < HeatEngine.beat; i++) {
    engine.advance();
  }
}

void main() {
  const transfer = Rule(
    Property.liquid,
    Spell.nearby,
    action: HeatAction.transfer,
    source: Property.hot,
  );
  const give = Rule(Property.meltable, Spell.ahead);

  test('release allows a later glyph to draw from newly thawed ice', () {
    final ice = Body(
      0,
      2,
      property: Property.meltable,
      heatLimit: 8,
      meltsToWater: true,
    );
    final wood = Body(
      1,
      0,
      property: Property.flammable,
      heatLimit: 4,
      mass: 1,
      batches: 1,
    );
    final run = fixture(
      [wood, ice],
      const [
        Rule(Property.meltable, Spell.nearby),
        Rule(Property.liquid, Spell.nearby),
        Rule(
          Property.flammable,
          Spell.nearby,
          action: HeatAction.transfer,
          source: Property.liquid,
        ),
        Rule(Property.liquid, Spell.nearby, action: HeatAction.take),
      ],
    );
    expect(run.checkRelease(), isFalse);
    beat(run);
    beat(run);
    expect(run.casts.last.donor, same(ice));
    for (var i = 0; i < 20 && run.outcome == null; i++) {
      beat(run);
    }
    expect(run.outcome, Outcome.escaped);
  });

  test('a thaw shares missing volume without overdraw on a boiled tile', () {
    final empty = Body(
      0,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
      missing: 16 * quanta,
    );
    final ice = Body(
      1,
      2,
      property: Property.meltable,
      heatLimit: 4,
      meltsToWater: true,
    );
    final boiled = Body(
      2,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
    )..received = 20 * quanta;
    final run = fixture(
      [empty, ice, boiled],
      const [Rule(Property.meltable, Spell.down)],
    );
    run.walls[3].fillRange(0, 3, true);
    beat(run);
    expect(ice.property, Property.liquid);
    expect(ice.basinWidth, 3);
    expect(ice.gap, closeTo(2 / 3, 1e-9));
    expect(
      ice.basin.map((b) => b.latentCapacity - b.missing),
      everyElement(Body.waterLatent ~/ 3),
    );
    expect(ice.missing + empty.missing + boiled.missing, 16 * quanta);
    expect(ice.basin.map((b) => b.headroom), everyElement(isNonNegative));
  });

  test(
    'wicking conserves volume for a wider pool with a different capacity',
    () {
      final pool = Body(
        0,
        3,
        width: 2,
        property: Property.liquid,
        heatLimit: 24,
      );
      final moss = Body(
        2,
        3,
        property: Property.flammable,
        heatLimit: 8,
        mass: 1,
        batches: 1,
        poreCapacity: .125,
      );
      final run = fixture([pool, moss], []);
      beat(run);
      expect(moss.boundWater, 1 / 16);
      expect(moss.boundWater, closeTo(pool.gap * pool.width, 1e-9));
      beat(run);
      expect(moss.boundWater, moss.poreCapacity);
      expect(pool.gap * pool.width, moss.boundWater);
    },
  );

  test(
    'wicking the last water carries its heat into the moss',
    () {
      final moss = Body(
        0,
        2,
        property: Property.flammable,
        heatLimit: 8,
        mass: 1,
        batches: 1,
        poreCapacity: 1,
      );
      final pool = Body(
        1,
        2,
        property: Property.liquid,
        heatLimit: 20,
        warmup: 4,
        missing: 15 * quanta,
      )..received = 3 * quanta;
      final ice = Body(
        2,
        2,
        property: Property.meltable,
        heatLimit: 8,
        meltsToWater: true,
      );
      final run = fixture(
        [moss, pool, ice],
        const [Rule(Property.meltable, Spell.nearby)],
      )..y = 1.5;
      run.walls[3].fillRange(0, 3, true);
      beat(run);
      // The last water takes its sensible heat into the pores. No bed
      // heat is left behind for the refill to reclaim.
      expect(pool.gap, 1);
      expect(pool.heat, 0);
      expect(pool.bedHeat, 0);
      expect(moss.received, 3 * quanta);
      expect(moss.boundWater, 1 / 16);
      beat(run);
      expect(pool.gap, .5);
      expect(pool.heat, 0);
      expect(pool.bedHeat, 0);
    },
  );

  test('the last hot draw dries and ignites moss without losing heat', () {
    final moss = Body(
      0,
      2,
      property: Property.flammable,
      heatLimit: 8,
      mass: 5,
      batches: 12,
      poreCapacity: 1,
    );
    final pool = Body(
      1,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
      missing: 14 * quanta,
    );
    final run = fixture(
      [moss, pool],
      const [
        Rule(Property.flammable, Spell.nearby),
        Rule(Property.flammable, Spell.nearby),
        Rule(Property.liquid, Spell.nearby),
      ],
    )..y = 1.5;
    run.walls[3].fillRange(0, 3, true);
    beat(run);
    expect(moss.heat, 6.75 * quanta);
    expect(pool.liquidDepth, 1 / 16);
    expect(pool.heat, 4 * quanta);
    beat(run);
    expect(moss.lit, isTrue);
    expect(moss.boundWater, 0);
    expect(moss.heat, moss.heatLimit);
    expect(pool.liquidUnits, 0);
    expect(pool.received, 0);
    expect(run.casts, isEmpty);
    expect(run.particles.fold(0.0, (n, p) => n + p.mass), 1 / 8);
    expect(run.particles.fold(0.0, (n, p) => n + p.energy), 4);
  });

  test('a hot scoop can dry part of the fuel without overshooting', () {
    final moss = Body(
      1,
      2,
      property: Property.flammable,
      heatLimit: 8,
      mass: 5,
      batches: 12,
      poreCapacity: 1,
    )..received = 7 * quanta;
    final run = fixture([moss], [])..x = .5;
    run.walls[3].fillRange(0, 3, true);
    final drop = Load(Property.liquid, .25, .25, 3 * quanta)..x = 1.5;
    drop.y = moss.top - drop.radius;
    run.released.add(drop);
    run.advance();
    expect(run.released, isEmpty);
    expect(moss.heat, moss.heatLimit);
    expect(moss.boundWater, closeTo(.15, 1e-9));
    expect(moss.headroom, 3 * quanta);
    expect(moss.lit, isFalse);
    expect(run.particles.single.energy, 2);
    expect(run.particles.single.mass, closeTo(.1, 1e-9));
  });

  for (final (feed, volume) in [
    ('wick', 1 / 32),
    ('pool', 1 / 16),
    ('drop', .25),
  ]) {
    test('a braid waits for Nib before accepting water from a $feed', () {
      final braid = Body(
        1,
        2,
        property: Property.porous,
        heatLimit: 12,
        poreCapacity: .75,
        swelling: 1.1,
        boundWater: .25,
      );
      final wick = Body(
        2,
        2,
        property: Property.porous,
        heatLimit: 12,
        poreCapacity: .125,
        boundWater: 1 / 32,
        capillaryRate: 1 / 32,
      );
      final pool = Body(
        2,
        2,
        property: Property.liquid,
        heatLimit: 20,
        warmup: 4,
        missing: 15 * quanta,
      );
      final bodies = [
        braid,
        if (feed == 'wick') wick,
        if (feed == 'pool') pool,
      ];
      final run = fixture(bodies, [])
        ..x = 1.68
        ..y = 2.5;
      run.walls[3].fillRange(0, 3, true);
      if (feed == 'drop') {
        final drop = Load(Property.liquid, .25, .25, quanta)..x = 1.5;
        drop.y = braid.top - drop.radius;
        run.released.add(drop);
      }
      beat(run);
      expect(braid.boundWater, .25);
      if (feed == 'wick') expect(wick.boundWater, volume);
      if (feed == 'pool') expect(pool.liquidDepth, volume);
      if (feed == 'drop') {
        expect(run.released.single.heat, quanta);
        expect(run.released.single.mass, .25);
      }
      run.y = 1.5;
      beat(run);
      expect(braid.boundWater, .25 + volume);
      if (feed == 'wick') expect(wick.boundWater, 0);
      if (feed == 'pool') expect(pool.liquidUnits, 0);
      expect(run.released, isEmpty);
      if (feed == 'drop') expect(braid.heat, quanta);
    });
  }

  test('a thaw preserves volume across beds with different capacities', () {
    final shallow = Body(
      0,
      2,
      property: Property.liquid,
      heatLimit: 12,
      missing: 6 * quanta,
    );
    final ice = Body(
      1,
      2,
      property: Property.meltable,
      heatLimit: 4,
      meltsToWater: true,
    );
    final run = fixture(
      [shallow, ice],
      const [Rule(Property.meltable, Spell.down)],
    );
    beat(run);
    expect(ice.basinWidth, 2);
    expect(ice.gap, .25);
    expect(shallow.gap, .25);
  });

  test('a burned moss bed no longer wicks water', () {
    final moss = Body(
      0,
      3,
      property: Property.flammable,
      heatLimit: 8,
      mass: 1,
      batches: 1,
      poreCapacity: 1,
    )..received = 8 * quanta;
    final pool = Body(
      1,
      3,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
    );
    final run = fixture([moss, pool], []);
    beat(run);
    expect(moss.property, Property.liquid);
    expect(run.hasProperty(moss, Property.porous), isFalse);
    expect(run.hasProperty(moss, Property.absorbent), isFalse);
    expect(run.hasProperty(moss, Property.saturated), isFalse);
    expect(moss.boundWater, 0);
    expect(pool.gap, .5);
  });

  test('new fuel burns on the next batch regardless of list order', () {
    for (final reversed in [true, false]) {
      Body fuel(int x) => Body(
        x,
        3,
        property: Property.flammable,
        heatLimit: 4,
        mass: 1,
        batches: 1,
        chemicalHeat: 24,
        flameShare: .7,
      );
      final lit = fuel(0)..received = 4 * quanta;
      final neighbour = fuel(1);
      final run = fixture(reversed ? [neighbour, lit] : [lit, neighbour], []);
      while (run.step < 6) {
        run.advance();
      }
      expect(neighbour.lit, isTrue);
      expect(neighbour.reacted, 0);
      beat(run);
      expect(neighbour.reacted, 1);
    }
  });

  test('surface impacts expire even after the last drop has landed', () {
    final pool = Body(0, 3, property: Property.liquid, heatLimit: 16);
    final run = fixture([pool], []);
    run.impacts.add(SurfaceImpact(pool, .5, 0, quanta));
    for (var i = 0; i <= HeatEngine.hz; i++) {
      run.advance();
    }
    expect(run.impacts, isEmpty);
  });

  test('water redistributes immediately across a flat connected bed', () {
    Body water(int x, int y) =>
        Body(x, y, property: Property.liquid, warmup: 4, heatLimit: 20);
    final left = water(0, 3), right = water(1, 3);
    final separate = water(2, 2), isolated = water(0, 0);
    final run = fixture([right, separate, left, isolated], []);
    run.walls[2][1] = true;
    left.received = 12 * quanta;
    expect(left.gap, .25);
    expect(right.gap, .25);
    expect(right.received, 0);
    expect(run.moistureOf(right), .75);
    expect(separate.gap, 0);
    expect(isolated.gap, 0);

    // A returning drop at one end raises both sides by its volume / width.
    run.mist.add(
      Condensate(left, .5, 3.25, 0, 4 * quanta, 0)..phase = Phase.falling,
    );
    run.advance();
    expect(run.impacts.single.volume, .25);
    expect(left.gap, .125);
    expect(right.gap, .125);
    expect(right.returned, 0);
    expect(separate.gap, 0);
  });

  test('heating a pane evaporates only its own beads and vents them once', () {
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 8);
    final pool = Body(0, 3, width: 3, property: Property.liquid, heatLimit: 48);
    final run = fixture([pane, pool], [give])..x = 1.7;
    run.walls[0][0] = true;
    // Keep the control drop outside Nib’s radiant reach.
    final cold = Condensate(pool, .1, 1.08, -1, quanta, 200);
    final wet = Condensate(pool, 1.5, 1.08, -1, quanta, 200);
    final late = Condensate(pool, 1.6, 1.36, -1, quanta, 200);
    run.mist.addAll([cold, wet, late]);
    run.advance();
    expect([cold.phase, wet.phase], [Phase.bead, Phase.bead]);
    expect(run.wallHeat, 2 * quanta);
    while (run.step < HeatEngine.beat) {
      run.advance();
    }
    expect(pane.solid, isTrue);
    expect(wet.phase, Phase.vapour);
    final release = (step: HeatEngine.beat, y: wet.y);
    expect(wet.evaporation, release);
    expect(cold.phase, Phase.bead);
    expect(cold.evaporation, isNull);
    expect(run.evaporationHeat, quanta ~/ 8);
    expect(run.wallHeat, quanta + run.evaporationHeat);
    beat(run);
    expect(pane.solid, isFalse);
    expect(late.phase, Phase.vapour);
    expect(late.evaporation, isNull);
    expect(wet.evaporation, release);
    expect(run.exportedMass, 0);
    for (int i = 0; i < 6; i++) {
      beat(run);
    }
    expect(run.mist, [cold]);
    expect(run.exportedMass, wet.mass + late.mass);
    expect(run.exportedEnergy, 2);
    expect(run.wallHeat, quanta + run.evaporationHeat);
  });

  test('Hot switches to the warmed pane when the original supply runs out', () {
    final a = Body(0, 1, property: Property.liquid, heatLimit: 30);
    final b = Body(1, 0, property: Property.meltable, heatLimit: 24);
    final source = HeatSource(0, 2, supply: 6);
    final run = fixture([a, b], [transfer, give], sources: [source]);
    beat(run);
    expect(run.casts.map((c) => c.rule), [transfer, give]);
    expect(run.heat, 20);
    expect(source.supplied, 4 * quanta);
    expect(a.conducted, 3 * quanta ~/ 4);
    expect(a.received + source.remaining, 6 * quanta);
    beat(run);
    expect(source.remaining, 0);
    expect(a.received, 6 * quanta);
    expect(b.received, 8 * quanta);
    beat(run);
    expect(run.casts.map((c) => c.rule), [transfer, give]);
    expect(run.casts.first.donor, same(b));
    expect(run.glyphDelta(b), 0);
    expect(run.glyphActivity(b), 8 * quanta);
    expect(b.received, 8 * quanta);
    expect(a.received, 10 * quanta);
    expect(run.spentHeat, 12);
  });

  test(
    'a failed slot waits for the next pass even if a later slot enables it',
    () {
      const take = Rule(Property.hot, Spell.nearby, action: HeatAction.take);
      for (final giveFirst in [true, false]) {
        final pane = Body(1, 0, property: Property.meltable, heatLimit: 24);
        final run = fixture([pane], giveFirst ? [give, take] : [take, give]);
        beat(run);
        expect(run.casts.map((c) => c.rule), [give, if (giveFirst) take]);
        expect(run.taken, giveFirst ? HeatEngine.flameTakePulse : 0);
        expect(pane.heat, 4 * quanta - run.taken);
        expect(run.heat, giveFirst ? 20.8 : 20);
        if (!giveFirst) {
          beat(run);
          expect(run.casts.map((c) => c.rule), [take, give]);
          expect(run.heat, 16.92);
        }
      }
    },
  );

  test('each slot checks the capacity left by earlier slots', () {
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 6);
    final run = fixture([pane], [give, give, give]);
    beat(run);
    expect(run.casts.map((c) => c.amount), [4 * quanta, 2 * quanta]);
    expect(run.spentHeat, 6);
    expect(run.glyphDelta(pane), 6 * quanta);
  });

  test('spending the last heat ends the pass before a later Take', () {
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 24);
    const take = Rule(Property.hot, Spell.nearby, action: HeatAction.take);
    final run = fixture([pane], [give, take])..remaining = quanta;
    beat(run);
    expect(run.casts.single.rule, give);
    expect(run.outcome, Outcome.extinguished);
    expect(run.taken, 0);
  });

  for (final column in [0, 2]) {
    test(
      'matches a property on either side, independent of object order ($column)',
      () {
        final target = Body(
          column,
          1,
          property: Property.liquid,
          heatLimit: 30,
        );
        final other = Body(
          2 - column,
          1,
          property: Property.meltable,
          heatLimit: 30,
        );
        final source = HeatSource(1, 2, supply: 20);
        final run = fixture(
          column == 0 ? [target, other] : [other, target],
          [give, transfer],
          sources: [source],
        );
        beat(run);
        expect(run.casts.single.transfers, {target: 4 * quanta});
        expect(run.heat, 24);
        expect(source.supplied, target.received);
      },
    );

    test('prefers an open side over a shorter blocked exit ($column)', () {
      final run = HeatEngine(
        x: 1.5,
        y: 2.5,
        startingHeat: 12,
        capacity: 12,
        walls: [
          [column != 0, false, column != 2],
          [false, false, false],
          [false, false, false],
        ],
        exitLeft: 0,
        exitRight: 3,
        bodies: [Body(1, 0, property: Property.meltable, heatLimit: 40)],
        sockets: const {(1, 0)},
        program: [give],
      );
      for (var i = 0; i < 40 && run.outcome == null; i++) {
        beat(run);
      }
      expect(run.outcome, Outcome.escaped);
      expect(run.x, column + .5);
      expect(run.spentHeat, 0);
    });
  }

  test('no donor means no direct transfer or fallback debit from the core', () {
    final target = Body(0, 1, property: Property.liquid, heatLimit: 12);
    final gate = Body(1, 0, property: Property.meltable, heatLimit: 20);
    final far = HeatSource(0, 3, supply: 0);
    final run = fixture(
      [target, gate],
      [transfer, const Rule(Property.flammable, Spell.nearby)],
      sources: [far],
    );
    run.walls[2][0] = true;
    beat(run);
    expect(run.casts, isEmpty);
    expect(run.outcome, isNull);
    beat(run);
    expect(run.outcome, Outcome.stalled);
    expect(run.spentHeat, 0);
    expect(far.supplied, 0);
    expect(target.received, 0);
  });

  test(
    'Nearby includes a far diagonal but excludes a closer cell two rows away',
    () {
      final diagonal = Body(0, 0, property: Property.liquid, heatLimit: 20);
      final beside = Body(2, 1, property: Property.liquid, heatLimit: 20);
      final outside = Body(1, 3, property: Property.liquid, heatLimit: 20);
      final remote = HeatSource(2, 3, supply: 12);
      final local = HeatSource(0, 2, supply: 12);
      final run =
          fixture(
              [outside, diagonal, beside],
              [transfer],
              sources: [remote, local],
            )
            ..x = 1.96
            ..y = 1.98;
      beat(run);
      expect(run.casts.single.transfers, {
        diagonal: 2 * quanta,
        beside: 2 * quanta,
      });
      expect(outside.received, 3 * quanta ~/ 2);
      expect(outside.received, outside.conducted);
      expect(remote.conducted, -outside.conducted);
      expect(remote.supplied, 0);
      expect(local.supplied, 4 * quanta);
      expect(run.spentHeat, 0);
    },
  );

  test('Nearby shares through corners until the local donor runs dry', () {
    final target = Body(2, 1, property: Property.liquid, heatLimit: 20);
    final diagonal = Body(0, 0, property: Property.liquid, heatLimit: 20);
    final far = HeatSource(2, 3, supply: 9);
    final near = HeatSource(0, 2, supply: 3);
    final run = fixture([target, diagonal], [transfer], sources: [far, near]);
    run.walls[1][0] = true;
    run.walls[0][1] = true;
    beat(run);
    expect(run.casts.single.donor, near);
    expect(run.casts.single.transfers, {
      target: 3 * quanta ~/ 2,
      diagonal: 3 * quanta ~/ 2,
    });
    expect(far.remaining, 9 * quanta);
    beat(run);
    expect(run.casts, isEmpty);
    expect(far.supplied, 0);
    expect(near.remaining, 0);
    expect(diagonal.received, 3 * quanta ~/ 2);
  });

  test('Nearby waits until both ends are in Nib’s square', () {
    final gate = Body(1, 0, property: Property.meltable, heatLimit: 8);
    final lava = HeatSource(0, 2, supply: 12);
    final run = fixture(
      [gate],
      [
        const Rule(
          Property.meltable,
          Spell.nearby,
          action: HeatAction.transfer,
          source: Property.hot,
        ),
      ],
      sources: [lava],
    )..y = 3.5;
    expect(run.checkRelease(), isFalse);
    for (var i = 0; i < 30 && run.outcome == null; i++) {
      beat(run);
      if (run.casts.isNotEmpty) {
        expect(run.nearbyCentre, (1, 1));
        expect(run.casts.single.donor, same(lava));
      }
    }
    expect(run.outcome, Outcome.escaped);
    expect(lava.supplied, 8 * quanta);
    expect(run.spentHeat, 0);
  });

  test('a quiet scan while moving waits for the next local match', () {
    final b = Body(1, 0, property: Property.meltable, heatLimit: 8);
    final run = fixture([b], [transfer, give])..y = 3.5;
    beat(run);
    expect(run.casts, isEmpty);
    expect(run.outcome, isNull);
    for (var i = 0; i < 30 && run.outcome == null; i++) {
      beat(run);
    }
    expect(b.full, isTrue);
    expect(run.outcome, Outcome.escaped);
    expect(run.spentHeat, 8);
  });

  List<List<bool>> rock(List<String> rows) => [
    for (final row in rows) [for (final tile in row.split('')) tile == '#'],
  ];

  test('a flooded passage counts as one obstruction on the route', () {
    Body water(int y) => Body(
      1,
      y,
      property: Property.liquid,
      heatLimit: Body.waterLimit,
      warmup: Body.waterWarmup,
    );
    final pool = [water(2), water(3)];
    final timber = Body(
      5,
      2,
      property: Property.flammable,
      heatLimit: 12,
      mass: 42,
      batches: 24,
      chemicalHeat: 24,
    );
    final run = HeatEngine(
      x: 3.5,
      y: 4.5,
      startingHeat: 8,
      capacity: 8,
      walls: rock([
        '##.####',
        '#.....#',
        '#.###.#',
        '#.###.#',
        '#.....#',
        '#######',
      ]),
      exitLeft: 2,
      exitRight: 3,
      bodies: [...pool, timber],
      program: const [],
    );
    expect(pool.first.basin, containsAll(pool));
    // Two squares of one pool count as one obstruction, the same as the
    // single timber. The flooded route is two steps shorter.
    expect(run.obstacle, isIn(pool));
  });

  test('a warm scoop merges into a pile only as far as its heat fits', () {
    final pile = Body(
      1,
      2,
      property: Property.loose,
      heatLimit: 12,
      divisible: true,
      free: true,
      mass: .5,
      bulk: .5,
    )..received = 10 * quanta;
    final run = HeatEngine(
      x: 3.5,
      y: 1.5,
      startingHeat: 8,
      capacity: 8,
      walls: rock(['#####', '#...#', '#...#', '#####']),
      exitLeft: -1,
      exitRight: -1,
      bodies: [pile],
      program: const [],
    );
    final scoop = Load(Property.loose, .25, .25, 4 * quanta, divisible: true)
      ..x = 1.5
      ..y = 1.2;
    run.released.add(scoop);
    for (var i = 0; i < 8 * HeatEngine.beat; i++) {
      run.advance();
    }
    expect(pile.received, pile.heatLimit);
    expect(pile.bulk, closeTo(.625, 1e-9));
    expect(run.released, [scoop]);
    expect(scoop.volume, closeTo(.125, 1e-9));
    expect(scoop.heat, 2 * quanta);
    expect(scoop.settled, isTrue);
  });
}
