import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../tool/glyph_choices.dart' show choices, tag;
import 'gale_routes.dart';

Attempt play(Level level, String strip, {int steps = forecastSteps}) {
  final run = Attempt(level, airStrip(strip));
  final wind = run.gale!;
  int total() =>
      run.remaining -
      run.recovered +
      run.boundCost +
      wind.exhausted +
      wind.tanks.values.fold<int>(0, (n, t) => n + t.air);
  final initial = total();
  while (run.outcome == null && run.step < steps) {
    run.advance();
    if (run.step % HeatEngine.beat == 0) {
      expect(total(), initial, reason: '${level.title} tick ${run.step}');
      expect(run.remaining, inInclusiveRange(0, run.capacity * quanta));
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
      expect(
        play(e.key, '').outcome,
        anyOf(Outcome.stalled, Outcome.extinguished),
      );
      for (final code in e.value) {
        final a = play(e.key, code);
        expect(a.outcome, Outcome.escaped, reason: code);
        if (e.key.starCount == 1) expect(a.score(null)!.record.count, 1);
      }
    });
  }
  test('Air Pocket draws from the cap before filling the vent', () {
    const room = Level.airPocket;
    final strip = galeRoutes[room]!.single;
    final charged = play(room, strip, steps: HeatEngine.beat);
    expect(charged.taken, quanta);
    expect(charged.given, 0);
    expect(charged.gale!.tanks[(6, 2)]!.air, 0);
    final lifted = play(room, strip, steps: 4 * HeatEngine.beat);
    expect(lifted.taken, 2 * quanta);
    expect(lifted.given, quanta);
    expect(lifted.gale!.tanks[(3, 3)]!.blowing, isTrue);
    for (final code in ['Ae', 'Gl', 'Gc', 'Al Gc', 'Ax Gc', 'Ax Gz', 'Ad Gz']) {
      final run = Attempt(room, airStrip(code));
      while (run.outcome == null && run.step < playStepLimit) {
        run.advance();
      }
      expect(run.outcome, isNot(Outcome.escaped), reason: code);
    }
  });

  test('the forked vents in Counterflow lead to different exits', () {
    expect(play(Level.counterflow, 'Ax Cl Gz').escapedThrough!.dx, -1);
    expect(play(Level.counterflow, 'Au Cr Gc').escapedThrough!.dx, 1);
  });

  test('Pipe Mouth reuses air from the lower pipe at the raised outlet', () {
    const room = Level.pipeMouth;
    final code = galeRoutes[room]!.single;
    final first = play(room, code, steps: HeatEngine.beat);
    expect(first.gale!.tanks[(7, 5)]!.air, 0);
    expect(first.gale!.tanks[(5, 5)]!.air, quanta);
    final second = play(room, code, steps: 28 * HeatEngine.beat);
    expect(second.taken, greaterThan(0));
    expect(second.gale!.tanks[(5, 5)]!.air, 0);
    expect(second.gale!.tanks[(2, 5)]!.air, 0);
    expect(second.gale!.tanks[(1, 4)]!.blowing, isTrue);

    final parts = code.split(' ');
    for (final strip in [
      'Cr Tc Ad Gc',
      'Cr Ax Gc',
      'Ax Gc Cr D',
      'Ax Gz Cl',
      'Cl Tz',
      'Tz Cx',
      for (var i = 0; i < parts.length; i++)
        ([...parts]..removeAt(i)).join(' '),
    ]) {
      expect(play(room, strip).outcome, isNot(Outcome.escaped), reason: strip);
    }
  });

  test('Borrowed Breath empties the scoop and feeds the raised pipe', () {
    const room = Level.borrowedBreath;
    final code = galeRoutes[room]!.single;
    final first = play(room, code, steps: HeatEngine.beat);
    expect(first.gale!.transfers.values.single, ((1, 5), (3, 5)));
    final raised = play(room, code, steps: 33 * HeatEngine.beat);
    expect(raised.taken, greaterThan(0));
    expect(raised.gale!.tanks[(3, 5)]!.air, 0);
    expect(raised.gale!.tanks[(7, 5)]!.air, 0);
    expect(raised.gale!.tanks[(8, 4)]!.blowing, isTrue);

    final parts = code.split(' ');
    for (final strip in [
      'Tr Cr D Au Gc',
      'Tr Cr Au Gc D',
      'Tc Cr D Au Gc',
      'Ax Gc Cr D',
      'Tl Ad Cl Gl',
      for (var i = 0; i < parts.length; i++)
        ([...parts]..removeAt(i)).join(' '),
    ]) {
      expect(play(room, strip).outcome, isNot(Outcome.escaped), reason: strip);
    }
  });

  test('Echo Chamber reclaims air on each step before the last scoop', () {
    const room = Level.echoChamber;
    final code = galeRoutes[room]!.single;
    final first = play(room, code, steps: HeatEngine.beat);
    expect(first.gale!.tanks[(8, 7)]!.blowing, isTrue);
    final middle = play(room, code, steps: 21 * HeatEngine.beat);
    expect(middle.taken, greaterThan(0));
    expect(middle.gale!.tanks[(5, 6)]!.blowing, isTrue);
    final last = play(room, code, steps: 44 * HeatEngine.beat);
    expect(last.taken, greaterThan(middle.taken));
    expect(last.gale!.tanks[(2, 5)]!.blowing, isTrue);
    expect(last.cargo, isNotNull);

    final parts = code.split(' ');
    for (final strip in [
      'Ax Gc Cr',
      'Ad Gc Cr',
      'Ax Gz Cl',
      'Gl Ax Cl',
      for (var i = 0; i < parts.length; i++)
        ([...parts]..removeAt(i)).join(' '),
    ]) {
      expect(play(room, strip).outcome, isNot(Outcome.escaped), reason: strip);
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
    expect(
      play(Level.upperGallery, 'Ae Cr Gc Tz').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(play(Level.upperGallery, 'Tz Ae Cr Gc').escapedThrough!.dx, -1);
  });

  test('Three Bends requires every slot in both transfer routes', () {
    const room = Level.threeBends;
    for (final code in ['PHr 2 Gc Cd Au Gz Cr D', 'PHr 2 Gc Cd Au Gz D Cr']) {
      expect(play(room, code).outcome, isNot(Outcome.escaped), reason: code);
    }
    for (final code in galeRoutes[room]!) {
      final words = code.split(' ');
      for (var i = 0; i < words.length; i++) {
        final shorter = ([...words]..removeAt(i)).join(' ');
        expect(
          play(room, shorter).outcome,
          isNot(Outcome.escaped),
          reason: shorter,
        );
      }
    }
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
    expect(
      play(level, 'Cr D Au Cx PAl Gc 2').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
  });

  test('The Last Gale scores the right exit by the visible air reading', () {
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
    expect(
      loaded.remaining,
      loaded.initialReserve + loaded.taken - loaded.given + loaded.recovered,
    );
    expect(loaded.cargo, isNotNull);
    expect(loaded.score(null)!.record.mastery, isFalse);
    final early = play(level, 'PAr Cr Gc Au Gz Cd 2 D');
    expect(
      early.remaining,
      early.initialReserve + early.taken - early.given + early.recovered,
    );
    expect(early.reserve.round(), 3);
    expect(early.score(null)!.record.mastery, isTrue);
    // Changing the reading changes the goal at the same rounding boundary.
    early.remaining = 5 * quanta ~/ 2 - 1;
    expect(early.score(null)!.record.mastery, isFalse);
    early.remaining++;
    expect(early.score(null)!.record.mastery, isTrue);
    final spare = play(level, 'PAr Cr Gc Au Gz Cd 3 D');
    expect(
      spare.remaining,
      spare.initialReserve + spare.taken - spare.given + spare.recovered,
    );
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
    expect(
      play(l, 'Au Gz Cl D').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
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
    expect(
      play(Level.firstBreath, 'Gz').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(
      play(Level.firstBreath, 'Gx').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
  });
  test('only a rightward Transfer lifts the seed in Cross Draft', () {
    const room = Level.crossDraft;
    final wins = <String>[];
    for (final mark in choices(room)) {
      final a = Attempt(room, [mark]);
      while (a.outcome == null && a.step < playStepLimit) {
        a.advance();
      }
      if (a.outcome == Outcome.escaped) wins.add(tag(mark));
    }
    expect(wins, [tag(airMark('Tr'))]);
  });
  test('the transfer arrow crosses Nib and never uses core space', () {
    final a = play(Level.crossDraft, 'Tr', steps: 24);
    expect(a.remaining, a.initialReserve);
    expect(a.gale!.transfers.values.single, ((1, 5), (3, 5)));
    expect(a.gale!.tanks[(3, 5)]!.air, quanta);
    expect(
      play(Level.crossDraft, 'Tq').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(
      play(Level.crossDraft, 'Tr', steps: 25).gale!.tanks[(3, 5)]!.air,
      quanta - Gale.drain,
    );
    expect(a.gale!.tanks[(2, 6)]!.air, 0);
  });
  test('Short Gust drains the seed as Nib crosses the diagonal', () {
    const level = Level.shortGust;
    final code = galeRoutes[level]!.single;
    final crossing = play(level, code, steps: 8 * HeatEngine.beat);
    expect(crossing.gale!.transfers.values.single, ((5, 3), (3, 5)));
    expect(crossing.cargo, isNotNull);
    for (final shortcut in ['Tr Cr', 'Tc Cr', 'Cr Gc', 'Cx Gc', 'Tz', 'Cl']) {
      expect(
        play(level, shortcut).outcome,
        isNot(Outcome.escaped),
        reason: shortcut,
      );
    }
  });
  test('a full destination refuses Transfer without spending its source', () {
    final a = Attempt(Level.crossDraft, airStrip('Tr'));
    final wind = a.gale!;
    final source = wind.tanks[(1, 5)]!, target = wind.tanks[(3, 5)]!;
    target.air = quanta;
    wind.cast(a.program.single);
    expect(source.air, quanta);
    expect(a.interactions, isEmpty);
    target.air -= 17;
    wind.cast(a.program.single);
    expect(source.air, quanta - 17);
    expect(target.air, quanta);
    expect(a.remaining, a.initialReserve);
  });
  test('a partial Take saves only the unspent supply', () {
    final a = play(Level.catchTheGust, 'Ad', steps: 24);
    expect(a.remaining, a.initialReserve + quanta - 24 * Gale.drain);
    expect(a.gale!.tanks[(2, 5)]!.blowing, isFalse);
    expect(
      play(Level.catchTheGust, 'Cr Gc').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(
      play(Level.catchTheGust, 'Ad Gc').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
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
    expect(
      play(Level.wetHusk, 'Gc').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(play(Level.wetHusk, 'Cr Gc').carriedMass, .25);
  });
  test('Ballast Return needs the water from the launch gate', () {
    final heavy = play(Level.ballastReturn, 'Cr Aq Gz');
    expect(heavy.carriedMass, .25);
    expect(heavy.escapedThrough!.dx, -1);
    expect(
      play(Level.ballastReturn, 'Aq Gz').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(
      play(Level.ballastReturn, 'Cr Gz').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(
      play(Level.ballastReturn, 'Ax Cr Gc').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
  });
  test('the two late lifts resist the old two-glyph shortcut', () {
    for (final level in [Level.twinLift, Level.splitSky]) {
      expect(
        play(level, 'Ax Gz').outcome,
        anyOf(Outcome.stalled, Outcome.extinguished),
      );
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
        anyOf(Outcome.stalled, Outcome.extinguished),
      );
    }
  });

  test('a long Transfer crosses the wall before Nib reaches the pipe', () {
    final a = play(Level.highRegister, 'Tl', steps: 24);
    expect(a.gale!.transfers.values.single, ((4, 5), (3, 5)));
    expect(a.remaining, a.initialReserve);
    expect(
      play(Level.highRegister, 'Tr').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
  });
  test('a third soaked seed needs space for water', () {
    expect(
      play(Level.thirdStop, 'Ax Cr Gc').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(play(Level.thirdStop, 'Ax Cr Gc D').outcome, Outcome.escaped);
  });
  test('both sides of Full Chorus open and the third scoop needs Drop', () {
    expect(play(Level.fullChorus, 'Cl Gz Cd D').escapedThrough!.dx, -1);
    expect(play(Level.fullChorus, 'Cr Gc Cu D').escapedThrough!.dy, -1);
    for (final code in ['Cl Gz Cd', 'Cr Gc Cu', 'Au Gz Cl', 'Ax Gc Cr D']) {
      expect(
        play(Level.fullChorus, code).outcome,
        Outcome.stalled,
        reason: code,
      );
    }
  });

  test('the remaining dune lifts after two scoops', () {
    final first = play(Level.sandLift, 'Cr Gc', steps: 24);
    expect(first.bodies.first.mass, closeTo(.71, 1e-6));
    final lifted = play(Level.sandLift, 'Cr Gc', steps: 168);
    expect(lifted.bodies.first.mass, closeTo(.46, 1e-6));
    expect(lifted.bodies.first.top, lessThan(4));
    expect(
      play(Level.sandLift, 'Cr').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
    expect(
      play(Level.sandLift, 'Gc').outcome,
      anyOf(Outcome.stalled, Outcome.extinguished),
    );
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
