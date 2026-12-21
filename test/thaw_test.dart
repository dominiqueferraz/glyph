import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

Inscription give(Property target, [Spell reach = Spell.ahead]) =>
    Inscription.assembled((
      action: HeatAction.give,
      source: null,
      target: target,
      reach: reach,
    ));

Inscription transfer(Property target, [Spell reach = Spell.ahead]) =>
    Inscription.assembled((
      action: HeatAction.transfer,
      source: Property.hot,
      target: target,
      reach: reach,
    ));

// Include the heat of fusion and the moisture that left the fibres, even
// when their original square now contains a different material.
(double, double) totals(HeatEngine a) {
  var energy =
      a.heat -
      (a.frost ? -1 : 1) * (a.recoveredHeat - a.boundCost / quanta) +
      a.exportedEnergy -
      a.contactHeat / quanta +
      a.wallHeat / quanta;
  // The original pane records all the heat it absorbed. Remove the
  // energy now counted in ice, water or steam, just as we remove the return to Nib.
  for (final flow in a.flows) {
    energy -= flow.conducted / quanta;
  }
  var mass = a.exportedMass;
  for (final load in [...?a.cargo?.loads, ...a.released]) {
    mass += load.mass;
    energy += load.heat / quanta;
  }
  for (final source in a.sources) {
    energy += source.remaining / quanta;
  }
  for (final b in a.bodies) {
    mass += b.boundWater;
    if (b.property == Property.loose) mass += b.mass;
    if (b.property == Property.flammable) {
      energy += b.energy;
      mass += b.fraction * b.mass;
    } else {
      energy += (b.received - b.vaporised + b.fusionHeat) / quanta;
      if (b.frozenBed) {
        mass += b.iceDepth;
      } else if (b.meltsToWater && b.solid) {
        mass += 1;
      }
      if (b.property == Property.liquid) mass += b.liquidDepth + b.iceDepth;
    }
  }
  for (final p in a.particles) {
    mass += p.mass;
    energy += p.energy;
  }
  for (final d in a.deposits.values) {
    mass += d.mass;
    energy += d.energy;
  }
  for (final p in a.mist) {
    mass += p.mass;
    if (p.phase == Phase.vapour) energy += p.latent / quanta;
  }
  return (energy, mass);
}

final burn = give(Property.flammable),
    spread = give(Property.flammable, Spell.nearby);
final melt = give(Property.meltable), boil = give(Property.liquid);
final heatFuel = transfer(Property.flammable, Spell.nearby),
    heatPane = transfer(Property.meltable);
Inscription takeHot(Spell reach) => Inscription.assembled((
  action: HeatAction.take,
  source: null,
  target: Property.hot,
  reach: reach,
));
final split = transfer(Property.meltable, Spell.nearby);
const fromWater = Inscription.assembled((
  action: HeatAction.transfer,
  source: Property.liquid,
  target: Property.meltable,
  reach: Spell.ahead,
));

// Each entry records a required waypoint and an independent program.
final routes = <Level, List<(int, int, List<Inscription>)>>{
  Level.frozenSill: [
    (2, 6, [split, boil]),
    (2, 6, [melt, transfer(Property.liquid, Spell.downRight)]),
  ],
  Level.otherDiamond: [
    (4, 5, [heatPane, burn]),
    (3, 5, [split, burn]),
  ],
  Level.foundry: [
    (3, 2, [heatFuel, heatPane]),
    (3, 2, [takeHot(Spell.nearby), heatFuel, melt]),
  ],
  Level.coldShoulder: [
    (2, 5, [takeHot(Spell.right), burn, melt]),
    (1, 6, [transfer(Property.flammable, Spell.left), melt]),
  ],
  Level.longFuse: [
    (2, 5, [spread, spread, melt]),
    (3, 4, [split, melt]),
  ],
  Level.cistern: [
    (4, 6, [burn, melt]),
    (4, 6, [spread, boil, melt]),
  ],
  Level.thirstyBanks: [
    (2, 6, [transfer(Property.liquid, Spell.downRight), burn]),
    (2, 6, [boil, burn, burn]),
  ],
  Level.firebreak: [
    (2, 5, [transfer(Property.flammable, Spell.nearby), burn]),
    (3, 5, [split, burn]),
  ],
  Level.heatThief: [
    (4, 6, [melt, takeHot(Spell.down)]),
    (4, 6, [melt, boil]),
  ],
  Level.threeChimneys: [
    (2, 0, [split, fromWater, melt, burn]),
    (0, 0, [split, heatPane, melt, spread]),
    (0, 0, [split, melt, spread]),
    (2, 0, [split, give(Property.meltable, Spell.nearby), burn]),
    (4, 0, [melt, takeHot(Spell.nearby), burn]),
  ],
};

