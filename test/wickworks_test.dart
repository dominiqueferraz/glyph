import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show advance, checkedRun, marks, run;
import 'thaw_test.dart' show totals;

const north = (0, -1), south = (0, 1), west = (-1, 0), east = (1, 0);
const shuttle = 'Cz Pl 3 D Pr 3';
const routes = {
  Level.plug: {'Cu Bu': north, 'Cq 2 D': south},
  Level.leak: {'Cz': south, 'Bu Cr': east},
  Level.thawLine: {'Bu': north, 'Mz': south},
  Level.drip: {'Cd': south, 'Cd Pr 1 D': west},
  Level.shuttle: {shuttle: south, 'Bx Cl': west},
  Level.overTheCrest: {'Md': west, 'Br': east},
  Level.wrongBank: {'Cu': north, 'Md': west},
  Level.copperFork: {'Mc': south, 'Br': east},
  Level.narrowLanding: {'Cd Pl 1 D': south, 'Mu': north},
  Level.conservatory: {'Cu Mu': north, 'Bl Ll Cl': west, 'Cu Pl 2 D': south},
};

void main() {
  test('two first appearances in ten rooms, with six slots throughout', () {
    expect(routes.keys, orderedEquals(Level.values.skip(28).take(10)));
    final known = <Appearance>{};
    for (final l in Level.values.take(38)) {
      final next = Attempt(l).art.values.toSet();
      if (l.index >= 28) {
        expect(l.slotCount, 6);
        expect(next.intersection(known), isNotEmpty);
        expect(next.difference(known), switch (l) {
          Level.plug => {Appearance.braid},
          Level.overTheCrest => {Appearance.wick},
          _ => <Appearance>{},
        }, reason: l.title);
      }
      known.addAll(next);
    }
  });
  for (final entry in routes.entries) {
    final level = entry.key;
    test('${level.title} needs a program and every exit works', () {
      expect(run(level, '').outcome, Outcome.stalled);
      expect(
        level.outlets.map((p) => (p.dx, p.dy)),
        unorderedEquals(entry.value.values),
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
      final a = Attempt(Level.plug, marks('Cu Bu'));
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
      run(Level.narrowLanding, 'Cd Pl 3 D').outcome,
      isNot(Outcome.escaped),
    );
    expect(
      run(Level.conservatory, 'Cu Pl 3 D').outcome,
      isNot(Outcome.escaped),
    );
  });
}
