import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection.dart';
import 'package:glyph/shaft.dart';

import 'engine_test.dart' show beat, fixture;

void main() {
  test('pool intake depends on available pores and the host rate', () {
    for (final rate in [0.0, 1 / 32, 1 / 8]) {
      final pool = Body(
        0,
        3,
        property: Property.liquid,
        heatLimit: 20,
        warmup: 4,
      );
      final host = Body(
        1,
        3,
        property: Property.flammable,
        heatLimit: 8,
        batches: 4,
        mass: 1,
        poreCapacity: 1 / 8,
        absorptionRate: rate,
      );
      final run = fixture([pool, host], []);
      bool has(Property p) => run.hasProperty(host, p);
      expect(has(Property.porous), isTrue);
      expect(has(Property.flammable), isTrue);
      expect(has(Property.conductive), isTrue);
      expect(has(Property.capillary), isFalse);
      expect(has(Property.absorbent), rate > 0);
      expect(has(Property.wet), isFalse);
      for (var i = 1; i <= 5; i++) {
        beat(run);
        expect(host.boundWater, (rate * i).clamp(0.0, 1 / 8));
        expect(pool.gap, host.boundWater);
        expect(has(Property.wet), rate > 0);
        expect(has(Property.saturated), rate * i >= 1 / 8);
      }
    }
  });

  test(
    'a capillary fuel can pass stored water without drawing from a pool',
    () {
      final pool = Body(
        0,
        3,
        property: Property.liquid,
        heatLimit: 20,
        warmup: 4,
      );
      final donor = Body(
        1,
        3,
        property: Property.flammable,
        heatLimit: 8,
        batches: 4,
        mass: 1,
        poreCapacity: 1 / 8,
        boundWater: 1 / 8,
        capillaryRate: 1 / 32,
        absorptionRate: 0,
      );
      final receiver = Body(
        2,
        3,
        property: Property.porous,
        heatLimit: 12,
        poreCapacity: 1 / 4,
      );
      final run = fixture([pool, donor, receiver], []);
      expect(run.hasProperty(donor, Property.absorbent), isFalse);
      expect(run.hasProperty(donor, Property.capillary), isTrue);
      expect(run.hasProperty(donor, Property.saturated), isTrue);
      beat(run);
      expect(donor.boundWater, 3 / 32);
      expect(receiver.boundWater, 1 / 32);
      expect(run.hasProperty(donor, Property.saturated), isFalse);
      expect(pool.gap, 0);
      beat(run);
      expect(donor.boundWater + receiver.boundWater, 1 / 8);
      expect(receiver.boundWater, 1 / 16);
    },
  );

  test('moss and wick report independent properties in the inspector', () {
    final run = Attempt(Level.thirstyBanks);
    final moss = run.bodies.firstWhere(
      (b) => b.poreCapacity > 0 && b.boundWater == 0,
    );
    expect(run.hasProperty(moss, Property.loose), isTrue);
    expect(run.hasProperty(moss, Property.heavy), isTrue);
    expect(inspectItem(run, moss).state, contains('Flammable · Porous'));
    expect(inspectItem(run, moss).metrics['Pores filled'], '0%');
    beat(run);
    final wet = inspectItem(run, moss);
    expect(wet.state, contains('Flammable · Porous · Wet'));
    expect(wet.details!()['Water']!['Absorbed per beat'], '1/16 cell');
    expect(wet.details!()['Water']!['Through fibres per beat'], 'None');
    final other = Attempt(Level.overTheCrest);
    final wick = other.bodies.firstWhere((b) => b.capillary);
    expect(
      inspectItem(other, wick).details!()['Water']!['Through fibres per beat'],
      '1/32 cell',
    );
    expect(other.hasProperty(wick, Property.flammable), isTrue);
  });

  test('fixed braid and its loose liquid keep separate properties', () {
    for (final salt in [0, Body.waterLatent ~/ 16]) {
      final run = Attempt(Level.plug, [
        const Inscription.assembled((
          action: PhysicalAction.pickUp,
          target: Property.loose,
          source: null,
          reach: Spell.up,
        )),
      ]);
      final braid = run.bodies.firstWhere(
        (b) => run.appearance(b) == Appearance.braid,
      );
      braid.soluteUnits = salt;
      final liquid = run.containedLiquid(braid)!;
      expect(liquid.name, salt == 0 ? 'Water' : 'Brine');
      expect(run.hasProperty(braid, Property.wet), isTrue);
      expect(run.hasProperty(braid, Property.loose), isFalse);
      expect(run.hasProperty(braid, Property.looseWet), isFalse);
      expect(run.hasProperty(liquid, Property.loose), isTrue);
      expect(run.hasProperty(liquid, Property.liquid), isTrue);
      expect(CellSnapshot.capture(run, braid).liquid, liquid.name);
      beat(run);
      final scoop = run.cargo!.loads.single;
      expect(scoop.property, Property.liquid);
      expect(scoop.volume + braid.boundWater, .5);
      expect(scoop.soluteUnits, salt ~/ 2);
      expect(braid.soluteUnits + scoop.soluteUnits, salt);
      expect(run.attached(braid), isTrue);
      braid.boundWater = 0;
      expect(run.hasProperty(liquid, Property.loose), isFalse);
      expect(run.containedLiquid(braid), isNull);
    }
  });

  test('retained water adds Wet without replacing the material property', () {
    final fibre = Body(
      0,
      0,
      property: Property.flammable,
      heatLimit: 8,
      batches: 1,
      mass: 1,
      boundWater: .25,
    );
    final run = fixture([fibre], []);
    expect(run.hasProperty(fibre, Property.flammable), isTrue);
    expect(run.hasProperty(fibre, Property.wet), isTrue);
    fibre.boundWater = 0;
    expect(run.hasProperty(fibre, Property.flammable), isTrue);
    expect(run.hasProperty(fibre, Property.wet), isFalse);
    expect(Property.heatTargets, isNot(contains(Property.wet)));
  });

  test('Nib dries a film without casting and moistens only connected air', () {
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 16);
    final pool = Body(1, 3, property: Property.liquid, heatLimit: 16);
    final run = fixture([pane, pool], []);
    run.walls[1][0] = true;
    final water = Condensate(pool, 1.5, 1.08, -1, quanta, 200);
    run.mist.add(water);
    run.advance();
    expect(run.hasProperty(pane, Property.wet), isTrue);
    expect(run.moistureOf(pane), water.mass);
    expect(run.wetAir, isEmpty);
    while (run.step < HeatEngine.beat) {
      run.advance();
    }
    expect(run.casts, isEmpty);
    expect(pane.received, 0);
    expect(run.hasProperty(pane, Property.wet), isFalse);
    expect(run.hasProperty(pane, Property.meltable), isTrue);
    final paid = run.evaporationHeat;
    expect(paid, greaterThan(0));
    expect(run.remaining + paid, run.startingHeat * quanta);
    expect(run.wallHeat + water.latent, quanta + paid);
    for (int i = 0; i < 4; i++) {
      beat(run);
    }
    expect(run.evaporationHeat, paid);
    expect(run.hasProperty((column: 2, row: 1), Property.wet), isTrue);
    expect(run.hasProperty((column: 0, row: 1), Property.wet), isFalse);
    expect(run.hasProperty((column: 1, row: 0), Property.wet), isFalse);
    expect(
      run.wetAir.values.reduce((a, b) => a + b),
      closeTo(water.mass, 1e-10),
    );
    expect(run.hasProperty(run, Property.wet), isFalse);
  });

  test('a cold pane outside radiant reach keeps its water', () {
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 16);
    final pool = Body(1, 3, property: Property.liquid, heatLimit: 16);
    final run = fixture([pane, pool], [])..y = 2.92;
    run.mist.add(Condensate(pool, 1.5, 1.08, -1, quanta, 200));
    beat(run);
    expect(run.evaporationHeat, 0);
    expect(run.hasProperty(pane, Property.wet), isTrue);
  });

  test('air inspection follows the water out of the opening', () {
    final run = Attempt(Level.siphon, [
      for (final target in [Property.liquid, Property.meltable])
        Inscription.assembled((
          action: target == Property.liquid
              ? HeatAction.transfer
              : HeatAction.give,
          source: target == Property.liquid ? Property.hot : null,
          target: target,
          reach: target == Property.liquid ? Spell.nearby : Spell.ahead,
        )),
    ]);
    final pane = run.panes.last;
    final air = (column: pane.column, row: pane.row + 1);
    while (run.outcome == null && !run.hasProperty(pane, Property.wet)) {
      run.advance();
    }
    expect(inspectItem(run, pane).state, contains('Wet'));
    while (run.outcome == null && run.hasProperty(pane, Property.wet)) {
      run.advance();
    }
    expect(inspectItem(run, pane).state, isNot(contains('Wet')));
    // The film can fall away before the rising vapour reaches this cell.
    while (pane.solid &&
        run.outcome == null &&
        !run.hasProperty(air, Property.wet)) {
      run.advance();
    }
    expect(pane.solid, isTrue);
    expect(inspectItem(run, air).state, startsWith('Wet'));
    expect(
      inspectItem(run, run).heat!()['Heat spent since start'],
      contains('Evaporation'),
    );
    while (run.outcome == null) {
      run.advance();
    }
    expect(run.outcome, Outcome.escaped);
    expect(inspectItem(run, air).state, startsWith('Dry'));
    // The original film has cleared. The slag boiled the right cell
    // after Nib passed, leaving a second plume farther down the shaft.
    expect(run.flows.single.toWater, greaterThan(0));
    expect(
      run.wetAir.keys.every(
        (cell) => cell.column == pane.column && cell.row > air.row,
      ),
      isTrue,
    );
    final plume = run.wetAir.values.reduce((a, b) => a + b);
    expect(plume, greaterThan(1));
    final initialSteam = run.waters.last.vaporised;
    final exported = run.exportedMass;
    run.advanceFlightTo(30 * HeatEngine.hz);
    final extraSteam = run.waters.last.vaporised - initialSteam;
    expect(
      run.exportedMass - exported,
      closeTo(plume + run.waters.last.volumeFor(extraSteam), 1e-8),
    );
    expect(run.wetAir, isEmpty);
  });
}