void main() {
  test('The Other Diamond runs out of heat with Give even after Take', () {
    final take = takeHot(Spell.down);
    for (final program in [
      [melt, burn],
      [melt, take, take, burn],
    ]) {
      final run = Attempt(Level.otherDiamond, program);
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, Outcome.extinguished);
      expect(run.panes.single.solid, isTrue);
      if (program.contains(take)) {
        expect(run.sources.single.remaining, lessThan(36 * quanta));
      }
    }
  });

  test('Transfer Ahead misses the side wells that Nearby can use', () {
    for (final pane in [heatPane, split]) {
      final a = Attempt(Level.frozenSill, [pane, boil]);
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
      }
      final nearby = pane == split;
      expect(a.outcome, nearby ? Outcome.escaped : Outcome.stalled);
      expect(
        a.sources.map((s) => s.remaining / quanta),
        everyElement(nearby ? 26 : 30),
      );
    }
  });

  test(
    'reversing the Frozen Sill slots delays heating the new water by one pass',
    () {
      int firstWaterHeat(List<Inscription> marks) {
        final run = Attempt(Level.frozenSill, marks);
        final ice = run.bodies.singleWhere((cell) => cell.meltsToWater);
        while (run.outcome == null && run.step < 5 * HeatEngine.hz) {
          run.advance();
          if (run.step % HeatEngine.beat != 0) continue;
          if (run.casts.any((c) => c.rule.target == Property.liquid)) {
            expect(run.casts.last.transfers, {ice: 4 * quanta});
            expect(ice.property, Property.liquid);
            expect(ice.thaw?.step, lessThanOrEqualTo(run.step));
            expect(ice.thaw?.warmth, greaterThan(0));
            expect(ice.thaw!.depths.values, [1, 1, 1]);
            return run.step;
          }
        }
        fail('No water heated');
      }

      final forward = firstWaterHeat([split, boil]);
      final reverse = firstWaterHeat([boil, split]);
      expect(reverse, forward + HeatEngine.beat);
    },
  );

  test('Nib clears the Frozen Sill ledge when the pool rises mid-climb', () {
    final run = Attempt(Level.frozenSill, [
      split,
      transfer(Property.liquid, Spell.nearby),
    ]);
    var closedAtTurn = false;
    while (run.outcome == null && run.step < 20 * HeatEngine.hz) {
      final open = run.waters.first.passable;
      run.advance();
      if (open && !run.waters.first.passable && run.y.floor() == 1) {
        closedAtTurn = true;
      }
      if (run.y < 2 && run.x > 3.5) {
        expect(run.y + HeatEngine.radius, lessThanOrEqualTo(2));
      }
    }
    expect(closedAtTurn, isTrue);
    expect(run.outcome, Outcome.escaped);
  });

  test('the upper lava heats the pool diagonally across Nib', () {
    final run = Attempt(Level.frozenSill, [
      melt,
      transfer(Property.liquid, Spell.downRight),
    ]);
    final lava = run.sources.singleWhere((s) => s.row == 4);
    final water = run.waters.firstWhere((b) => b.column == 2);
    final ice = run.bodies.singleWhere((b) => b.meltsToWater);
    while (run.outcome == null && run.step < forecastSteps) {
      run.advance();
      if (run.step % HeatEngine.beat != 0) continue;
      for (final cast in run.casts.where((c) => c.rule.aimedTransfer)) {
        expect((run.x.floor(), run.y.floor()), (1, 5));
        expect(cast.donor, same(lava));
        expect(cast.transfers.keys.single, same(water));
        expect(run.visibleCasts, contains(cast));
      }
    }
    expect(lava.supplied, greaterThan(0));
    expect(ice.fusionHeat, 8 * quanta);
    expect(run.outcome, Outcome.escaped);
  });

  test('the same water cell accepts inflow after boiling its first fill', () {
    final run = Attempt(Level.frozenSill, [
      give(Property.liquid, Spell.nearby),
    ]);
    final heated = run.waters.first;
    final (energy, mass) = totals(run);
    while (run.outcome == null && run.step < 18 * HeatEngine.beat) {
      run.advance();
      if (run.step % HeatEngine.beat != 0) continue;
      final (e, m) = totals(run);
      expect(e, closeTo(energy, 1e-7));
      expect(m, closeTo(mass, 1e-7));
      if (run.step >= 216) {
        expect(run.casts.single.transfers.keys, [heated]);
        expect(run.waters.first.gap, run.waters.last.gap);
      }
    }
    expect(run.step, 18 * HeatEngine.beat);
    expect(heated.returned, 0);
    expect(heated.vaporised, greaterThan(Body.waterLatent));
    expect(heated.gap, lessThan(1));
  });

  test('a pane holds ash until it releases, then the same grain falls', () {
    final run = Attempt(Level.otherDiamond, [heatPane, burn]);
    final glass = run.panes.single;
    final grain = Parcel(
      1,
      4.5,
      4.9,
      0,
      .6,
      buoyant: false,
      mass: .175,
      energy: .15,
    );
    run.particles.add(grain);
    while (run.step < HeatEngine.hz && run.outcome == null) {
      run.advance();
    }
    expect(run.hasProperty(glass, Property.supportsDeposits), isTrue);
    expect(grain.deposit, isNotNull);
    expect(grain.deposit, run.deposits[(4, 4)]);
    while (!glass.full && run.step < 3 * HeatEngine.hz && run.outcome == null) {
      run.advance();
    }
    expect(run.hasProperty(glass, Property.supportsDeposits), isFalse);
    expect(run.deposits, isEmpty);
    expect(run.particles, contains(grain));
    expect(grain.deposit, isNull);
    expect(grain.mass, .175);
    expect(grain.energy, .15);
  });

  test('ash settles on the ice, then falls again when the ice thaws', () {
    final run = Attempt(Level.threeChimneys, [melt, takeHot(Spell.left), burn]);
    final grains = [
      for (var i = 0; i < 3; i++)
        Parcel(
          i,
          4.25 + i * .12,
          5.94,
          0,
          .6,
          buoyant: false,
          mass: .175,
          energy: .15,
        ),
    ];
    run.particles.addAll(grains);
    for (var i = 0; i < 12; i++) {
      run.advance();
    }
    final pile = run.deposits[(4, 5)]!;
    final ice = run.bodies.singleWhere((b) => b.meltsToWater);
    expect(run.hasProperty(ice, Property.supportsDeposits), isTrue);
    expect(run.hasProperty(ice, Property.spillable), isFalse);
    expect(pile.grains, 3);
    expect(pile.energy, closeTo(.45, 1e-9));
    expect(pile.mass, closeTo(.525, 1e-9));
    expect(grains.every((p) => p.deposit == pile), isTrue);
    while (run.step < 6 * HeatEngine.hz &&
        run.outcome == null &&
        run.deposits.containsKey((4, 5))) {
      run.advance();
    }
    expect(run.waters.any((b) => b.meltsToWater), isTrue);
    expect(run.hasProperty(ice, Property.supportsDeposits), isFalse);
    expect(run.hasProperty(ice, Property.spillable), isTrue);
    expect(run.hasProperty(ice, Property.needsAttachment), isFalse);
    expect(run.particles, containsAll(grains));
    expect(grains.every((p) => p.deposit == null), isTrue);
    for (var i = 0; i < HeatEngine.hz; i++) {
      run.advance();
    }
    expect(run.deposits[(4, 6)]!.mass, closeTo(pile.mass, 1e-9));
    expect(run.deposits[(4, 6)]!.energy, closeTo(pile.energy, 1e-9));
  });

  for (final level in routes.keys) {
    test('${level.title} has no automatic escape', () {
      final run = Attempt(level);
      while (run.outcome == null && run.step < 1200) {
        run.advance();
      }
      expect(run.outcome, Outcome.stalled);
      expect(run.stallReason, StallReason.empty);
    });
    for (final (index, (x, y, program)) in routes[level]!.indexed) {
      test('${level.title} via ${program.map((g) => g.label).join(", ")}', () {
        final run = Attempt(level, program);
        final (energy, mass) = totals(run);
        final path = <(int, int)>{};
        final donors = <ThermalCell>{};
        final used = <Rule>{};
        var liquidCasts = 0;
        while (run.outcome == null && run.step < 30 * HeatEngine.hz) {
          run.advance();
          path.add((run.x.floor(), run.y.floor()));
          if (run.step % HeatEngine.beat != 0) continue;
          expect(
            run.spillRisks,
            isEmpty,
            reason: 'uncontained liquid at step ${run.step}',
          );
          expect(
            run.deposits.values.every(run.depositSupported),
            isTrue,
            reason: 'ash at ${run.deposits.keys} on step ${run.step}',
          );
          for (final cast in run.casts) {
            if (cast.donor case final source?) donors.add(source);
            used.add(cast.rule);
            if (cast.rule.target == Property.liquid) liquidCasts++;
          }
          final (currentEnergy, currentMass) = totals(run);
          expect(
            currentMass,
            closeTo(mass, 1e-7),
            reason: 'mass on step ${run.step}',
          );
          expect(
            currentEnergy,
            closeTo(energy, 1e-7),
            reason: 'heat on step ${run.step}',
          );
        }
        expect(run.outcome, Outcome.escaped);
        expect(path, contains((x, y)));
        expect(used, containsAll(run.program));
        switch (level) {
          case Level.frozenSill:
            expect(run.waters, hasLength(3));
            expect(run.heat, index == 0 ? lessThan(30) : greaterThan(34));
          case Level.coldShoulder:
            if (index == 1) expect(donors.any(run.sources.contains), isTrue);
          case Level.threeChimneys:
            expect(run.x.floor(), x);
            if (x == 4) {
              run.advanceFlightTo(HeatEngine.hz);
              expect(run.deposits[(4, 6)]?.grains, greaterThan(1));
              expect(run.deposits.containsKey((4, 5)), isFalse);
              expect(run.deposits.values.every(run.depositSupported), isTrue);
              final slag = run.flows.single;
              expect(slag.toIce, 8 * quanta);
              expect(slag.toWater, greaterThan(0));
              expect(slag.heat + slag.conducted + slag.returned, 32 * quanta);
              // The last fraction hardens on contact with the ice.
              expect(slag.rivulets, hasLength(2));
              expect(slag.mobile, isFalse);
              expect(slag.coating, isFalse);
              expect(slag.drain, lessThan(1));
              expect(slag.settled, isTrue);
              for (final d in slag.rivulets) {
                expect(d.submergedAt, isNotNull);
                expect(d.y + d.radius, closeTo(7, 1e-8));
              }
            }
            expect(run.panes.where((p) => p.full).single.column, x);
            expect(run.bodies.singleWhere((b) => b.hangs).solid, x != 0);
            expect(
              run.waters.singleWhere((b) => b.meltsToWater).fusionHeat,
              8 * quanta,
            );
            for (var row = 0; row < 6; row++) {
              expect(path, contains((x, row)));
            }
          case Level.otherDiamond:
            expect(run.panes.single.full, index == 0);
            expect(run.sources.single.remaining, index == 0 ? 4 * quanta : 0);
            if (program.first == split) {
              // The right-hand shower lands on the pane above the lava.
              expect(run.deposits[(4, 4)]?.grains ?? 0, greaterThan(0));
              expect(run.deposits.containsKey((4, 6)), isFalse);
            }
            expect(
              run.waters.any((b) => b.fusionHeat > 0),
              program.first == split,
            );
          case Level.longFuse || Level.firebreak:
            expect(
              run.fuel.singleWhere((b) => b.initialRow == 5).passable,
              index == 0,
            );
            if (level == Level.firebreak) {
              final link = run.bodies.singleWhere((b) => b.poreCapacity > 0);
              expect(link.boundWater, index == 0 ? 0 : .4);
            }
          case Level.thirstyBanks:
            expect(run.bodies.any((b) => b.boundWater > 0), isTrue);
            expect(liquidCasts, greaterThan(0));
            expect(run.heat, index == 0 ? greaterThan(20) : lessThan(19));
          case Level.cistern || Level.heatThief:
            expect(run.waters.length, index == 0 ? 5 : 6);
            expect(liquidCasts > 0, index == 1);
          case Level.foundry:
            expect(run.given, index == 0 ? isZero : greaterThan(0));
          default:
            fail('Missing physical check for ${level.name}');
        }
      });
    }
  }
}
