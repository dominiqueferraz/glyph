import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection_data.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show checkedRun, marks, run;
import 'engine_test.dart' show beat, fixture;

void main() {
  test('04 Push reaches dry cork above water, Loose + Wet skips it', () {
    for (final code in ['Pr', 'PWr']) {
      final run = Attempt(Level.corkLift, marks(code));
      final cork = run.art.keys.singleWhere(
        (b) => run.art[b] == Appearance.cork,
      );
      final states = inspectItem(run, cork, allProperties: true).states;
      expect(states, containsAll(['Loose', 'Flammable']));
      expect(states, isNot(contains('Wet')));
      expect(states, isNot(contains('Loose + Wet')));
      beat(run);
      expect(run.interactions.containsKey(run.program.single), code == 'Pr');
    }
  });

  test('64 the drop on Push skips dry cork and anchored ice', () {
    final a = Attempt(Level.crossCurrent, marks('GLu AMd PWx'));
    final sponges = a.art.keys.where((b) => a.art[b] == Appearance.sponge);
    expect(sponges, hasLength(2));
    expect(sponges.any((b) => a.hasProperty(b, Property.looseWet)), isFalse);
    var moved = false;
    while (a.outcome == null && a.step < 2400) {
      a.advance();
      if (a.step % HeatEngine.beat != 0) continue;
      if (a.interactions[a.program.last] case final hit?) {
        expect(
          sponges.any(
            (b) =>
                a.hasProperty(b, Property.looseWet) &&
                (hit.$1 - b.left - .5).abs() < .05 &&
                (hit.$2 - b.top - .5).abs() < .05,
          ),
          isTrue,
        );
        moved = true;
      }
    }
    expect(moved, isTrue);
    expect(a.outcome, Outcome.escaped);
    expect(
      run(Level.crossCurrent, 'GLu AMd PAx').outcome,
      isNot(Outcome.escaped),
    );
  });

  test('Wet Give matches a nonflammable damp solid and skips dry fuel', () {
    final damp = Body(
      0,
      1,
      property: Property.porous,
      heatLimit: 24,
      poreCapacity: .5,
      boundWater: .5,
    );
    final dry = Body(
      2,
      1,
      property: Property.flammable,
      heatLimit: 24,
      batches: 4,
      mass: 1,
    );
    final a = fixture([damp, dry], const [Rule(Property.wet, Spell.nearby)]);
    beat(a);
    expect(a.casts.single.transfers.keys, [damp]);
    damp.boundWater = 0;
    beat(a);
    expect(a.casts, isEmpty);
  });

  test('Electrically conductive can push off a fixed conductor', () {
    final fixed = Body(
      1,
      0,
      property: Property.flammable,
      heatLimit: 24,
      mass: 1,
      batches: 4,
      conductingCarbon: true,
    );
    const push = Rule(
      Property.electrical,
      Spell.up,
      action: PhysicalAction.push,
    );
    final a = fixture([fixed], [push]);
    expect(a.hasProperty(fixed, Property.looseElectrical), isFalse);
    beat(a);
    expect(a.interactions[push], (1.5, .5));
  });

  test('Nearby needs both properties on one fuel at cast time', () {
    Body fuel(int column) => Body(
      column,
      1,
      property: Property.flammable,
      heatLimit: 24,
      batches: 4,
      mass: 1,
      poreCapacity: .5,
    );
    final left = fuel(0), right = fuel(2);
    final pool = Body(
      1,
      2,
      property: Property.liquid,
      heatLimit: 20,
      warmup: 4,
    );
    final a = fixture(
      [left, right, pool],
      const [Rule(Property.wetFlammable, Spell.nearby)],
    );
    beat(a);
    expect(a.casts, isEmpty);
    left.boundWater = .5;
    beat(a);
    expect(a.casts, hasLength(1));
    for (final cast in a.casts) {
      expect(cast.transfers.keys, [left]);
    }
    left.boundWater = 0;
    right.boundWater = .5;
    beat(a);
    expect(a.casts, hasLength(1));
    for (final cast in a.casts) {
      expect(cast.transfers.keys, [right]);
    }
  });

  test('the dry timber consumes a broad cast intended for the wet flax', () {
    final filtered = checkedRun(Level.wetFuse, 'THM THM GWx B');
    final rush = filtered.art.keys.singleWhere(
      (b) => filtered.art[b] == Appearance.rush,
    );
    expect(rush.solid, isFalse);
    // The beam may warm by conduction. Only the flax receives the cast.
    expect(filtered.fuel.single.solid, isTrue);
    expect(filtered.score(null)!.record.mastery, isTrue);
    expect(run(Level.wetFuse, 'THM THM GFx B').outcome, Outcome.extinguished);
  });

  test('Wet Fuse can heat damp fuel before or after its fall', () {
    for (final (code, row) in [('THM THM GWx B', 2), ('THM THM GWd Bd', 5)]) {
      final a = Attempt(Level.wetFuse, marks(code));
      final hits = <int>{};
      while (a.outcome == null && a.step < 3600) {
        a.advance();
        for (final cast in a.casts.where(
          (c) => c.rule.target == Property.wetFlammable,
        )) {
          for (final b in cast.transfers.keys) {
            if (a.art[b] == Appearance.flax) hits.add(b.row);
          }
        }
      }
      expect(hits, {row});
      expect(a.outcome, Outcome.escaped);
    }
  });

  test('False Twin skips the mica sled even on the repeat pass', () {
    final a = Attempt(Level.falseTwin, marks('PEx Pr 3'));
    final jumper = a.bodies.singleWhere(
      (b) => a.hasProperty(b, Property.looseElectrical),
    );
    expect(
      inspectItem(a, jumper).states,
      contains(Property.looseElectrical.label),
    );
    final hits = <double>{};
    while (a.outcome == null && a.step < 1800) {
      a.advance();
      for (final hit in a.interactions.values) {
        hits.add(hit.$1);
      }
    }
    expect(hits, {5.5});
    expect(a.outcome, Outcome.escaped);
    expect(run(Level.falseTwin, 'PEx 3').outcome, Outcome.stalled);
    expect(run(Level.falseTwin, 'PEx Pr').outcome, Outcome.stalled);
    final delayed = Attempt.diagnostic(Level.falseTwin, marks('3 PHx'));
    while (delayed.outcome == null && delayed.step < 4800) {
      delayed.advance();
    }
    expect(delayed.outcome, Outcome.loop);
    expect(run(Level.falseTwin, '3 PHx').stallReason, StallReason.timeLimit);
    expect(run(Level.falseTwin, '3 PIx').outcome, Outcome.escaped);
  });
}
