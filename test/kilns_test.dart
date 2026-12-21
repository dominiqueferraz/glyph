import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show advance, checkedRun, marks, run;

// Two ways through, followed by a related program that gets stuck.
const routes = {
  Level.firstDraw: ('Cl D', 'Cl 2 D', 'Cx D'),
  Level.tap: ('THM THM THF', 'THM THF', 'THM THM'),
  Level.hopper: ('Cl Cz D', 'Cz Cl D', 'Cz D'),
  Level.lowTide: ('D Cc', 'Cd LAr 3 D', 'Cx 2 D'),
  Level.pump: ('Cz PAr PAr 3 3 D', 'Cz 3 3 D PAr PAr', 'PAr PAr 3 Cz 3 D'),
  Level.returnFlame: ('Be Be TFFr', 'Be Be TFFr 2', 'Be Be TFFr 3'),
  Level.chimney: ('Bd Bd THMx', 'Bd Bd THMx THMx', 'Bd Bd THMx 2'),
  Level.wetFuse: ('THM THM Cr D 1 THFr', 'THM THM Bd', 'THM THM Br Br'),
  Level.fork: ('Br Br AFx THF', 'Br Br TFFc TFFx', 'Br Br TFFe'),
  Level.dryWell: ('THM Cl D', 'THMx THMx Cl D', 'Bu Bu THM Cl D'),
  Level.pendulum: (
    'Cz Mx PAr PAr 3 3 D THMx',
    'Cx Mx PAr D 2 THMx',
    'Cz Mx PAr PAr 3 3 D',
  ),
  Level.rekindling: (
    'Bd Bd THMx Cr Cc D AHe B',
    'Bd Bd THMx Cr Cc D Be',
    'Bd Bd THMx Cr Cc D THF',
  ),
};

// The extra strip sends Nib through a cell both regular routes miss.
const detours = {
  Level.firstDraw: ('Mc Cc D', (6, 3)),
  Level.tap: ('Cc D THFx', (5, 3)),
  Level.hopper: ('Mu Cl D', (4, 4)),
  Level.pump: ('Mu Me Cr Cd D', (7, 1)),
};

// Keep the whole strip and clock, but remove just the repeated action
// after its first productive beat. Several slots may fire on that beat.
Attempt limited(
  Level level,
  String program,
  GlyphAction action, {
  int beats = 1,
}) {
  final a = Attempt(level, marks(program));
  while (a.outcome == null && a.step < HeatEngine.hz * 50) {
    a.advance();
    if (a.step % HeatEngine.beat != 0 || beats == 0) continue;
    final hit =
        a.interactions.keys.any((r) => r.action == action) ||
        a.casts.any((c) => c.rule.action == action && c.amount > 0);
    if (!hit || --beats > 0) continue;
    for (final (i, rule) in a.program.indexed) {
      if (rule.action == action) {
        a.program[i] = const Rule(Property.hot, Spell.empty);
      }
    }
  }
  expect(beats, 0);
  return a;
}

