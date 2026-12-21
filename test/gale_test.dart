import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'gale_routes.dart';

Attempt play(Level level, String strip, {int steps = forecastSteps}) {
  final run = Attempt(level, airStrip(strip));
  final wind = run.gale!;
  int total() =>
      run.remaining +
      wind.exhausted +
      wind.tanks.values.fold<int>(0, (n, t) => n + t.air);
  final initial = total();
  while (run.outcome == null && run.step < steps) {
    run.advance();
    if (run.step % HeatEngine.beat == 0) {
      expect(total(), initial, reason: '${level.title} tick ${run.step}');
      expect(run.remaining, inInclusiveRange(0, quanta));
      for (final t in wind.tanks.values) {
        expect(t.air, inInclusiveRange(0, quanta));
      }
    }
  }
  return run;
}

void main() {
  for (final e in galeRoutes.entries) {
    test('${e.key.title} needs a program and balances air on every escape', () {
      expect(play(e.key, '').outcome, Outcome.stalled);
      for (final code in e.value) {
        final a = play(e.key, code);
        expect(a.outcome, Outcome.escaped, reason: code);
        if (e.key.starCount == 1) expect(a.score(null)!.record.count, 1);
      }
    });
  }
  test('the forked vents route Nib to different exits', () {
    for (final (room, left, right) in [
      (Level.shortGust, 'Tl Cl', 'Tr Cr'),
      (Level.counterflow, 'Ax Cl Gz', 'Au Cr Gc'),
      (Level.highShelf, 'Cu Ad Gz', 'Cu Ax Gc'),
    ]) {
      expect(play(room, left).escapedThrough!.dx, -1);
      expect(play(room, right).escapedThrough!.dx, 1);
    }
  });

  test('the wet gate and second vent stop unassisted pulls', () {
    for (final target in [Property.loose, Property.wet, Property.looseWet]) {
      final a = Attempt(Level.pipeMouth, [
        Inscription.assembled((
          action: PhysicalAction.pull,
          source: null,
          target: target,
          reach: Spell.nearby,
        )),
      ]);
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
      }
      expect(a.outcome, isNot(Outcome.escaped), reason: target.label);
    }
  });

  test('Old shortcuts stop at the new crossings', () {
    for (final (level, code) in [
      (Level.shortGust, 'Tr'),
      (Level.highRegister, 'Tl'),
      (Level.pipeMouth, 'Cr Tc'),
      (Level.borrowedBreath, 'Cr Ax Gc'),
      (Level.echoChamber, 'Ax Gc'),
      (Level.dustLine, 'Cl Tz'),
      (Level.windStair, 'Cr D Ax Gz'),
      (Level.sandglass, 'Cl D Ax Gc'),
      (Level.twoSpeeds, 'Cd Ax Gz'),
      (Level.thePlummet, 'Tl Cd Au Gc'),
      (Level.needleEye, 'Tr Cd Au Gz'),
      (Level.theDownpour, 'Cd Au Gc'),
      (Level.upperGallery, 'Ax Cr Gc'),
      (Level.dryBank, 'Ax Cl Gz D'),
      (Level.corkSpire, 'Gz'),
      (Level.corkSpire, 'Ax Cl Gz'),
      (Level.corkSpire, 'Tz Ae Cr Gc'),
      (Level.twoSpeeds, 'Ad Gz'),
      (Level.thePlummet, 'Tl'),
      (Level.tightWeave, 'Cx Gc'),
      (Level.tightWeave, 'Cd D Ax Cr Gc'),
      (Level.crossStitch, 'Cd D Cl Gz Ax'),
      (Level.underPressure, 'Cd Au Gz'),
      (Level.underPressure, 'Cr Gc D Cd Au Gz'),
      (Level.rainshadow, 'Cd D Ae Cr Gz Gc'),
      (Level.rainshadow, 'Cr Gc D Cd Au Gz'),
      (Level.threeBends, 'PAr Cr Gc Au Gz Cd 3 D'),
      (Level.stormLadder, 'Cr D Ax Cd Cl Gz Gc'),
      (Level.theLastGale, 'PAr Cr Gc Au Gz 2'),
      (Level.theLastGale, 'PAr Cr Gc Au Gz 3 D'),
    ]) {
      expect(
        play(level, code).outcome,
        isNot(Outcome.escaped),
        reason: level.title,
      );
    }
  });

  test('Upper Gallery transfers the lower supply before Take can claim it', () {
    expect(play(Level.upperGallery, 'Ae Cr Gc Tz').outcome, Outcome.stalled);
    expect(play(Level.upperGallery, 'Tz Ae Cr Gc').escapedThrough!.dx, -1);
  });

  test('Storm Ladder requires a transfer that actually powers the first lift', () {
    const level = Level.stormLadder;
    expect(level.slotCount, 8);
    StarRecord score(String code) => play(level, code).score(null)!.record;
    final compact = score('Cr D Ax Cx Pl Gc');
    expect(compact.ingenuity, isTrue);
    expect(compact.mastery, isFalse);
    expect(compact.discovery, isFalse);
    expect(play(level, 'Cr D Ax Cx PAl Gc 1').outcome, isNot(Outcome.escaped));
    // The shorter scoop can also finish empty, but never launched by Transfer.
    final dry = score('Cr D Ax Cd Pl Gc');
    expect(dry.ingenuity, isTrue);
    expect(dry.discovery, isFalse);
    for (final scoop in ['Cd', 'Cx']) {
      final loose = score('Cr Tc D Au $scoop Pl Gc');
      expect(loose.ingenuity, isFalse);
      expect(loose.discovery, scoop == 'Cd');
      expect(loose.mastery, scoop == 'Cx');
    }
    final light = score('Cr Tc D Au Cd PAl Gc 2');
    expect(light.discovery, isTrue);
    expect(light.ingenuity, isFalse);
    expect(light.mastery, isFalse);
    // Nearby withdraws the just-transferred air on the same beat.
    final cancelled = play(level, 'Cr Tc D Ax Cx PAl Gc 2');
    expect(cancelled.score(null)!.record.mastery, isFalse);
    final run = play(level, 'Cr Tc D Au Cx PAl Gc 2');
    expect(run.score(null)!.record.mastery, isTrue);
    expect(run.score(null)!.record.discovery, isFalse);
    expect(run.score(null)!.record.ingenuity, isFalse);
    expect(run.cargo!.loads.single.property, Property.liquid);
    expect(play(level, 'Cr D Au Cx PAl Gc 2').outcome, Outcome.stalled);
  });

  test('The Last Gale separates a compact escape from a full refill', () {
    const level = Level.theLastGale;
    expect(level.slotCount, 8);
    final left = play(level, 'PAl 1 Cl Au Gc Cr D').score(null)!.record;
    expect(left.discovery, isTrue);
    expect(left.ingenuity, isFalse);
    expect(left.mastery, isFalse);
    final short = play(level, 'Pr Cr Gc Au Gz Cd');
    expect(short.escapedThrough!.x, 11);
    expect(short.score(null)!.record.ingenuity, isTrue);
    expect(short.score(null)!.record.mastery, isFalse);
    final loaded = play(level, 'PAr Cr Gc Ae Gz Cd 2');
    expect(loaded.remaining, quanta);
    expect(loaded.cargo, isNotNull);
    expect(loaded.score(null)!.record.mastery, isFalse);
    final early = play(level, 'PAr Cr Gc Au Gz Cd 2 D');
    expect(early.remaining, 0);
    expect(early.score(null)!.record.mastery, isFalse);
    final spare = play(level, 'PAr Cr Gc Au Gz Cd 3 D');
    expect(spare.remaining, quanta);
    expect(spare.score(null)!.record.mastery, isTrue);
    expect(spare.score(null)!.record.discovery, isFalse);
    expect(spare.score(null)!.record.ingenuity, isFalse);
  });

  test(
    'neighbouring challenges cannot reuse each other’s reference strips',
    () {
      for (final (a, b) in [
        (Level.overUnder, Level.threeBends),
        (Level.stormLadder, Level.theLastGale),
      ]) {
        for (final (from, to) in [(a, b), (b, a)]) {
          for (final code in galeRoutes[from]!) {
            if (airStrip(code).length > to.slotCount) continue;
            expect(
              play(to, code).outcome,
              isNot(Outcome.escaped),
              reason: '${to.title} accepted $code',
            );
          }
        }
      }
    },
  );

  test('the dune and braid crossings resist their old airless shortcuts', () {
    for (final (level, code) in [
      (Level.sandLift, 'Cr D'),
      (Level.dustLine, 'Cl D'),
      (Level.stoneSieve, 'PAl Cl D'),
      (Level.sandglass, 'Cr D'),
      (Level.sandglass, 'Cl D'),
      (Level.crossStitch, 'Cd D Cl'),
    ]) {
      expect(
        play(level, code).outcome,
        isNot(Outcome.escaped),
        reason: level.title,
      );
    }
  });

  test('the old six-slot sweep fails on both later bends', () {
    for (final l in [Level.overUnder, Level.threeBends]) {
      for (final code in ['Cr Gc Au Gz Cl D', 'Cr Gc D Au Cl Gz']) {
        expect(play(l, code).outcome, isNot(Outcome.escaped));
      }
    }
  });

  test('Crosswind Cut needs the opening transfer on its taught route', () {
    const l = Level.crosswindCut;
    expect(play(l, 'Au Gz Cl D').outcome, Outcome.stalled);
    expect(play(l, 'Cr D Ax Gz Cl').outcome, isNot(Outcome.escaped));
    final a = play(l, 'Tc Au Gz Cl D', steps: HeatEngine.beat + 1);
    expect(a.gale!.tanks[(3, 5)]!.air, quanta - Gale.drain);
  });

  test('a dry seed rises while the same jet leaves the stone down', () {
    final seed = play(Level.firstBreath, 'Gc', steps: 200);
    final stone = play(Level.firstBreath, 'Gz', steps: 200);
    expect(seed.bodies.last.top, lessThan(3));
    expect(stone.bodies.first.top, 4);
    expect(stone.gale!.tanks[(1, 5)]!.blowing, isTrue);
    expect(play(Level.firstBreath, 'Gz').outcome, Outcome.stalled);
    expect(play(Level.firstBreath, 'Gx').outcome, Outcome.stalled);
  });
  test('the transfer arrow crosses Nib and never uses core space', () {
    final a = play(Level.crossDraft, 'Tc', steps: 24);
    expect(a.remaining, 0);
    expect(a.gale!.transfers.values.single, ((1, 3), (3, 5)));
    expect(a.gale!.tanks[(3, 5)]!.air, quanta);
    expect(play(Level.crossDraft, 'Tq').outcome, Outcome.stalled);
    expect(
      play(Level.crossDraft, 'Tc', steps: 25).gale!.tanks[(3, 5)]!.air,
      quanta - Gale.drain,
    );
    final b = play(Level.shortGust, 'Tr', steps: 24);
    expect(b.gale!.transfers.values.single, ((7, 5), (8, 5)));
    expect(play(Level.shortGust, 'Tl').outcome, Outcome.stalled);
  });
  test('a full destination refuses Transfer without spending its source', () {
    final a = Attempt(Level.crossDraft, airStrip('Tc'));
    final wind = a.gale!;
    final source = wind.tanks[(1, 3)]!, target = wind.tanks[(3, 5)]!;
    target.air = quanta;
    wind.cast(a.program.single);
    expect(source.air, quanta);
    expect(a.interactions, isEmpty);
    target.air -= 17;
    wind.cast(a.program.single);
    expect(source.air, quanta - 17);
    expect(target.air, quanta);
    expect(a.remaining, 0);
  });
  test('a partial Take saves only the unspent supply', () {
    final a = play(Level.catchTheGust, 'Ad', steps: 24);
    expect(a.remaining, quanta - 24 * Gale.drain);
    expect(a.gale!.tanks[(2, 5)]!.blowing, isFalse);
    expect(play(Level.catchTheGust, 'Cr Gc').outcome, Outcome.stalled);
    expect(play(Level.catchTheGust, 'Ad Gc').outcome, Outcome.stalled);
  });
  test('rain changes the porous seed but leaves its waxed twin light', () {
    final a = play(Level.twinLift, '');
    final waxed = a.art.keys.singleWhere(
      (b) => a.appearance(b) == Appearance.waxedSeed,
    );
    final seed = a.art.keys.singleWhere(
      (b) => a.appearance(b) == Appearance.seed,
    );
    expect(waxed.movingMass, .5);
    expect(seed.movingMass, .75);
    expect(a.hasProperty(seed, Property.heavy), isTrue);
    expect(play(Level.wetHusk, 'Gc').outcome, Outcome.stalled);
    expect(play(Level.wetHusk, 'Cr Gc').carriedMass, .25);
  });
  test('Ballast Return needs the water from the launch gate', () {
    final heavy = play(Level.ballastReturn, 'Cr Aq Gz');
    expect(heavy.carriedMass, .25);
    expect(heavy.escapedThrough!.dx, -1);
    expect(play(Level.ballastReturn, 'Aq Gz').outcome, Outcome.stalled);
    expect(play(Level.ballastReturn, 'Cr Gz').outcome, Outcome.stalled);
    expect(play(Level.ballastReturn, 'Ax Cr Gc').outcome, Outcome.stalled);
  });
  test('the two late lifts resist the old two-glyph shortcut', () {
    for (final level in [Level.twinLift, Level.splitSky]) {
      expect(play(level, 'Ax Gz').outcome, Outcome.stalled);
    }
  });
  test('Twin Lift needs opposite aims on the return', () {
    for (final strip in ['Ax Cl Gz', 'Ax Gz Cl', 'Ax Gc Cr D']) {
      expect(play(Level.twinLift, strip).outcome, isNot(Outcome.escaped));
    }
  });
  test('one tank can feed both lifts on either exit route', () {
    for (final (strip, dx) in [('Ax Gz Cl', -1), ('Au Gc Cr Ad', 1)]) {
      final a = play(Level.splitSky, strip);
      expect(a.escapedThrough!.dx, dx);
      expect(
        play(Level.splitSky, dx < 0 ? 'Au Gz' : 'Au Gc Cr').outcome,
        Outcome.stalled,
      );
    }
  });

  test('a long Transfer crosses the wall before Nib reaches the pipe', () {
    final a = play(Level.highRegister, 'Tl', steps: 24);
    expect(a.gale!.transfers.values.single, ((4, 5), (3, 5)));
    expect(a.remaining, 0);
    expect(play(Level.highRegister, 'Tr').outcome, Outcome.stalled);
  });
  test('a third soaked seed needs space for water', () {
    expect(play(Level.thirdStop, 'Ax Cr Gc').outcome, Outcome.stalled);
    expect(play(Level.thirdStop, 'Ax Cr Gc D').outcome, Outcome.escaped);
  });
  test('both sides of Full Chorus open and the third scoop needs Drop', () {
    expect(play(Level.fullChorus, 'Au Gz Cl').escapedThrough!.dx, -1);
    expect(play(Level.fullChorus, 'Ax Gc Cr D').escapedThrough!.dx, 1);
    expect(play(Level.fullChorus, 'Ax Gc Cr').outcome, Outcome.stalled);
  });

  test('the remaining dune lifts after two scoops', () {
    final first = play(Level.sandLift, 'Cr Gc', steps: 24);
    expect(first.bodies.first.mass, closeTo(.71, 1e-6));
    final lifted = play(Level.sandLift, 'Cr Gc', steps: 168);
    expect(lifted.bodies.first.mass, closeTo(.46, 1e-6));
    expect(lifted.bodies.first.top, lessThan(4));
    expect(play(Level.sandLift, 'Cr').outcome, Outcome.stalled);
    expect(play(Level.sandLift, 'Gc').outcome, Outcome.stalled);
  });
  test('a stone drops into the pit before the sand crossing', () {
    final a = play(Level.stoneSkip, 'PAr 2 Cr');
    expect(a.bodies.first.top, greaterThan(2));
    expect(a.escapedThrough!.dx, 1);
  });
  test('the lower turns of Dune Divide lead to distinct outlets', () {
    expect(play(Level.duneDivide, 'Cl D Au Cd Gc Cr').escapedThrough!.x, 7);
    expect(play(Level.duneDivide, 'Cr Gc D Cd Au Gz').escapedThrough!.x, 9);
  });
}
