import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/engine.dart';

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
  walls: List.generate(4, (_) => List.filled(3, false)),
  exitLeft: 1,
  exitRight: 2,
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
    // Keep the control drop outside Pip’s radiant reach.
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
    expect(run.active, same(transfer));
    expect(run.cursor, 1);
    expect(run.heat, 24);
    expect(source.supplied, 4 * quanta);
    expect(a.conducted, 3 * quanta ~/ 4);
    expect(a.received + source.remaining, 6 * quanta);
    beat(run);
    expect(run.active, same(give));
    expect(run.cursor, 0);
    expect(run.heat, 20);
    beat(run);
    expect(run.active, same(transfer));
    expect(run.coreCost, 0);
    expect(source.remaining, 0);
    expect(a.received, 6 * quanta);
    beat(run);
    expect(run.active, same(give));
    expect(b.received, 8 * quanta);
    beat(run);
    expect(run.active, same(transfer));
    expect(run.donor, same(b));
    expect(b.received, 4 * quanta);
    expect(a.received, 10 * quanta);
    expect(run.spentHeat, 8);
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
        expect(run.transfers, {target: 4 * quanta});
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
    beat(run);
    expect(run.cursor, 0);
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
      expect(run.transfers, {diagonal: 2 * quanta, beside: 2 * quanta});
      expect(outside.received, 3 * quanta ~/ 2);
      expect(outside.received, outside.conducted);
      expect(remote.conducted, -outside.conducted);
      expect(remote.supplied, 0);
      expect(local.supplied, 4 * quanta);
      expect(run.spentHeat, 0);
    },
  );

  test('Nearby checks sight and stops when the only local donor runs dry', () {
    final target = Body(2, 1, property: Property.liquid, heatLimit: 20);
    final hidden = Body(0, 0, property: Property.liquid, heatLimit: 20);
    final far = HeatSource(2, 3, supply: 9);
    final near = HeatSource(0, 2, supply: 3);
    final run = fixture([target, hidden], [transfer], sources: [far, near]);
    run.walls[1][0] = true;
    run.walls[0][1] = true;
    beat(run);
    expect(run.donor, near);
    expect(run.transfers, {target: 3 * quanta});
    expect(far.remaining, 9 * quanta);
    beat(run);
    expect(run.donor, isNull);
    expect(run.transfers, isEmpty);
    expect(far.supplied, 0);
    expect(near.remaining, 0);
    expect(hidden.received, 0);
  });

  test('Nearby waits until Pip can see both ends in one square', () {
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
      if (run.donor != null) {
        expect(run.nearbyCentre, (1, 1));
        expect(run.donor, same(lava));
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
    expect(run.active, isNull);
    expect(run.cursor, 0);
    expect(run.outcome, isNull);
    for (var i = 0; i < 30 && run.outcome == null; i++) {
      beat(run);
    }
    expect(b.full, isTrue);
    expect(run.outcome, Outcome.escaped);
    expect(run.spentHeat, 8);
  });
}
