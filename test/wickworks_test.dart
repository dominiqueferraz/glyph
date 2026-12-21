import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show advance, checkedRun, marks, run;
import 'thaw_test.dart' show totals;

const north = (0, -1), south = (0, 1), west = (-1, 0), east = (1, 0);
const shuttle = 'Cz PAl 3 D PAr 3';
const routes = {
  Level.plug: {'Cu D': north, 'Cq D Cr': south},
  Level.leak: {'GWx Cd': south, 'Cz 2 D Cd': south, 'Bu 1 Cr': east},
  Level.thawLine: {'Cu D Mu': north, 'Mz Cr': south, 'Cr Bd': south},
  Level.drip: {'D Cd': south, 'Cd PAr 1 D Cl': west},
  Level.shuttle: {shuttle: south, 'Bq Cl': west},
  Level.overTheCrest: {'Md 2 3 2 Cl': west, 'Br Cr': east},
  Level.wrongBank: {'Cu D Bu': north, 'Bl Cl': west},
  Level.copperFork: {'Mc 2 D Cd Cd': south, 'Br Cr THMr': east},
  Level.narrowLanding: {
    'Cd PAl 1 D Cd': south,
    'Cu Mu': north,
    'GWx Mu': north,
  },
  Level.conservatory: {
    'Cu Mu': north,
    'GWx Mu': north,
    'Bl LAl Cl': west,
    'Cu PAl 2 D Md': south,
  },
};

void main() {
  test('the braid and wick are introduced before their later uses', () {
    expect(routes.keys, orderedEquals(Level.values.skip(28).take(10)));
    expect(routes.keys.every((l) => l.slotCount == 6), isTrue);
    for (final (art, intro) in [
      (Appearance.braid, Level.plug),
      (Appearance.wick, Level.overTheCrest),
    ]) {
      expect(
        Level.campaign.firstWhere((l) => Attempt(l).art.containsValue(art)),
        intro,
      );
    }
  });
  for (final (level, code) in [
    (Level.shuttle, 'B'),
    (Level.wrongBank, 'Cu D'),
    (Level.thawLine, 'Cu D'),
    (Level.copperFork, 'Br Cr'),
    (Level.copperFork, 'Mc 2 D Cd'),
    (Level.conservatory, 'B'),
    (Level.conservatory, 'Cu PAl 2 D'),
    (Level.overTheCrest, 'Md'),
    (Level.overTheCrest, 'Br'),
    (Level.copperFork, 'Mc'),
    (Level.copperFork, 'Br'),
  ]) {
    test('${level.title} requires another action after $code', () {
      final a = Attempt(level, marks(code));
      advance(a, forecastSteps ~/ HeatEngine.beat);
      expect(a.outcome, isNot(Outcome.escaped));
    });
  }
  for (final entry in routes.entries) {
    final level = entry.key;
    test('${level.title} needs a program and every exit works', () {
      expect(run(level, '').outcome, Outcome.stalled);
      expect(
        level.outlets.map((p) => (p.dx, p.dy)),
        unorderedEquals(entry.value.values.toSet()),
      );
      for (final route in entry.value.entries) {
        final a = checkedRun(level, route.key);
        expect(a.outcome, Outcome.escaped, reason: route.key);
        final p = a.escapedThrough!;
        expect((p.dx, p.dy), route.value, reason: route.key);
      }
    });
  }

  test(
    'a scoop opens the right side of the braid without moving its anchor',
    () {
      final a = Attempt(Level.plug, marks('Cu 2'));
      final b = a.bodies.singleWhere((b) => b.swelling > 0);
      final left = b.left;
      expect(b.passable, isFalse);
      advance(a, 1);
      expect(b.left, left);
      expect(b.passable, isTrue);
      expect(b.boundWater, .25);
      expect(a.cargo!.mass, .25);
      expect(1 - b.faceWidth, greaterThanOrEqualTo(HeatEngine.minimumGap));
    },
  );

  test('two releases water different rushes on successive passes', () {
    final a = Attempt(Level.shuttle, marks(shuttle));
    final rushes = a.bodies.where((b) => b.contraction > 0).toList();
    final drops = <int>[];
    var firstOnly = false;
    for (int beat = 1; beat <= 100 && a.outcome == null; beat++) {
      advance(a, 1);
      if (a.interactions.keys.any((r) => r.action == PhysicalAction.drop)) {
        drops.add(beat);
      }
      firstOnly |= rushes.first.passable && !rushes.last.passable;
    }
    expect(firstOnly, isTrue);
    expect(drops.length, greaterThanOrEqualTo(2));
    expect(drops[1] - drops[0], 6);
    expect(rushes.every((b) => b.passable), isTrue);
    expect(a.outcome, Outcome.escaped);
  });

  test(
    'wetting crosses one seam per beat, turns uphill and conserves water',
    () {
      final a = Attempt(Level.overTheCrest, marks('Md'));
      final rush = a.bodies.singleWhere((b) => b.contraction > 0);
      final wick = a.bodies.where((b) => b.capillaryRate > 0).toList();
      final firstWet = <Body, int>{};
      final initialMass = totals(a).$2;
      for (var i = 0; i < 22; i++) {
        advance(a, 1);
        if (a.waters.isEmpty) continue;
        for (final b in [...wick, rush]) {
          if (b.boundWater > 0) firstWet.putIfAbsent(b, () => i);
          expect(b.boundWater, inInclusiveRange(0, b.poreCapacity));
        }
        // Drying also moves water into airborne and vented parcels.
        expect(totals(a).$2, closeTo(initialMass, 1e-8));
      }
      expect(firstWet[wick.last], lessThan(firstWet[wick.first]!));
      expect(firstWet[wick.first], lessThan(firstWet[rush]!));
      expect(rush.row, lessThan(wick.first.row));
      expect(rush.passable, isTrue);
    },
  );

  test('moving the release by two beats misses the narrow landing', () {
    expect(
      run(Level.narrowLanding, 'Cd PAl 3 D Cd').outcome,
      isNot(Outcome.escaped),
    );
    expect(
      run(Level.conservatory, 'Cu PAl 3 D Md').outcome,
      isNot(Outcome.escaped),
    );
  });
}
