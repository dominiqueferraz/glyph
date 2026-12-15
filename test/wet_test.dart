import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection.dart';
import 'package:glyph/shaft.dart';

import 'engine_test.dart' show beat, fixture;

void main() {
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

  test('Pip dries a film without casting and moistens only connected air', () {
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
      inspectItem(run, run).details!()['Heat since start'],
      contains('Evaporation'),
    );
    while (run.outcome == null) {
      run.advance();
    }
    expect(run.outcome, Outcome.escaped);
    expect(inspectItem(run, air).state, startsWith('Dry'));
    // The original film has cleared. The slag boiled the right cell
    // after Pip passed, leaving a second plume farther down the shaft.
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
