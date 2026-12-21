import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'bench_banks.dart';
import 'deepworks_test.dart' show advance, marks;
import 'thaw_test.dart' show totals;

HeatEngine _scene(List<Body> bodies, {bool bank = false, bool thaw = false}) =>
    HeatEngine(
      x: 1.5,
      y: 3.5,
      startingHeat: thaw ? 8 : 0,
      capacity: thaw ? 9 : 8,
      frost: true,
      walls: [
        for (final row in [
          '#######',
          '##...##',
          '##...##',
          '#....##',
          '#######',
        ])
          [for (final tile in row.split('')) tile == '#'],
      ],
      exitLeft: -1,
      exitRight: -1,
      bodies: bodies,
      program: [if (thaw) marks('AMr').single.compile()!],
      sockets: {
        for (final b in bodies)
          if (b.solid) (b.column, b.row),
      },
      banks: {...benchBanks(bodies), if (bank) (3, 3): 1},
    );

Body _pool(int x, {double salt = 0}) => Body(
  x,
  3,
  property: Property.liquid,
  heatLimit: Body.waterLimit,
  warmup: Body.waterWarmup,
  solute: salt,
);

Body _solid(
  int x, {
  double water = 0,
  double salt = 0,
  double rate = .125,
  double pores = 0,
}) => Body(
  x,
  3,
  property: Property.porous,
  heatLimit: 12,
  solubility: rate,
  binder: .3125,
  poreCapacity: pores,
  boundWater: water,
  solute: salt,
);