void main() {
  for (final MapEntry(key: level, value: (strip, cell)) in detours.entries) {
    test('${level.title} has a separate route through $cell', () {
      final (a, b, _) = routes[level]!;
      for (final code in [a, b, strip]) {
        final attempt = Attempt(level, marks(code));
        var visited = false;
        while (attempt.outcome == null && attempt.step < 40 * HeatEngine.hz) {
          attempt.advance();
          visited |= (attempt.x.floor(), attempt.y.floor()) == cell;
        }
        expect(attempt.outcome, Outcome.escaped, reason: code);
        expect(visited, code == strip, reason: code);
      }
    });
  }

  test('Ahead acts like → while Nib faces the glass in The Tap', () {
    for (final code in ['THM', 'THMr']) {
      final a = Attempt(Level.tap, marks(code));
      while (a.casts.isEmpty && a.outcome == null && a.step < HeatEngine.hz) {
        a.advance();
      }
      final cast = a.casts.single;
      expect((a.x.floor(), a.y.floor()), (4, 2));
      expect((cast.donor!.column, cast.donor!.row), (3, 2));
      expect(cast.transfers.keys.single, same(a.panes.single));
      expect(a.visibleCasts, contains(cast));
    }
  });

  test('only the finale expands to eight slots, with no new materials', () {
    expect(routes.keys, orderedEquals(Level.values.skip(38).take(12)));
    final known = <Appearance>{};
    for (final l in Level.campaign.take(50)) {
      final cells = Attempt(l).art.values.toSet();
      if (l.index >= 38) {
        expect(l.slotCount, l.index < Level.pendulum.index ? 6 : 8);
        expect(cells.difference(known), switch (l) {
          Level.firstDraw => {Appearance.flax},
          Level.returnFlame => {Appearance.resin},
          _ => <Appearance>{},
        });
      }
      known.addAll(cells);
    }
  });
  test('flax draws only what the pool loses and stops at capacity', () {
    final a = Attempt(Level.firstDraw);
    final flax = a.art.keys.singleWhere((b) => a.art[b] == Appearance.flax);
    final pool = a.bodies.singleWhere((b) => b.property == Property.liquid);
    for (final p in [
      Property.flammable,
      Property.porous,
      Property.absorbent,
      Property.capillary,
      Property.loose,
    ]) {
      expect(a.hasProperty(flax, p), isTrue, reason: p.name);
    }
    for (final water in [1 / 16, 1 / 8, 1 / 8]) {
      advance(a, 1);
      expect(flax.boundWater, water);
      expect(pool.gap, water);
      expect(a.hasProperty(flax, Property.saturated), water == 1 / 8);
    }
  });
  test('one fibreful cannot feed First Draw after the pool runs dry', () {
    final a = Attempt(Level.firstDraw, marks('Cl D'));
    final pool = a.bodies.singleWhere((b) => b.property == Property.liquid);
    final flax = a.art.keys.singleWhere((b) => a.art[b] == Appearance.flax);
    pool.missing =
        pool.latentCapacity - (flax.poreCapacity * Body.waterLatent).round();
    advance(a, 100);
    expect(pool.gap, 1);
    expect(flax.boundWater, 0);
    expect(
      a.bodies.singleWhere((b) => b.contraction > 0).boundWater,
      flax.poreCapacity,
    );
    expect(a.outcome, Outcome.stalled);
  });
  test('Low Tide blocks its old routes and the Cathedral scoop', () {
    for (final code in ['Cc D', 'Cd PAr 2 D', 'Cz D Cd']) {
      final attempt = Attempt(Level.lowTide, marks(code));
      while (attempt.outcome == null && attempt.step < playStepLimit) {
        attempt.advance();
      }
      expect(attempt.outcome, isNot(Outcome.escaped), reason: code);
    }
  });

  test('resin is a fitted fuel with no water intake', () {
    final a = Attempt(Level.returnFlame);
    final knots = a.art.keys.where((b) => a.art[b] == Appearance.resin);
    expect(knots, hasLength(2));
    for (final knot in knots) {
      expect(a.hasProperty(knot, Property.flammable), isTrue);
      expect(a.hasProperty(knot, Property.porous), isFalse);
      expect(a.hasProperty(knot, Property.loose), isFalse);
    }
  });
  for (final entry in routes.entries) {
    final level = entry.key;
    final (first, second, miss) = entry.value;
    test(
      '${level.title} requires repeated action and fits the heat and cargo budgets',
      () {
        final GlyphAction action = switch (level) {
          Level.firstDraw ||
          Level.hopper ||
          Level.lowTide ||
          Level.pump => PhysicalAction.pickUp,
          _ => HeatAction.transfer,
        };
        final exits = <Outlet>{};
        for (final program in [first, second]) {
          final a = checkedRun(level, program);
          expect(a.outcome, Outcome.escaped, reason: program);
          exits.add(a.escapedThrough!);
          final upper = level == Level.fork && program == first;
          expect(
            limited(level, program, upper ? HeatAction.give : action).outcome,
            switch (level) {
              Level.fork when upper => Outcome.stalled,
              Level.pump => Outcome.stalled,
              Level.fork || Level.pendulum => Outcome.extinguished,
              _ => Outcome.stalled,
            },
            reason: program,
          );
        }
        expect(exits, unorderedEquals(level.outlets));
        expect(
          run(level, miss).outcome,
          level == Level.pendulum
              ? Outcome.extinguished
              : anyOf(Outcome.stalled, Outcome.loop),
        );
        expect(run(level, '').outcome, Outcome.stalled);
      },
    );
  }
  for (final level in [Level.pendulum, Level.rekindling]) {
    test('${level.title} loses the long route without any one glyph', () {
      final strip = marks(routes[level]!.$1);
      expect(strip, hasLength(8));
      for (var i = 0; i < strip.length; i++) {
        final a = Attempt(level, [...strip]..removeAt(i));
        advance(a, 250);
        expect(
          a.outcome,
          isNot(Outcome.escaped),
          reason: 'Removed slot ${i + 1}',
        );
      }
    });
  }
  test('one load opens the first rush, four let Nib through', () {
    const level = Level.pump;
    final program = routes[level]!.$1;
    final one = limited(level, program, PhysicalAction.pickUp);
    expect(
      one.bodies
          .firstWhere((b) => b.initialColumn == 6 && b.contraction > 0)
          .passable,
      isTrue,
    );
    expect(
      one.bodies
          .firstWhere((b) => b.initialColumn == 7 && b.contraction > 0)
          .passable,
      isFalse,
    );
    for (final code in [program, routes[level]!.$2]) {
      for (final beats in [2, 3, 4]) {
        expect(
          limited(level, code, PhysicalAction.pickUp, beats: beats).outcome,
          beats == 4 ? Outcome.escaped : Outcome.stalled,
          reason: '$code with $beats loads',
        );
      }
    }
  });
  test('a second transfer keeps the moss wet in Dry Well', () {
    final (single, doubleTransfer, _) = routes[Level.dryWell]!;
    for (final code in [single, doubleTransfer]) {
      final a = run(Level.dryWell, code);
      final moss = a.art.keys.singleWhere((b) => a.art[b] == Appearance.moss);
      expect(moss.boundWater, code == single ? 0 : 1 / 16);
    }
  });
}
