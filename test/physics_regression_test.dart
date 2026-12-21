import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'bench_banks.dart';

HeatEngine scene(
  List<Body> bodies,
  List<Rule> rules, {
  double x = 1.5,
  double y = 1.82,
  int start = 24,
}) => HeatEngine(
  x: x,
  y: y,
  startingHeat: start,
  capacity: 24,
  walls: List.generate(4, (_) => List.filled(3, false)),
  exitLeft: 1,
  exitRight: 2,
  sockets: {
    for (final b in bodies)
      if (b.initialRow == 0) (b.column, 0),
  },
  banks: benchBanks(bodies),
  bodies: bodies,
  program: rules,
);
void beat(HeatEngine a) {
  do {
    a.advance();
  } while (a.step % HeatEngine.beat != 0 && a.outcome == null);
}

Body gate() =>
    Body(1, 0, property: Property.meltable, heatLimit: 32, warmup: 24, mass: 3);
const idle = [Rule(Property.hot, Spell.ahead)];
void main() {
  test('smoke can only leave through a connected outlet', () {
    final pane = gate();
    final run = scene([pane], idle)..outcome = Outcome.escaped;
    // A pocket under stone has an opening to the right, capped by glass.
    run.walls[1][0] = run.walls[1][2] = true;
    run.walls[0][0] = run.walls[0][2] = true;
    final smoke = Parcel(
      1,
      .5,
      2.4,
      -.12,
      -1.2,
      buoyant: true,
      mass: .4,
      energy: 3,
    );
    run.particles.add(smoke);
    for (var i = 1; i <= 4 * HeatEngine.hz; i++) {
      run.advanceFlightTo(i);
      expect(smoke.y, greaterThanOrEqualTo(1.06 - 1e-9));
      if (smoke.y < 2.06 - 1e-9) {
        expect(smoke.x, inInclusiveRange(1.06 - 1e-9, 1.94 + 1e-9));
      }
    }
    expect(smoke.y, closeTo(1.06, .02));
    expect(run.exportedMass, 0);
    expect(run.exportedEnergy, 0);
    pane.received = pane.heatLimit;
    run.advanceFlightTo(7 * HeatEngine.hz);
    expect(run.particles, isEmpty);
    expect(run.exportedMass, .4);
    expect(run.exportedEnergy, 3);
  });

  test('smoke cannot drift through a sealed corner or a closed roof', () {
    final run = scene([], idle)..outcome = Outcome.escaped;
    run.walls[0][1] = run.walls[1][0] = true;
    final smoke = Parcel(1, .8, .4, 1, -1, buoyant: true, mass: 1);
    run.particles.add(smoke);
    run.advanceFlightTo(3 * HeatEngine.hz);
    expect(smoke.x, lessThanOrEqualTo(.94 + 1e-9));
    expect(smoke.y, greaterThanOrEqualTo(.06 - 1e-9));
    expect(run.exportedMass, 0);
  });

  test('enclosed fuel holds its smoke until a face opens', () {
    final fuel = Body(
      1,
      1,
      property: Property.flammable,
      heatLimit: 4,
      mass: 2,
      batches: 4,
      residue: .1,
    )..received = 4 * quanta;
    final pane = gate();
    final run = scene([pane, fuel], idle)..outcome = Outcome.escaped;
    run.walls[1][0] = run.walls[1][2] = run.walls[2][1] = true;
    run.advanceFlightTo(6);
    final smoke = run.particles.singleWhere((p) => p.buoyant);
    expect(smoke.confined, isTrue);
    expect(smoke.vy, 0);
    expect(run.exportedMass, 0);
    pane.received = pane.heatLimit;
    run.advanceFlightTo(7);
    expect(smoke.confined, isFalse);
    expect(smoke.y, lessThan(1));
    expect(smoke.previousY, smoke.y);
    run.advanceFlightTo(3 * HeatEngine.hz);
    expect(run.exportedMass, closeTo(1.8, 1e-8));
  });

  test('recovery alone cannot open an unaddressed gate', () {
    final run = Attempt(Level.firstLight)
      ..y = HeatEngine.waitingY
      ..remaining -= 6 * quanta;
    for (var i = 0; i <= HeatEngine.beat; i++) {
      run.advance();
    }
    expect(run.outcome, Outcome.stalled);
    expect(run.stallReason, StallReason.empty);
    expect(run.heat, lessThan(5));
    expect(run.blockedBy, run.fuel[1]);
  });

  Inscription mark(
    HeatAction action,
    Property target, {
    Property? source,
    Spell reach = Spell.nearby,
  }) => Inscription.assembled((
    action: action,
    source: source,
    target: target,
    reach: reach,
  ));

  final give = mark(HeatAction.give, Property.liquid);
  Attempt play(List<Inscription> marks, int seconds) {
    final run = Attempt(Level.siphon, marks);
    while (run.outcome == null && run.step < seconds * HeatEngine.hz) {
      run.advance();
    }
    return run;
  }

  test('a potential source beyond its own gate cannot be charged first', () {
    final run = Attempt(Level.siphon, [
      mark(HeatAction.give, Property.meltable),
      mark(HeatAction.transfer, Property.liquid, source: Property.meltable),
    ])..advance();
    expect(run.step, 0);
    expect(run.stallReason, StallReason.noSource);
    expect(run.blockedBy, run.waters.first);
  });

  test('two quiet beats on the way to a viable target do not end play', () {
    final run = Attempt(Level.siphon, [
      give,
      mark(
        HeatAction.transfer,
        Property.meltable,
        source: Property.hot,
        reach: Spell.ahead,
      ),
    ]);
    for (var i = 0; i < 2 * HeatEngine.beat; i++) {
      run.advance();
    }
    expect(run.step, 2 * HeatEngine.beat);
    expect(run.casts, isEmpty);
    expect(run.outcome, isNull);
  });

  test('single Liquid glyph stops before waiting for a full recharge', () {
    final run = play([give, const Inscription.empty()], 20);
    expect(run.outcome, Outcome.stalled);
    expect(run.stallReason, StallReason.noMatch);
    expect(run.panes, contains(run.blockedBy));
    expect(run.heat, lessThan(run.capacity));
  });

  for (final target in [Property.hot, Property.liquid]) {
    for (final reversed in [false, true]) {
      test(
        'ordered Give and Take $target runs out before opening glass, reversed=$reversed',
        () {
          final take = mark(HeatAction.take, target);
          final run = play(reversed ? [take, give] : [give, take], 10);
          expect(run.outcome, Outcome.extinguished);
          expect(
            run.stallReason,
            anyOf(StallReason.overload, StallReason.depleted),
          );
        },
      );
    }
  }

  test('distinguish a missing donor from a distant one', () {
    for (final source in [Property.flammable, Property.liquid]) {
      final run = play([
        mark(HeatAction.give, Property.liquid, reach: Spell.ahead),
        mark(
          HeatAction.transfer,
          Property.meltable,
          source: source,
          reach: Spell.ahead,
        ),
      ], 20);
      expect(run.outcome, Outcome.stalled);
      expect(
        run.stallReason,
        source == Property.flammable
            ? StallReason.noSource
            : StallReason.outOfReach,
      );
    }
  });

  test('a donor heated indirectly can still open the gate', () {
    final target = Body(1, 0, property: Property.meltable, heatLimit: 4);
    final water = Body(
      0,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 12,
    );
    final run = scene(
      [target, water],
      const [
        Rule(
          Property.meltable,
          Spell.nearby,
          action: HeatAction.transfer,
          source: Property.liquid,
        ),
        Rule(Property.liquid, Spell.nearby),
      ],
    );
    beat(run);
    expect(target.heat, 0);
    expect(water.heat, 4 * quanta);
    beat(run);
    expect(target.full, isTrue);
    expect(run.hasProperty(target, Property.meltable), isFalse);
    expect(run.hasProperty(target, Property.hot), isFalse);
  });

  test(
    'trace warmth cannot hold vapour indefinitely on different materials',
    () {
      for (final property in [Property.flammable, Property.meltable]) {
        final face = Body(
          1,
          0,
          property: property,
          heatLimit: 32,
          mass: 1,
          batches: 1,
        )..received = 1;
        final pool = Body(1, 3, property: Property.liquid, heatLimit: 16);
        final drop = Condensate(pool, 1.5, 1.08, -1, quanta, 80);
        final run = scene([face, pool], [])..mist.add(drop);
        run.advance();
        expect(drop.phase, Phase.bead);
        face.received = quanta;
        final warm = Condensate(pool, 1.5, 1.08, -1, quanta, 80);
        run.mist.add(warm);
        run.advance();
        expect(warm.phase, Phase.vapour);
        expect(warm.contactSteps, 1);
      }
    },
  );

  test('a dry bed releases only the returning share and combines impacts', () {
    final pool = Body(1, 2, property: Property.liquid, heatLimit: 20, warmup: 4)
      ..received = 16 * quanta;
    final run = scene(
      [gate(), pool],
      const [Rule(Property.liquid, Spell.nearby)],
      y: 1.5,
    );
    run.walls[3][1] = true;
    beat(run);
    expect(pool.bedHeat, 4 * quanta);
    expect(pool.heat, 0);
    expect(run.hasProperty(pool, Property.liquid), isFalse);
    expect(run.hasProperty(pool, Property.hot), isFalse);
    run.mist.clear();
    for (var i = 0; i < 2; i++) {
      run.mist.add(
        Condensate(pool, 1.5, 2.999, 1, quanta ~/ 2, 0)..phase = Phase.falling,
      );
    }
    run.advance();
    expect(run.impacts.single.returned, quanta);
    expect(pool.heat, quanta ~/ 4);
    expect(pool.bedHeat + pool.heat, 4 * quanta);
    expect(run.hasProperty(pool, Property.hot), isTrue);
    expect(
      SurfaceImpact(pool, 1.5, 0, 1).amplitude,
      lessThan(run.impacts.single.amplitude),
    );
  });

  test(
    'a coincident ash grain should resolve without a nonfinite position',
    () {
      final a = scene([gate()], idle)..advance();
      a.particles.add(
        Parcel(1, a.x, a.y, 0, -4 / 120, buoyant: false, mass: 1),
      );
      a.advance();
      expect(a.particles.single.x.isFinite, isTrue);
    },
  );
  test('a moving core should remain outside rock', () {
    final a = scene([gate()], idle, y: 1.5)..velocity = 2;
    a.walls[2][1] = true;
    for (int i = 0; i < 20; i++) {
      a.advance();
      expect(
        a.y + HeatEngine.radius,
        lessThanOrEqualTo(2.0),
        reason: 'step ${a.step}',
      );
    }
  });
  test('a glyph still senses the water as its surface falls behind stone', () {
    int cost(int latent) {
      final water = Body(2, 2, property: Property.liquid, heatLimit: 16)
        ..received = latent;
      final a = scene(
        [gate(), water],
        [const Rule(Property.liquid, Spell.nearby)],
        y: 1.5,
      );
      a.walls[2][1] = true;
      beat(a);
      return a.pulseCost;
    }

    expect(cost(480), 4 * quanta);
    expect(cost(420), 4 * quanta);
  });
  test('a wide liquid should be in Nearby reach from either end', () {
    int cost(double x) {
      final pool = Body(
        0,
        2,
        width: 3,
        property: Property.liquid,
        heatLimit: 16,
      );
      final a = scene(
        [pool],
        [const Rule(Property.liquid, Spell.nearby)],
        x: x,
        y: 1.5,
      );
      beat(a);
      return a.pulseCost;
    }

    expect(cost(2.5), cost(1.5));
  });
  test('an unchanged surface exposure should have a stable total price', () {
    int cost(int n) {
      final pool = Body(1, 3, property: Property.liquid, heatLimit: 16);
      final a = scene([gate(), pool], [], start: 1);
      for (int i = 0; i < n; i++) {
        a.mist.add(
          Condensate(pool, 1.5, 1.075, -1, 16384 ~/ n, 200)..phase = Phase.bead,
        );
      }
      a.wallHeat = 16384;
      beat(a);
      return a.evaporationHeat;
    }

    expect(cost(1024), cost(1));
  });
  test('water competes proportionally for the last few heat quanta', () {
    final pool = Body(1, 3, property: Property.liquid, heatLimit: 128)
      ..received = 128 * quanta;
    final a = scene([gate(), pool], [], start: 1)
      ..step = HeatEngine.beat - 1
      ..remaining = 7
      ..wallHeat = 2 * 64 * quanta;
    for (final x in [1.5, 1.8]) {
      a.mist.add(
        Condensate(pool, x, 1.5, -1, 64 * quanta, 0)..phase = Phase.falling,
      );
    }
    a.advance();
    final vapour = a.mist.where((p) => p.phase == Phase.vapour).toList();
    final budget = 7 + a.recovered;
    expect(a.evaporationHeat, budget);
    expect(a.remaining, 0);
    expect(vapour, hasLength(2));
    expect(vapour.first.latent + vapour.last.latent, 8 * budget);
    expect(vapour.first.latent, greaterThan(vapour.last.latent));
  });

  group('slag in water', () {
    late Body pool;
    late Flow slag;
    late HeatEngine run;
    setUp(() {
      final pane = Body(
        0,
        0,
        property: Property.meltable,
        heatLimit: 32,
        warmup: 24,
        mass: 3,
      )..received = 32 * quanta;
      pool = Body(0, 3, property: Property.liquid, heatLimit: 20, warmup: 4);
      run = scene([pane, pool], []);
      slag = Flow(pane)..liquid = 1;
      run.flows.add(slag);
    });

    test('a falling sheet splashes once, warms the pool, then boils it', () {
      beat(run);
      expect(pool.heat, 0);
      expect(run.impacts, isEmpty);
      while (slag.submergedAt == null &&
          run.step < 2 * HeatEngine.hz &&
          run.outcome == null) {
        run.advance();
      }
      expect(run.impacts.single.step, slag.submergedAt);
      expect(run.impacts.single.volume, 0);
      if (slag.toWater == 0) beat(run);
      expect(slag.toWater, 4 * quanta);
      expect(pool.heat, slag.toWater);
      expect(pool.gap, 0);
      expect(slag.warmthAt(0), 1);
      expect(slag.warmthAt(1), 28 / 32);
      expect(run.mist, isEmpty);
      beat(run);
      expect(run.impacts, hasLength(1));
      expect(slag.heat, 25 * quanta);
      expect(pool.vaporised, 3 * quanta);
      expect(pool.gap, 3 / 16);
      expect(run.mist.every((p) => p.phase == Phase.vapour), isTrue);
      expect(run.mist.fold<double>(0, (n, p) => n + p.mass), pool.gap);
      expect(slag.heat + pool.heat + pool.vaporised, 32 * quanta);
      expect(run.remaining, 24 * quanta);
    });

    test('two drops only pay once and cannot overdraw a shallow pool', () {
      pool
        ..missing = 15 * quanta
        ..received = 4 * quanta;
      slag
        ..caughtAt = 0
        ..drain = 1
        ..settledAt = 0
        ..y = 3.85;
      for (final x in [.25, .75]) {
        slag.rivulets.add(Runoff(x, 3.9, 0, .1));
      }
      beat(run);
      expect(run.impacts, hasLength(2));
      expect(slag.toWater, quanta);
      expect(pool.bedHeat, 4 * quanta);
      expect(pool.gap, 1);
      expect(run.mist.single.mass, 1 / 16);
      beat(run);
      expect(slag.toWater, quanta);
      expect(slag.touchesWater(pool), isFalse);
    });

    test('cool slag only warms the pool, even during the exit flight', () {
      slag
        ..returned = 26 * quanta
        ..settledAt = 0
        ..y = 3.85;
      run.outcome = Outcome.escaped;
      run.advanceFlightTo(120 * HeatEngine.beat);
      expect((pool.heat - slag.heat).abs(), lessThanOrEqualTo(1));
      expect(pool.heat + slag.heat, 6 * quanta);
      expect(pool.heat, slag.toWater);
      expect(pool.vaporised, 0);
      expect(run.mist, isEmpty);
      expect(run.remaining, 24 * quanta);
    });

    test('glass regains air speed when water recedes after a splash', () {
      slag
        ..submergedAt = 0
        ..y = 3.1
        ..speed = 2;
      final drop = Runoff(.5, 3.1, 2, .1)..submergedAt = 0;
      slag.rivulets.add(drop);
      expect(run.hasProperty(drop, Property.spillable), isFalse);
      pool.missing = 12 * quanta;
      expect(run.hasProperty(drop, Property.spillable), isTrue);
      run.advance();
      expect(slag.speed, greaterThan(2));
      expect(drop.vy, greaterThan(2));
      expect(run.impacts, isEmpty);
      drop.landedAt = run.step;
      expect(run.hasProperty(drop, Property.spillable), isFalse);
    });

    test('a splash is not evidence of current contact', () {
      pool.missing = 12 * quanta;
      slag
        ..caughtAt = 0
        ..drain = 1
        ..settledAt = 0
        ..y = 3.85;
      slag.rivulets.add(Runoff(.5, 3.1, 0, .1)..submergedAt = 0);
      beat(run);
      expect(pool.heat, 0);
      expect(slag.toWater, 0);
      expect(slag.touchesWater(pool), isFalse);
    });
  });

  for (final level in [Level.heatThief, Level.threeChimneys]) {
    test('cooling slag cannot defer an impossible gate in ${level.title}', () {
      final run = Attempt(level, [
        mark(HeatAction.give, Property.meltable, reach: Spell.ahead),
      ]);
      while (run.step < 15 * HeatEngine.hz && run.outcome == null) {
        run.advance();
      }
      expect(run.outcome, Outcome.stalled);
      if (level == Level.threeChimneys) {
        // The blocked run ends as soon as the crust lands on the ice.
        expect(run.flows.single.toIce, 8 * quanta);
        expect(run.flows.single.mobile, isFalse);
      } else {
        expect(run.flows.single.toWater, greaterThan(0));
      }
    });
  }

  test(
    'a transfer with no remaining target cannot keep a cooling pool active',
    () {
      final run = Attempt(Level.heatThief, [
        mark(HeatAction.give, Property.meltable, reach: Spell.ahead),
        mark(HeatAction.transfer, Property.flammable, source: Property.hot),
      ]);
      while (run.step < 15 * HeatEngine.hz && run.outcome == null) {
        run.advance();
      }
      expect(run.outcome, Outcome.stalled);
      expect(run.flows.single.toWater, greaterThan(0));
    },
  );

  group('hot slag on ice', () {
    late Body pane, ice;
    late Flow slag;
    late HeatEngine run;
    setUp(() {
      pane = Body(
        0,
        0,
        property: Property.meltable,
        heatLimit: 32,
        warmup: 24,
        mass: 3,
      )..received = 32 * quanta;
      ice = Body(
        0,
        3,
        property: Property.meltable,
        heatLimit: 8,
        meltsToWater: true,
        supportsDeposits: true,
      );
      run = scene([pane, ice], []);
      slag = Flow(pane)..liquid = 1;
      run.flows.add(slag);
    });

    test('a detached pane conducts at the landing face and releases ash', () {
      final grain = Parcel(1, .3, 2.94, 0, .6, buoyant: false, mass: .1);
      run.particles.add(grain);
      beat(run);
      expect(ice.heat, 0);
      expect(slag.conducted, 0);
      expect(grain.deposit, same(run.deposits[(0, 2)]));
      while (!slag.settled &&
          run.step < 2 * HeatEngine.hz &&
          run.outcome == null) {
        run.advance();
      }
      expect(slag.restsOn(ice), isTrue);
      for (var i = 0; i < 3 && ice.solid; i++) {
        beat(run);
      }
      expect(ice.property, Property.liquid);
      expect(slag.conducted, 8 * quanta);
      expect(ice.fusionHeat, slag.conducted);
      expect(slag.heat, 24 * quanta);
      expect(grain.deposit, isNull);
      expect(run.particles, contains(grain));
      run.advance();
      expect(slag.settled, isFalse);
    });

    test('several drops on one face share one transfer and heat reserve', () {
      slag
        ..caughtAt = 0
        ..drain = 1
        ..returned = 4 * quanta;
      for (final x in [.3, .7]) {
        slag.rivulets.add(Runoff(x, 2.9, 0, .1));
      }
      expect(run.hasProperty(slag, Property.hot), isTrue);
      expect(run.hasProperty(slag.rivulets.first, Property.hot), isTrue);
      beat(run);
      expect(ice.received, 28 * quanta ~/ 8);
      expect(slag.conducted, ice.received);
      expect(slag.returned + slag.heat + ice.received, pane.received);
      expect(run.heat, 24);
    });

    test('cold glass and drops in a different column cannot thaw ice', () {
      slag
        ..caughtAt = 0
        ..drain = 1
        ..settledAt = 0
        ..y = 2.85;
      slag.rivulets.add(Runoff(1.5, 2.9, 0, .1));
      beat(run);
      expect(ice.heat, 0);
      slag
        ..returned = pane.received
        ..rivulets.add(Runoff(.5, 2.9, 0, .1));
      expect(run.hasProperty(slag, Property.hot), isFalse);
      beat(run);
      expect(ice.heat, 0);
      expect(slag.conducted, 0);
    });

    test(
      'ice can finish thawing during the exit flight without charging Nib',
      () {
        slag
          ..settledAt = 0
          ..y = 2.85;
        run.outcome = Outcome.escaped;
        run.advanceFlightTo(3 * HeatEngine.beat);
        expect(ice.property, Property.liquid);
        expect(slag.conducted, 8 * quanta);
        expect(run.remaining, 24 * quanta);
        expect(run.step, 0);
      },
    );
  });

  test('runoff should finish before the scene freezes', () {
    final pane = Body(2, 0, property: Property.meltable, heatLimit: 32, mass: 3)
      ..received = 32 * quanta;
    final a = scene([gate(), pane], idle);
    final drop = Runoff(2.5, 1, 1, .1);
    final f = Flow(pane)
      ..caughtAt = 0
      ..settledAt = 0
      ..drain = 1
      ..y = 3.85
      ..rivulets.add(drop);
    a.flows.add(f);
    while (a.step < 120 && a.outcome == null) {
      a.advance();
    }
    expect(a.outcome, isNull, reason: 'step ${a.step}, velocity ${drop.vy}');
  });
}