void main() {
  test('splitting a pour does not multiply uptake on one face', () {
    for (final count in [1, 2]) {
      final joint = _solid(3);
      final run = _scene([joint]);
      for (var i = 0; i < count; i++) {
        final v = .5 / count;
        final drop = Load(Property.liquid, v, v, 0);
        run.released.add(
          drop
            ..x = 3.5
            ..y = joint.faceTop - drop.radius,
        );
      }
      advance(run, 1);
      expect(run.released.every((d) => d.settled), isTrue);
      expect(joint.binderUnits, Body.waterLatent * 3 ~/ 16);
      for (final drop in run.released) {
        expect(drop.saturation, .25);
      }
    }
  });

  test('brine and fresh drops share one rate without overfilling either', () {
    for (final reverse in [false, true]) {
      final joint = _solid(3);
      final run = _scene([joint]);
      final fresh = Load(Property.liquid, .25, .25, 0);
      final brine = Load(Property.liquid, .25, .25, 0)
        ..soluteUnits = Body.waterLatent ~/ 4;
      for (final drop in reverse ? [brine, fresh] : [fresh, brine]) {
        run.released.add(
          drop
            ..x = 3.5
            ..y = joint.faceTop - drop.radius,
        );
        expect(run.hasProperty(drop, Property.liquid), isTrue);
        expect(run.hasProperty(drop, Property.wet), isTrue);
      }
      advance(run, 1);
      expect(joint.binderUnits, Body.waterLatent ~/ 4);
      expect(brine.solute, .25);
      expect(fresh.solute, .0625);
      expect(run.hasProperty(brine, Property.solutionSaturated), isTrue);
    }
  });

  test('full pores and a saturated solution are independent properties', () {
    final fresh = _solid(2, water: .5, pores: .5);
    final brine = _solid(3, water: .25, salt: .25, pores: .5);
    final inert = _solid(4, water: .5, pores: .5, rate: 0);
    final run = _scene([fresh, brine, inert]);
    expect(run.hasProperty(fresh, Property.saturated), isTrue);
    expect(run.hasProperty(fresh, Property.solutionSaturated), isFalse);
    expect(run.hasProperty(brine, Property.saturated), isFalse);
    expect(run.hasProperty(brine, Property.solutionSaturated), isTrue);
    expect(run.hasProperty(inert, Property.soluble), isFalse);
    advance(run, 1);
    expect(fresh.solute, .125);
    expect(brine.binderUnits, Body.waterLatent * 5 ~/ 16);
    expect(inert.solute, 0);
    advance(run, 4);
    expect(fresh.solid, isFalse);
    expect(fresh.boundWater, 0);
    expect(run.released.single.solute, .3125);
    expect(run.released.single.volume, .5);
  });

  test('mixing follows open liquid faces, including a newly opened bed', () {
    for (final bank in [true, false]) {
      final a = _pool(2, salt: 1), b = _pool(3);
      final run = _scene([a, b], bank: bank);
      advance(run, 1);
      expect(a.saturation, bank ? 1 : .5);
      expect(b.saturation, bank ? 0 : .5);
    }
    final a = _pool(2), b = _solid(3);
    final run = _scene([a, b]);
    final before = totals(run);
    advance(run, 1);
    expect(a.solute, .125);
    advance(run, 4);
    expect(b.property, Property.liquid);
    expect(a.liquidDepth, .5);
    expect(b.liquidDepth, .5);
    expect(a.solute + b.solute, .3125);
    expect(totals(run), before);
  });

  test('a bank separates the solid from a neighbouring pool', () {
    final a = _pool(2), b = _solid(3);
    final run = _scene([a, b], bank: true);
    advance(run, 3);
    expect(a.solute, 0);
    expect(b.binderUnits, Body.waterLatent * 5 ~/ 16);
  });

  test('a thaw creates a solvent without a scoop or Drop', () {
    final ice = Body(
      2,
      3,
      property: Property.meltable,
      heatLimit: 8,
      meltsToWater: true,
    )..received = 4 * quanta;
    final b = _solid(3, rate: .0625);
    final run = _scene([ice, b], thaw: true);
    final before = totals(run);
    advance(run, 5);
    expect(ice.property, Property.liquid);
    expect(ice.solute, greaterThan(0));
    expect(ice.solute, lessThanOrEqualTo(.0625 * 5));
    expect(ice.soluteUnits + b.binderUnits, Body.waterLatent * 5 ~/ 16);
    expect(totals(run), before);
  });

  test('salt passes from a dripping sponge to a surface or open pores', () {
    for (final pores in [0.0, .5]) {
      final sponge = Body(
        3,
        1,
        property: Property.porous,
        heatLimit: 12,
        poreCapacity: .5,
        boundWater: .25,
        solute: .125,
        seep: .25,
      );
      final b = _solid(3, pores: pores);
      final run = _scene([sponge, b]);
      advance(run, 1);
      expect(run.released.single.saturation, .5);
      expect(sponge.solute, 0);
      advance(run, 40);
      expect(b.binderUnits, Body.waterLatent * 3 ~/ 16);
      if (pores == 0) {
        expect(run.released.single.saturation, 1);
      } else {
        expect(b.boundWater, .25);
        expect(b.saturation, 1);
      }
    }
  });

  test('a wick passes brine one seam per beat', () {
    final water = _pool(2, salt: .5);
    final wick = Body(
      3,
      3,
      property: Property.porous,
      heatLimit: 12,
      poreCapacity: .5,
      absorptionRate: .125,
      capillaryRate: .125,
    );
    final end = _solid(4, rate: 0, pores: .5);
    final run = _scene([water, wick, end]);
    advance(run, 1);
    expect(water.saturation, .5);
    expect(wick.saturation, .5);
    expect(end.solute, 0);
    advance(run, 1);
    expect(end.boundWater, .125);
    expect(end.saturation, .5);
    expect(water.solute + wick.solute + end.solute, .5);
  });

  test('solubility coexists with Meltable, independent of porosity', () {
    final water = _pool(2);
    final pane = Body(
      3,
      3,
      property: Property.meltable,
      heatLimit: 8,
      solubility: .0625,
      binder: .25,
    );
    final run = _scene([water, pane]);
    expect(run.hasProperty(pane, Property.meltable), isTrue);
    expect(run.hasProperty(pane, Property.soluble), isTrue);
    expect(run.hasProperty(pane, Property.porous), isFalse);
    advance(run, 1);
    expect(water.solute, .0625);
    expect(pane.received, 0);
    advance(run, 5);
    expect(pane.solid, isFalse);
    expect(pane.solute + water.solute, .25);
  });
}
