import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

HeatEngine scene(
  List<Rule> rules, {
  List<Body> bodies = const [],
  List<HeatSource> lava = const [],
  int start = 12,
}) => HeatEngine(
  x: 1.5,
  y: 1.82,
  startingHeat: start,
  capacity: 24,
  walls: List.generate(5, (_) => List.filled(4, false)),
  exitLeft: 1,
  exitRight: 2,
  bodies: bodies,
  program: rules,
  sources: lava,
);

void beat(HeatEngine run) {
  for (var i = 0; i < HeatEngine.beat; i++) {
    run.advance();
  }
}

void main() {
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
      expect(run.donor, same(store));
      expect(run.glyphDelta(store), -3 * quanta);
      expect(run.glyphDelta(target), 3 * quanta);
      expect(run.coreCost, 0);
      expect(run.hasProperty(store, Property.hot), isFalse);
      expect(run.hasProperty(target, Property.hot), isTrue);
      beat(run);
      expect(run.active, same(takeHot));
      expect(target.heat, 0);
      expect(run.taken, 3 * quanta);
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
        final lava = HeatSource(3, 4, supply: 12);
        final rule = Rule(
          material,
          Spell.nearby,
          action: action,
          source: action == HeatAction.transfer ? Property.hot : null,
        );
        final run = scene([rule], bodies: [cell], lava: [lava]);
        beat(run);
        expect(run.active, rule);
        final cost = switch (action) {
          HeatAction.give => 4,
          HeatAction.take => -4,
          HeatAction.transfer => 0,
        };
        expect(run.coreCost, cost * quanta);
        expect(run.remaining, (12 - cost) * quanta + run.recovered);
        expect(run.spentHeat, action == HeatAction.give ? 4 : 0);
        expect(lava.supplied, action == HeatAction.transfer ? 4 * quanta : 0);
        expect(cell.received, action == HeatAction.take ? 0 : 8 * quanta);
        expect(
          cell.received + run.remaining + lava.remaining,
          28 * quanta + run.recovered,
        );
      }
    });
  }

  test('Liquid transfers only available heat from remote water and never falls back', () {
    final water = Body(
      3,
      4,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 3,
    )..received = 7 * quanta;
    final glass = Body(1, 0, property: Property.meltable, heatLimit: 2);
    final reserve = HeatSource(0, 2, supply: 30);
    const move = Rule(
      Property.meltable,
      Spell.ahead,
      action: HeatAction.transfer,
      source: Property.liquid,
    );
    final run = scene([move], bodies: [glass, water], lava: [reserve]);
    beat(run);
    expect(run.donor, same(water));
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
    expect(pane.received, quanta);
    beat(next);
    expect(next.active?.action, HeatAction.give);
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
    expect(run.transfers, {warm: 4 * quanta});
    expect(cold.received, 0);
  });

  test(
    'The Siphon can heat glass from the warmed pool and other Hot cells',
    () {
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
              final donor = run.donor;
              if (run.step % HeatEngine.beat == 0 && donor != null) {
                donors.add(donor);
                expect(run.coreCost, 0);
                expect(run.transfers.containsKey(donor), isFalse);
              }
            }
            expect(run.outcome, Outcome.escaped);
            expect(donors.any(run.waters.contains), isTrue);
            expect(donors.any(run.sources.contains), isTrue);
            expect(
              run.panes.where((p) => p.full).length,
              glass == Spell.nearby ? 2 : 1,
            );
          }
        }
      }
    },
  );

  test('a split Give cannot keep Pip alive on a rounding remainder', () {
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
      [const Rule(Property.liquid, Spell.nearby, action: HeatAction.take)],
      bodies: [pool],
    );
    beat(run);
    expect(run.taken, 2 * quanta);
    expect(pool.heat, 0);
    expect(pool.vaporised, 5 * quanta);
    expect(pool.gap, 5 / 18);
    beat(run);
    expect(run.active, isNull);
    expect(run.taken, 2 * quanta);
  });

  test('Take splits the available space and stops when Pip is full', () {
    final left = HeatSource(0, 2, supply: 30);
    final right = HeatSource(2, 2, supply: 30);
    final far = HeatSource(2, 4, supply: 30);
    final run = scene([takeHot], lava: [left, right, far], start: 23);
    beat(run);
    expect(run.hasProperty(left, Property.hot), isTrue);
    expect(run.transfers, {left: -left.supplied, right: -right.supplied});
    expect(left.supplied, right.supplied);
    expect(run.taken, quanta - run.recovered);
    expect(run.heat, 24);
    expect(far.supplied, 0);
    beat(run);
    expect(run.active, isNull);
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
    expect(run.transfers, isEmpty);
    expect(right.supplied, 0);
    final pane = Body(1, 0, property: Property.meltable, heatLimit: 16)
      ..received = 5 * quanta;
    final ahead = scene(run.program, bodies: [pane]);
    beat(ahead);
    expect(ahead.transfers, {pane: -4 * quanta});
    expect(blocked.supplied, 0);
    expect(far.supplied, 0);
  });

  test('Transfer requires a different lava cell and Give can refill lava', () {
    final local = HeatSource(1, 2, supply: 30)..supplied = quanta;
    final run = scene(
      [moveHot, const Rule(Property.hot, Spell.nearby)],
      lava: [local],
    );
    beat(run);
    expect(run.active?.action, HeatAction.give);
    expect(run.transfers, {local: quanta});
    expect(local.remaining, local.supply);
    beat(run);
    expect(run.active, isNull);
    local.supplied = 3 * quanta;
    final remote = HeatSource(3, 4, supply: 8);
    final transfer = scene([moveHot], lava: [local, remote]);
    beat(transfer);
    expect(transfer.donor, remote);
    expect(transfer.transfers, {local: 3 * quanta});
    expect(local.remaining, local.supply);
    expect(remote.remaining, 5 * quanta);
    expect(transfer.coreCost, 0);
  });
}
