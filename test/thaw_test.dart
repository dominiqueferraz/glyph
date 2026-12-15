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
(double, double) totals(Attempt a) {
  var energy =
      a.heat -
      a.recoveredHeat +
      a.exportedEnergy -
      a.contactHeat / quanta +
      a.wallHeat / quanta;
  var mass = a.exportedMass;
  for (final source in a.sources) {
    energy += source.remaining / quanta;
  }
  for (final b in a.bodies) {
    mass += b.boundWater;
    if (b.property == Property.flammable) {
      energy += b.energy;
      mass += b.fraction * b.mass;
    } else {
      energy += (b.received - b.vaporised + b.fusionHeat) / quanta;
      if (b.meltsToWater && b.solid) mass += 1;
      if (b.property == Property.liquid) mass += 1 - b.gap;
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

void main() {
  final burn = give(Property.flammable),
      spread = give(Property.flammable, Spell.nearby);
  final melt = give(Property.meltable), boil = give(Property.liquid);
  final heatFuel = transfer(Property.flammable),
      heatPane = transfer(Property.meltable);
  final split = transfer(Property.meltable, Spell.nearby);
  // Each entry records a required waypoint and an independent program.
  final routes = <Level, List<(int, int, List<Inscription>)>>{
    Level.frozenSill: [
      (2, 6, [heatPane, boil]),
      (2, 6, [melt, transfer(Property.liquid)]),
    ],
    Level.otherDiamond: [
      (4, 5, [melt]),
      (3, 5, [split]),
    ],
    Level.foundry: [
      (3, 2, [burn, heatPane]),
      (3, 2, [heatFuel, melt]),
    ],
    Level.coldShoulder: [
      (2, 5, [burn, heatFuel]),
      (2, 5, [spread]),
    ],
    Level.longFuse: [
      (2, 5, [spread]),
      (3, 5, [melt]),
    ],
    Level.cistern: [
      (4, 6, [burn]),
      (4, 6, [spread, boil]),
    ],
    Level.thirstyBanks: [
      (2, 6, [burn]),
      (2, 6, [boil, burn]),
    ],
    Level.firebreak: [
      (2, 5, [transfer(Property.flammable, Spell.nearby)]),
      (3, 5, [heatPane]),
    ],
    Level.heatThief: [
      (4, 6, [heatFuel]),
      (4, 6, [burn, boil]),
    ],
    Level.threeChimneys: [
      (2, 0, [melt]),
      (0, 0, [spread]),
      (4, 0, [split]),
    ],
  };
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
        final run = Attempt(level, [
          ...program,
          if (program.length < level.slotCount) const Inscription.empty(),
        ]);
        final (energy, mass) = totals(run);
        final path = <(int, int)>{};
        final donors = <ThermalCell>{};
        final used = <Rule>{};
        var liquidCasts = 0;
        while (run.outcome == null && run.step < 25 * HeatEngine.hz) {
          run.advance();
          if (level == Level.threeChimneys && run.step <= HeatEngine.beat * 3) {
            expect((run.x, run.y), (2.5, 6.5));
          }
          path.add((run.x.floor(), run.y.floor()));
          if (run.step % HeatEngine.beat != 0) continue;
          if (run.donor case final source?) donors.add(source);
          if (run.active case final rule?) used.add(rule);
          if (run.active?.target == Property.liquid) liquidCasts++;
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
            expect(run.heat, index == 0 ? lessThan(30) : greaterThan(45));
          case Level.coldShoulder:
            if (index == 0) expect(donors.any(run.sources.contains), isTrue);
          case Level.otherDiamond || Level.threeChimneys:
            final pane = run.panes.single;
            expect(pane.full, index == 0);
            if (level == Level.threeChimneys) {
              expect(run.x.floor(), x);
              expect(run.fuel.single.solid, index != 1);
              expect(run.bodies.singleWhere((b) => b.hangs).solid, index != 1);
              for (var row = 0; row < 6; row++) {
                expect(path, contains((x, row)));
              }
            }
            expect(
              run.waters.any((b) => b.fusionHeat > 0),
              program.single == split,
            );
          case Level.longFuse || Level.firebreak:
            expect(run.fuel.single.passable, index == 0);
            if (level == Level.firebreak) {
              final link = run.bodies.singleWhere((b) => b.poreCapacity > 0);
              expect(link.boundWater, index == 0 ? 0 : .4);
            }
          case Level.thirstyBanks:
            expect(run.bodies.any((b) => b.boundWater > 0), isTrue);
            expect(liquidCasts > 0, index == 1);
          case Level.cistern || Level.heatThief:
            expect(run.waters.length, index == 0 ? 5 : 6);
            expect(liquidCasts > 0, index == 1);
          case Level.foundry:
            expect(run.heat, index == 0 ? greaterThan(30) : lessThan(15));
          default:
            fail('Missing physical check for ${level.name}');
        }
      });
    }
  }
}
