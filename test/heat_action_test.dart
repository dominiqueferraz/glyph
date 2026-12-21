import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

HeatEngine scene(
  List<Rule> rules, {
  List<Body> bodies = const [],
  List<HeatSource> lava = const [],
  Map<(int, int), double> banks = const {},
  int start = 12,
}) => HeatEngine(
  x: 1.5,
  y: 1.82,
  startingHeat: start,
  capacity: 24,
  walls: List.generate(6, (_) => List.filled(6, false)),
  exitLeft: 1,
  exitRight: 2,
  bodies: bodies,
  program: rules,
  sources: lava,
  banks: banks,
);

void beat(HeatEngine run) {
  for (var i = 0; i < HeatEngine.beat; i++) {
    run.advance();
  }
}

void main() {
  const draw = 4 * quanta ~/ 5;
  test('Transfer Ahead reaches three cells, then turns at the corner', () {
    final east = HeatSource(4, 3, supply: 64);
    final south = HeatSource(3, 4, supply: 64);
    Body glass(int x, int y) =>
        Body(x, y, property: Property.meltable, heatLimit: 64);
    final side = glass(5, 3), gate = glass(3, 2);
    final run = HeatEngine(
      x: 1.5,
      y: 3.5,
      startingHeat: 12,
      capacity: 12,
      walls: List.generate(6, (y) => List.generate(7, (x) => x != 3 && y != 3)),
      exitLeft: 3,
      exitRight: 4,
      bodies: [side, gate],
      sockets: const {(3, 2), (5, 3), (3, 4), (4, 3)},
      sources: [east, south],
      program: const [
        Rule(
          Property.meltable,
          Spell.ahead,
          action: HeatAction.transfer,
          source: Property.hot,
        ),
      ],
    );
    final hits = <ThermalCell>{};
    while (run.outcome == null && run.step < 6 * HeatEngine.hz) {
      beat(run);
      if (run.casts.isEmpty) continue;
      final cast = run.casts.single;
      final target = cast.transfers.keys.single;
      if (target == side) {
        expect(hits, isNot(contains(gate)));
        expect(cast.donor, same(east));
        expect(run.x.floor(), greaterThanOrEqualTo(2));
        if (hits.isEmpty) expect(run.x.floor(), 2);
      } else {
        expect(cast.donor, same(south));
        expect(target, same(gate));
        expect((run.x.floor(), run.y.floor()), (3, 3));
      }
      hits.add(target);
    }
    expect(hits, {side, gate});
  });

  for (final direction in Spell.directions) {
    final (dx, dy) = direction.direction!;
    HeatEngine cast(
      HeatAction action,
      int distance, {
      int sourceDistance = 1,
      bool sharedCorner = false,
      bool wall = false,
      bool second = false,
    }) {
      Body pane(int step) => Body(
        4 + dx * step,
        4 + dy * step,
        property: Property.meltable,
        heatLimit: 16,
      )..received = 6 * quanta;
      final walls = List.generate(9, (_) => List.filled(9, false));
      if (wall) walls[4 + dy][4 + dx] = true;
      if (sharedCorner) {
        walls[4 + distance * dy][4 + (distance - 1) * dx] = true;
        walls[4 + (distance - 1) * dy][4 + distance * dx] = true;
      }
      final transfer = action == HeatAction.transfer;
      final run = HeatEngine(
        x: 4.5,
        y: 4.5,
        startingHeat: 12,
        capacity: 24,
        walls: walls,
        exitLeft: 4,
        exitRight: 5,
        bodies: [if (second) pane(3), pane(distance)],
        sources: [
          if (transfer)
            HeatSource(
              4 + dx * sourceDistance,
              4 + dy * sourceDistance,
              supply: 12,
            ),
        ],
        program: [
          Rule(
            Property.meltable,
            direction,
            action: action,
            source: transfer ? Property.hot : null,
          ),
        ],
      );
      beat(run);
      return run;
    }

    test(
      '${direction.name} rejects an aligned pair when Nib is off the line',
      () {
        final source = HeatSource(4 - dy, 4 + dx, supply: 12);
        final nearer = HeatSource(4, 4, supply: 12);
        final target = Body(
          source.column + 2 * dx,
          source.row + 2 * dy,
          property: Property.meltable,
          heatLimit: 16,
        );
        final rule = Rule(
          Property.meltable,
          direction,
          action: HeatAction.transfer,
          source: Property.hot,
        );
        final run = HeatEngine(
          x: 4.5,
          y: 4.5,
          startingHeat: 12,
          capacity: 24,
          walls: List.generate(9, (_) => List.filled(9, false)),
          exitLeft: 4,
          exitRight: 5,
          bodies: [target],
          sources: [nearer, source],
          program: [rule],
        );
        beat(run);
        expect(run.casts, isEmpty);
        expect(source.supplied, 0);
        expect(nearer.supplied, 0);
      },
    );

    test(
      '${direction.name} rejects a target ahead of Nib when heat would flow backwards',
      () {
        expect(cast(HeatAction.transfer, 1, sourceDistance: 2).casts, isEmpty);
      },
    );

    test(
      '${direction.name} counts the first neighbour as one for Give and Take',
      () {
        for (final action in [HeatAction.give, HeatAction.take]) {
          final run = cast(action, 1);
          expect(
            run.casts.single.delta(run.bodies.single),
            action == HeatAction.give ? 4 * quanta : -draw,
          );
          expect(cast(action, 2).casts, isEmpty);
        }
      },
    );

    test(
      '${direction.name} allows a three-cell line ahead of or across Nib',
      () {
        const move = HeatAction.transfer;
        final run = cast(move, 3);
        expect(run.casts.single.delta(run.bodies.single), 4 * quanta);
        expect(run.casts.single.donor, same(run.sources.single));
        expect(cast(move, 4).casts, isEmpty);
        expect(cast(move, 1, sourceDistance: 4).casts, isEmpty);
        final across = cast(move, 1, sourceDistance: -1);
        expect(across.visibleCasts.single.donor, same(across.sources.single));
        expect(across.casts.single.delta(across.bodies.single), 4 * quanta);
        expect(cast(move, -1, sourceDistance: 1).casts, isEmpty);
        expect(cast(move, 2, sourceDistance: -1).casts, isEmpty);
        expect(cast(move, 3, sourceDistance: -1).casts, isEmpty);
        expect(cast(move, 3, sourceDistance: 0).casts, isEmpty);
        expect(
          cast(move, 3, sourceDistance: 2, wall: true).casts,
          hasLength(1),
        );
        final two = cast(move, 2, second: true);
        expect(two.casts.single.transfers.keys.single, same(two.bodies.last));
        if (dx != 0 && dy != 0) {
          expect(cast(move, 3, sharedCorner: true).casts, hasLength(1));
          for (final action in [HeatAction.give, HeatAction.take]) {
            expect(cast(action, 1, sharedCorner: true).casts, hasLength(1));
          }
        }
      },
    );
  }

  const takeHot = Rule(Property.hot, Spell.nearby, action: HeatAction.take);
  const moveHot = Rule(
    Property.hot,
    Spell.nearby,
    action: HeatAction.transfer,
    source: Property.hot,
  );
  for (final material in [
    Property.flammable,
    Property.liquid,
    Property.meltable,
  ]) {
    test('Hot follows available heat in $material for Take and Transfer', () {
      final store = Body(
        0,
        1,
        property: material,
        heatLimit: 16,
        warmup: 4,
        mass: 1,
        batches: 2,
      );
      final target = Body(2, 1, property: Property.meltable, heatLimit: 16);
      final run = scene(
        [
          const Rule(
            Property.meltable,
            Spell.nearby,
            action: HeatAction.transfer,
            source: Property.hot,
          ),
          takeHot,
        ],
        bodies: [store, target],
      );
      expect(run.hasProperty(store, Property.hot), isFalse);
      store.received = 3 * quanta;
      expect(run.hasProperty(store, Property.hot), isTrue);
      beat(run);
      expect(run.casts.map((c) => c.rule), run.program);
      expect(run.casts.first.donor, same(store));
      expect(run.casts.first.delta(target), 3 * quanta);
      expect(run.casts.last.delta(target), -draw);
      expect(run.glyphDelta(store), -3 * quanta);
      expect(run.glyphDelta(target), 3 * quanta - draw);
      expect(run.coreCost, -draw);
      expect(run.hasProperty(store, Property.hot), isFalse);
      expect(run.hasProperty(target, Property.hot), isTrue);
      expect(target.heat, 3 * quanta - draw);
      expect(run.taken, draw);
    });

    test('the action alone determines who pays for $material', () {
      for (final action in HeatAction.values) {
        final cell = Body(
          1,
          0,
          property: material,
          heatLimit: 18,
          warmup: 5,
          mass: 1,
          batches: 2,
        )..received = 4 * quanta;
        final lava = HeatSource(0, 2, supply: 12);
        final rule = Rule(
          material,
          Spell.nearby,
          action: action,
          source: action == HeatAction.transfer ? Property.hot : null,
        );
        final run = scene([rule], bodies: [cell], lava: [lava]);
        beat(run);
        expect(run.casts.single.rule, rule);
        final cost = switch (action) {
          HeatAction.give => 4 * quanta,
          HeatAction.take => -draw,
          HeatAction.transfer => 0,
        };
        expect(run.coreCost, cost);
        expect(run.remaining, 12 * quanta - cost + run.recovered);
        expect(run.spentHeat, action == HeatAction.give ? 4 : 0);
        expect(lava.supplied, action == HeatAction.transfer ? 4 * quanta : 0);
        expect(
          cell.received,
          action == HeatAction.take ? 4 * quanta - draw : 8 * quanta,
        );
        expect(
          cell.received + run.remaining + lava.remaining,
          28 * quanta + run.recovered,
        );
      }
    });
  }

  test('Liquid transfers only available heat from local water and never falls back', () {
    final water = Body(
      2,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 3,
    )..received = 7 * quanta;
    final glass = Body(1, 0, property: Property.meltable, heatLimit: 2);
    final reserve = HeatSource(0, 2, supply: 30);
    const move = Rule(
      Property.meltable,
      Spell.nearby,
      action: HeatAction.transfer,
      source: Property.liquid,
    );
    final run = scene([move], bodies: [glass, water], lava: [reserve]);
    beat(run);
    expect(run.casts.single.donor, same(water));
    expect(glass.received, 2 * quanta);
    expect(water.heat, quanta);
    expect(water.vaporised, 4 * quanta);
    expect(reserve.supplied, 0);
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 16);
    final next = scene(
      [move, const Rule(Property.meltable, Spell.ahead)],
      bodies: [pane, water],
      lava: [reserve],
    );
    beat(next);
    expect(water.heat, 0);
    expect(next.hasProperty(water, Property.hot), isFalse);
    expect(next.casts.map((c) => c.rule), next.program);
    expect(next.casts.map((c) => c.amount), [quanta, 4 * quanta]);
    expect(pane.received, 5 * quanta);
    expect(reserve.supplied, 0);
    expect(next.spentHeat, 4);
  });

  test('Hot can target an already warm body, never a cold one', () {
    final warm = Body(0, 1, property: Property.meltable, heatLimit: 16)
      ..received = quanta;
    final cold = Body(2, 1, property: Property.meltable, heatLimit: 16);
    final run = scene(
      [const Rule(Property.hot, Spell.nearby)],
      bodies: [warm, cold],
    );
    beat(run);
    expect(run.casts.single.transfers, {warm: 4 * quanta});
    expect(cold.received, 0);
  });

  test('Ahead cannot reach lava off the travel line', () {
    for (final water in [Spell.ahead, Spell.nearby]) {
      for (final glass in [Spell.ahead, Spell.nearby]) {
        final marks = [
          Inscription.assembled((
            action: HeatAction.give,
            source: null,
            target: Property.liquid,
            reach: water,
          )),
          Inscription.assembled((
            action: HeatAction.transfer,
            source: Property.hot,
            target: Property.meltable,
            reach: glass,
          )),
        ];
        for (final slots in [marks, marks.reversed.toList()]) {
          final run = Attempt(Level.siphon, slots);
          final donors = <ThermalCell>{};
          while (run.outcome == null && run.step < 70 * HeatEngine.hz) {
            run.advance();
            if (run.step % HeatEngine.beat != 0) continue;
            for (final cast in run.casts) {
              if (cast.donor case final donor?) donors.add(donor);
            }
          }
          expect(run.outcome, Outcome.stalled);
          expect(run.stallReason, StallReason.outOfReach);
          expect(donors, isEmpty);
          expect(run.sources.every((s) => s.supplied == 0), isTrue);
          expect(run.panes.every((p) => p.received == 0), isTrue);
        }
      }
    }
  });

  for (final reach in [Spell.ahead, Spell.nearby]) {
    test(
      '${reach.name} skips a distant donor and lets the next glyph fire',
      () {
        final move = Rule(
          Property.meltable,
          reach,
          action: HeatAction.transfer,
          source: Property.hot,
        );
        const give = Rule(Property.meltable, Spell.ahead);
        for (final (x, y) in [(2 + move.range, 1), (1, 2 + move.range)]) {
          final lava = HeatSource(x, y, supply: 8);
          final glass = Body(1, 0, property: Property.meltable, heatLimit: 16);
          final run = scene([move, give], bodies: [glass], lava: [lava]);
          beat(run);
          expect(run.casts.single.rule, same(give));
          expect(run.casts.single.donor, isNull);
          expect(lava.supplied, 0);
          expect(run.spentHeat, 4);
        }
      },
    );
  }

  test('a split Give cannot keep Nib alive on a rounding remainder', () {
    final cells = [
      for (final x in [0, 2])
        Body(x, 0, property: Property.meltable, heatLimit: 20),
    ];
    final run = scene([
      const Rule(Property.meltable, Spell.nearby),
    ], bodies: cells)..remaining = 1;
    beat(run);
    expect(run.outcome, Outcome.extinguished);
    expect(run.remaining, 0);
    expect(run.pulseCost, run.recovered + 1);
    expect(cells.first.received - cells.last.received, 1);
  });

  test('Take never recovers heat carried away by vapour', () {
    final pool = Body(1, 2, property: Property.liquid, heatLimit: 20, warmup: 2)
      ..received = 7 * quanta;
    final run = scene(
      List.filled(
        3,
        const Rule(Property.liquid, Spell.nearby, action: HeatAction.take),
      ),
      bodies: [pool],
    );
    beat(run);
    expect(run.casts.map((c) => c.amount), [draw, draw, 2 * quanta - 2 * draw]);
    expect(run.taken, 2 * quanta);
    expect(pool.heat, 0);
    expect(pool.vaporised, 5 * quanta);
    expect(pool.gap, 5 / 18);
    beat(run);
    expect(run.casts, isEmpty);
    expect(run.taken, 2 * quanta);
  });

  test(
    'each Flame Take slot draws four heat per second above the starting level',
    () {
      for (final count in [1, 2]) {
        final source = HeatSource.lava(0, 3, supply: 30);
        // Keep the donor in reach for all five pulses.
        final run =
            scene(
                List.filled(count, takeHot),
                lava: [source],
                banks: const {(1, 3): 1},
              )
              ..y = 3.5
              ..walls[4][0] = true;
        for (var step = 0; step < HeatEngine.hz; step++) {
          run.advance();
        }
        expect(run.taken, count * 4 * quanta);
        expect(source.supplied, run.taken);
        expect(run.heat, 12.0 + count * 4);
      }
    },
  );

  test('Take splits its pulse and overloads above capacity', () {
    final left = HeatSource(0, 2, supply: 30);
    final right = HeatSource(2, 2, supply: 30);
    final far = HeatSource(2, 4, supply: 30);
    final run = scene([takeHot], lava: [left, right, far], start: 23);
    beat(run);
    expect(run.hasProperty(left, Property.hot), isTrue);
    expect(run.casts.single.transfers, {
      left: -left.supplied,
      right: -right.supplied,
    });
    expect(left.supplied, right.supplied);
    expect(run.taken, draw);
    beat(run);
    expect(run.taken, 2 * draw);
    expect(run.heat, 24.6);
    expect(far.supplied, 0);
    expect(run.stallReason, StallReason.overload);
  });

  test('Take waits for the next barrier to enter Nib’s 3 × 3', () {
    final glass = Body(1, 0, property: Property.meltable, heatLimit: 16)
      ..received = 5 * quanta;
    final run = scene(
      [const Rule(Property.hot, Spell.ahead, action: HeatAction.take)],
      bodies: [glass],
    )..y = 2.08;
    beat(run);
    expect(run.y, inExclusiveRange(2, 2.5));
    expect(run.taken, 0);
    for (var i = 0; i < 5 && run.taken == 0; i++) {
      beat(run);
    }
    expect(run.y.floor(), 1);
    expect(run.taken, draw);
  });

  test('Ahead takes heat only from a Hot obstruction', () {
    final blocked = HeatSource(0, 2, supply: 30);
    final right = HeatSource(2, 1, supply: 30);
    final far = HeatSource(3, 4, supply: 30);
    final run = scene(
      [const Rule(Property.hot, Spell.ahead, action: HeatAction.take)],
      lava: [blocked, right, far],
    );
    run.walls[1][0] = true;
    run.walls[2][1] = true;
    beat(run);
    expect(run.casts, isEmpty);
    expect(right.supplied, 0);
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 16)
      ..received = 5 * quanta;
    final ahead = scene(run.program, bodies: [pane]);
    beat(ahead);
    expect(ahead.casts.single.transfers, {pane: -draw});
    expect(blocked.supplied, 0);
    expect(far.supplied, 0);
  });

  test('Transfer requires a different lava cell and Give can refill lava', () {
    // Reuse the same store on a rock shelf throughout the three casts.
    void support(HeatEngine a) {
      a.walls[3][1] = a.walls[3][2] = true;
    }

    final local = HeatSource(1, 2, supply: 30)..supplied = quanta;
    final run = scene(
      [moveHot, const Rule(Property.hot, Spell.nearby)],
      lava: [local],
    );
    support(run);
    beat(run);
    expect(run.casts.single.rule.action, HeatAction.give);
    expect(run.casts.single.transfers, {local: quanta});
    expect(local.remaining, local.supply);
    beat(run);
    expect(run.casts, isEmpty);
    local.supplied = 3 * quanta;
    final remote = HeatSource(3, 4, supply: 8);
    final blocked = scene([moveHot], lava: [local, remote]);
    support(blocked);
    beat(blocked);
    expect(blocked.casts, isEmpty);
    expect(remote.supplied, 0);
    final near = HeatSource(2, 2, supply: 8);
    final transfer = scene([moveHot], lava: [local, remote, near]);
    support(transfer);
    beat(transfer);
    expect(transfer.casts.single.donor, near);
    expect(transfer.casts.single.transfers, {local: 3 * quanta});
    expect(local.remaining, local.supply);
    expect(near.remaining, 5 * quanta);
    expect(remote.supplied, 0);
    expect(transfer.coreCost, 0);
  });
}
