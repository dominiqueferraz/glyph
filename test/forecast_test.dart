import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'legacy_rooms.dart';

import 'package:glyph/settings.dart';

import 'deepworks_test.dart' show marks;
import 'gale_routes.dart' show airStrip;
import 'granite_ledge.dart';
import 'star_programs.dart' show sparkRoutes;
import 'thaw_test.dart' show give, transfer;

void main() {
  test(
    'discarding a pending forecast leaves the next attempt independent',
    () async {
      final old = Attempt(Level.rainShadow, marks('GLr TLFl'));
      final pending = old.forecast;
      old.cancelForecast();
      expect(await pending, isNull);
      expect(old.step, 0);
      final fresh = Attempt(Level.rainShadow, marks('GLr TLFl'));
      expect((await fresh.forecast)?.outcome, Outcome.stalled);
    },
  );

  for (final (level, code) in [
    (Level.kickoff, 'PAr GF'),
    (Level.rainRoom, 'GFd PAx'),
    (Level.interval, 'PAl PA'),
    (Level.shuttle, 'PAl GFq'),
    (Level.conservatory, 'GFl PAl'),
    (Level.skatingHall, 'Cd PAl'),
  ]) {
    test(
      'still-room wobble in ${level.title} resolves within 30 seconds',
      () async {
        final run = Attempt(level, marks(code));
        final prediction = await run.forecast;
        while (run.outcome == null && run.step < 30 * HeatEngine.hz) {
          run.advance();
        }
        expect(run.outcome, Outcome.loop);
        expect(run.stallReason, StallReason.noProgress);
        expect(prediction?.outcome, Outcome.loop);
        expect(prediction?.loopStartStep, run.loopStartStep);
      },
    );
  }

  for (final (level, code) in [
    (Level.saltWheel, 'Cx AMr Pr'),
    (longSaltWheel, 'Cx AMr Pr'),
    (Level.bankedFire, 'AMx PHr TLMx'),
  ]) {
    test(
      'High Water strip loops in ${level.title} only after settling',
      () async {
        final original = Attempt(Level.highWater, marks(code));
        while (original.outcome == null && original.step < forecastSteps) {
          original.advance();
        }
        expect(original.outcome, Outcome.escaped);

        final run = Attempt.diagnostic(level, marks(code));
        final prediction = await forecastFailure(run, budget: null);
        expect(prediction?.outcome, Outcome.loop);
        while (run.outcome == null && run.step < 900 * HeatEngine.hz) {
          run.advance();
        }
        expect(run.outcome, Outcome.loop);
        expect(run.loopStartStep, prediction!.loopStartStep);
        expect(run.step - run.loopStartStep!, greaterThan(120 * HeatEngine.hz));
        if (level == longSaltWheel) {
          expect(run.step, greaterThan(450 * HeatEngine.hz));
        }
      },
    );
  }

  test('recoil cannot power a shutter through fixed mica', () async {
    const pushes = ['PH', 'PA', 'PHu', 'PAu'];
    for (final code in [
      for (final first in pushes)
        for (final second in pushes)
          if (!first.endsWith('u') || !second.endsWith('u')) '$first $second',
    ]) {
      final run = Attempt(Level.seaFan, marks(code));
      final prediction = await forecastFailure(run, budget: null);
      expect(prediction?.outcome, Outcome.stalled, reason: code);
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, Outcome.stalled, reason: code);
      expect(run.stallReason, StallReason.noProgress);
    }
  });

  test(
    'mixed Frost recoil with floating ice resolves in forecast and live play',
    () async {
      final run = Attempt.diagnostic(recoilFixture, marks('GLu AMd PAd'));
      final prediction = await forecastFailure(run, budget: null);
      expect(prediction?.outcome, Outcome.loop);
      expect(run.step, 0);
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, Outcome.loop);
      expect(run.loopStartStep, prediction!.loopStartStep);
      expect(run.step - run.loopStartStep!, greaterThan(120 * HeatEngine.hz));
    },
  );

  test('resting water does not delay stalls without impulses', () {
    final run = Attempt(Level.spillway, marks('Cz D'));
    while (run.outcome == null && run.step < 3 * HeatEngine.hz) {
      run.advance();
    }
    expect(run.outcome, Outcome.stalled);
  });

  test(
    'paired pushes settle Pendulum water before the repeat window',
    () async {
      final run = Attempt.diagnostic(
        longPendulum,
        marks('Cz Mx PAr PAr 3 D THMx'),
      );
      final prediction = await forecastFailure(run, budget: null);
      expect(prediction?.outcome, Outcome.loop);
      while (run.outcome == null && run.step < 145 * HeatEngine.hz) {
        run.advance();
      }
      expect(run.outcome, Outcome.loop);
      expect(run.loopStartStep, prediction?.loopStartStep);
      expect(run.released.first.x.floor(), 5);
    },
  );

  test('the standard horizon covers late stalls', () async {
    for (final (level, code, end, tick) in [
      (Level.firstWash, 'Cr D GLr', Outcome.stalled, 26808),
      (drippingRainShadow, 'GLr TLFl', Outcome.stalled, 23760),
      (longRainShadow, 'GLr TLFl', Outcome.stalled, 19248),
    ]) {
      final run = Attempt.diagnostic(level, marks(code));
      final result = await forecastFailure(run, budget: null);
      expect(result?.outcome, end, reason: level.title);
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.step, tick, reason: level.title);
      expect(run.outcome, end);
    }
  });

  test(
    'Spark refill loops match the live circuit and the reed clock',
    () async {
      for (final (room, omitted, start, period) in [
        (Level.priority, 2, 19, 20),
        (Level.theRelay, 0, 127, 12.6),
        (Level.silverSeam, 2, 24, 80),
        (Level.breakBeforeMake, 3, 17, 20),
        (quietRefill, 2, 25, 80),
      ]) {
        final route = marks(switch (room) {
          _ when room == quietRefill => 'Pr 3 Pl Qx',
          Level.theRelay => 'Lr 1 PHx 1 Qx',
          _ => sparkRoutes[room.profile]!,
        });
        final run = Attempt.diagnostic(room, [...route]..removeAt(omitted));
        final prediction = await forecastFailure(run, budget: null);
        expect(prediction?.outcome, Outcome.loop, reason: room.title);
        expect(prediction?.loopStartStep, start * HeatEngine.beat);
        while (run.outcome == null && run.step < 90 * HeatEngine.hz) {
          run.advance();
        }
        expect(run.outcome, Outcome.loop, reason: room.title);
        expect(run.loopStartStep, prediction!.loopStartStep);
        expect(run.step - run.loopStartStep!, period * HeatEngine.hz);
        expect(run.recovered, greaterThan(0));
        expect(
          await forecastFailure(Attempt(room, route), budget: null),
          isNull,
        );
      }
    },
  );

  test('horizontal recoil can repeat between waits and with cargo', () async {
    for (final (room, strip) in [
      (Level.interval, marks('PAl')),
      (Level.kickoff, marks('PAr 3')),
      (Level.stoneSkip, airStrip('PAr 2')),
      (Level.copperTwin, airStrip('PAr Ax Cr')),
      (Level.bellRope, airStrip('Cl Tz D Ac Cx PAr Gz')),
    ]) {
      final run = Attempt.diagnostic(room, strip);
      final prediction = await forecastFailure(run, budget: null);
      while (run.outcome == null && run.step < 90 * HeatEngine.hz) {
        run.advance();
      }
      expect(prediction?.outcome, Outcome.loop, reason: room.title);
      expect(run.outcome, Outcome.loop, reason: room.title);
      expect(prediction?.loopStartStep, run.loopStartStep);
    }
  });

  test('sideways aiming can still lead to a late escape', () async {
    // A second direction or slight vertical recoil breaks the pattern.
    for (final (room, strip, tick) in [
      (longBellRope, airStrip('Cl PAl D Ac Cx PAr Gz 2'), 8573),
      (longBellRope, airStrip('Cl Tz D PAl Cx PAr Gz 2'), 8590),
      (longTwinLift, airStrip('Tc Cx PAl Gz'), 6850),
      (longFirstDraw, marks('GMc Cc PAr'), 5209),
    ]) {
      final run = Attempt.diagnostic(room, strip);
      expect(await forecastFailure(run, budget: null), isNull);
      while (run.outcome == null && run.step < tick) {
        run.advance();
      }
      expect(run.outcome, Outcome.escaped, reason: room.title);
      expect(run.step, tick);
    }
  });

  test('a temporary flat stretch can still end in exhaustion', () {
    for (final (code, tick) in [
      ('Cr PAr Ax Gz Cl', 10680),
      ('Cr PAr Gc Au Gz Cl', 10224),
    ]) {
      final run = Attempt.diagnostic(Level.windStair, airStrip(code));
      while (run.outcome == null && run.step < tick) {
        run.advance();
      }
      expect(run.outcome, Outcome.extinguished);
      expect(run.step, tick);
    }
  });

  test('failed Frost detours settle in under eleven seconds', () {
    for (final (room, code) in [
      (Level.whiteMortar, 'Cl Cr D GLl'),
      (Level.fireTongue, 'GLl AFr AF'),
    ]) {
      final a = Attempt(room, marks(code));
      while (a.outcome == null && a.step < 11 * HeatEngine.hz) {
        a.advance();
      }
      expect(a.outcome, Outcome.stalled, reason: room.title);
    }
  });

  test('Ballast clears the former long recoil in under half a minute', () {
    final run = Attempt(Level.ballast, marks('AM PHx PHx LHe'));
    while (run.outcome == null && run.step < 30 * HeatEngine.hz) {
      run.advance();
    }
    expect(run.outcome, Outcome.escaped);
    expect(run.step, 1575);
  });

  test('the old Ballast layout keeps its late escape', () {
    final grid = [...recoilBallast.grid]..[3] = 'i~~~Niiii';
    final run = Attempt.diagnostic(
      RoomPlan(Level.ballast, grid),
      marks('AM PHx PHx'),
    );
    while (run.outcome == null && run.step < 191642) {
      run.advance();
    }
    expect(run.outcome, Outcome.escaped);
    expect(run.step, 191642);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test(
    'repeated impulses use simulated time and matching cast phases',
    () async {
      for (final (room, strip) in [
        (longPump, marks('Cz PAr PAr 3 D')),
        (longPendulum, marks('Cz Mx PAr PAr 3 D THMx')),
        (Level.saltWheel, marks('PHx Jz')),
        // Preserve the original submerged recoil regression.
        (
          RoomPlan(Level.thinNeck, const [
            'iiiiiiiii',
            'iiiNpbiii',
            'iiiiiNiii',
            'iii#~U~a>',
            'iii#~~~Ci',
            'iii#iiiii',
          ], startCharge: 56),
          marks('AM PHx'),
        ),
        (longUndertide, marks('GLu PAd')),
        (Level.stoneSkip, airStrip('PAr Cr')),
      ]) {
        final a = Attempt.diagnostic(room, strip);
        final predicted = await forecastFailure(a, budget: null);
        expect(predicted?.outcome, Outcome.loop, reason: room.profile.title);
        expect(a.step, 0);
        while (a.outcome == null && a.step < 450 * HeatEngine.hz) {
          a.advance();
        }
        expect(a.outcome, Outcome.loop, reason: room.profile.title);
        expect(a.loopStartStep, predicted!.loopStartStep);
        if (room == longUndertide) {
          expect(a.loopStartStep!, lessThan(20 * HeatEngine.hz));
          expect(a.recoveredHeat, greaterThan(10));
          expect(a.reserveUnits, a.initialReserve);
        }
        expect(
          a.step - a.loopStartStep!,
          120 * HeatEngine.hz + HeatEngine.beat,
        );
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test('the old Twin Lift can break a long apparent wobble', () {
    final rows = [...longTwinLift.grid]..[4] = '###0#.#';
    final a = Attempt.diagnostic(
      RoomPlan(Level.twinLift, rows),
      airStrip('Tc Cx PAl Gz'),
    );
    while (a.outcome == null && a.step < 29077) {
      a.advance();
    }
    expect(a.outcome, Outcome.escaped);
  });

  test('Twin Bells forecasts bounded impulses and empty Push sweeps', () async {
    for (final code in ['PH', 'P', 'PA', 'PAl', 'PHc', 'PAc', 'Lx']) {
      final live = Attempt.diagnostic(submergedCork, marks(code));
      final result = await forecastFailure(live, budget: null);
      expect(result?.outcome, Outcome.loop, reason: code);
      while (live.outcome == null && live.step < forecastSteps) {
        live.advance();
      }
      expect(live.outcome, Outcome.loop, reason: code);
      expect(live.loopStartStep, result?.loopStartStep);
      expect(live.step, lessThanOrEqualTo(60 * HeatEngine.hz));
    }
  });

  test('slow tides finish only after the repeat is confirmed', () async {
    for (final (code, step) in [('P', 28920), ('Px', 23496)]) {
      final a = Attempt.diagnostic(tidalLoop, marks(code));
      final result = await forecastFailure(a, budget: null);
      expect(result?.outcome, Outcome.loop);
      expect(a.step, 0);
      while (a.outcome == null && a.step < step) {
        a.advance();
      }
      expect(a.outcome, Outcome.loop);
      expect(a.step, step);
      expect(a.step - a.loopStartStep!, 25 * HeatEngine.hz);
      expect(a.loopStartStep, result!.loopStartStep);
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('repeated impulses resolve within the forecast across the campaign', () {
    // Between-cast reversals, circulating drops, buoyant cork, alternating
    // contacts and a loose piece bobbing against a ledge.
    for (final (level, code) in [
      (Level.shortGust, 'LHx'),
      (Level.highRegister, 'LWx'),
      (Level.cathedral, 'PHe'),
      (Level.fallingStar, 'PHx'),
      (Level.twinGalleries, 'PHx'),
      (Level.conservatory, 'Lx'),
    ]) {
      final run = Attempt.diagnostic(level, marks(code));
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, Outcome.loop, reason: level.title);
      expect(run.stallReason, StallReason.noProgress);
      expect(run.blockedBy, isNotNull);
    }
  });

  test('contact-free steering chatter in a still room is a loop', () async {
    // Carrying a sample, Nib cannot climb and keeps crossing the point where
    // it turns back to centre. Nothing else in the room changes.
    for (final code in ['Cd GFu', 'GFu Cd']) {
      final run = Attempt.diagnostic(Level.leak, marks(code));
      final prediction = await forecastFailure(run, budget: null);
      expect(prediction?.outcome, Outcome.loop, reason: code);
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, Outcome.loop, reason: code);
      expect(run.stallReason, StallReason.noProgress);
      expect(run.loopStartStep, prediction!.loopStartStep);
      expect(run.cargo, isNotNull);
      expect(run.interactions, isEmpty);
    }
  });

  test('recoil inside an outlet can still lead to escape', () async {
    final grid = [...longLowTide.grid]..[2] = '##.JWWJ.#';
    final run = Attempt.diagnostic(
      RoomPlan(Level.lowTide, grid),
      marks('Cd PAr 2'),
    );
    expect(await forecastFailure(run, budget: null), isNull);
    while (run.outcome == null && run.step < 29117) {
      run.advance();
    }
    expect(run.outcome, Outcome.escaped);
    expect(run.step, 29117);
  });

  test('The old Low Tide escapes after several minutes of impulses', () {
    for (final (code, tick) in [
      ('Px', 25558),
      ('PAx', 33497),
      ('Mx PAx', 33497),
    ]) {
      final run = Attempt.diagnostic(longLowTide, marks(code));
      while (run.outcome == null && run.step < tick) {
        run.advance();
      }
      expect(run.outcome, Outcome.escaped, reason: code);
      expect(run.step, tick);
    }
  });

  test('a recurring wall impulse needs no exact pose match', () async {
    // Each of the six multi-slot failures kept running for 900 seconds.
    // The two solo cases previously took over ten minutes to match.
    for (final (room, strip) in [
      (Level.conservatory, marks('Cu PAl 2 D')),
      (Level.glassHook, marks('LHq')),
      (Level.twinGalleries, airStrip('PHl')),
      (Level.secondPass, airStrip('Gc PAr')),
      (Level.secondPass, airStrip('Gc PHr')),
      (Level.acrossThePool, airStrip('PAl Ax Gz')),
      (Level.acrossThePool, airStrip('PAl Au Gz')),
      (Level.acrossThePool, airStrip('PAl Tx')),
    ]) {
      final a = Attempt.diagnostic(room, strip);
      final prediction = await forecastFailure(a, budget: null);
      expect(prediction?.outcome, Outcome.loop, reason: room.title);
      expect(a.step, 0);
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
      }
      expect(a.outcome, Outcome.loop, reason: room.title);
      expect(a.stallReason, StallReason.noProgress);
      expect(a.blockedBy, isNotNull);
      expect(a.bodies[prediction!.barrier!], a.blockedBy);
    }
  });

  test(
    'the same approaches stay live when a later cast clears the gate',
    () async {
      for (final (room, strip) in [
        (Level.conservatory, marks('Cu PAl 2 D Md')),
        (Level.secondPass, airStrip('Cr Gc PAr')),
        (Level.secondPass, airStrip('Cr Gc PHr')),
        (Level.acrossThePool, airStrip('PAl Ax Cl Gz')),
        (Level.acrossThePool, airStrip('PAl Au Cl Gz')),
        (Level.acrossThePool, airStrip('PAl Tx Cl')),
      ]) {
        final a = Attempt(room, strip);
        expect(
          await forecastFailure(a, budget: null),
          isNull,
          reason: room.title,
        );
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        expect(a.outcome, Outcome.escaped, reason: room.title);
      }
    },
  );

  test('a long stall is found without changing the live room', () async {
    final run = Attempt(Level.heatThief, [
      transfer(Property.meltable, Spell.upLeft),
    ]);
    // Compare the simulations independently of scheduling on a busy host.
    final result = await forecastFailure(run, budget: null);
    expect(result?.outcome, Outcome.stalled);
    expect(result?.lastCastStep, 0);
    expect(run.step, 0);
    expect(run.outcome, isNull);
    expect(run.sources.single.supplied, 0);
    while (run.step < forecastSteps && run.outcome == null) {
      run.advance();
    }
    expect(run.step, greaterThan(6 * HeatEngine.hz));
    expect(result!.outcome, run.outcome);
    expect(result.reason, run.stallReason);
    expect(run.bodies[result.barrier!], run.blockedBy);
    expect(result.property, run.blockedBy!.property);
  });

  test('a predicted stall allows the selected time for motion', () async {
    for (final setting in FailureDelay.values) {
      final delay = setting.duration;
      final run = Attempt(Level.heatThief, [
        transfer(Property.meltable, Spell.upLeft),
      ]);
      expect((await run.forecast)?.lastCastStep, 0);
      void frame() =>
          run.playFrame(const Duration(milliseconds: 100), delay, () {
            for (var i = 0; i < HeatEngine.hz ~/ 10; i++) {
              run.advance();
            }
          }, untilLoop: setting == FailureDelay.untilLoop);

      for (var i = 1; i < delay.inMilliseconds ~/ 100; i++) {
        frame();
        expect(run.outcome, isNull);
      }
      frame();
      expect(run.outcome, Outcome.stalled);
      expect(
        run.step,
        delay == Duration.zero
            ? HeatEngine.hz ~/ 10
            : delay.inSeconds * HeatEngine.hz,
      );
    }
  });

  test(
    'the selector respects the first failure including the deadline',
    () async {
      for (final (level, code, reason) in [
        (Level.theExchange, 'Wz Qc 3 3 3', StallReason.timeLimit),
        (Level.hotCoals, 'AFl GLx AM AL', StallReason.overload),
        (recoilBallast, 'PHx PHx LHe', StallReason.timeLimit),
        (Level.heatThief, 'M', StallReason.noMatch),
      ]) {
        for (final setting in FailureDelay.values) {
          final a = Attempt(level, marks(code));
          final result = await a.forecast;
          expect(result?.reason, reason, reason: level.title);
          final delay = setting.duration;
          if (delay > Duration.zero) {
            a.playFrame(
              delay - const Duration(milliseconds: 1),
              delay,
              a.advance,
              untilLoop: setting == FailureDelay.untilLoop,
            );
            expect(a.outcome, isNull);
          }
          a.playFrame(
            const Duration(milliseconds: 1),
            delay,
            a.advance,
            untilLoop: setting == FailureDelay.untilLoop,
          );
          expect(a.outcome, result!.outcome);
          expect(a.stoppedAtForecast, isTrue);
          expect(a.stallReason, reason);
          expect(a.step, lessThan(HeatEngine.beat));
        }
      }
    },
  );

  test('casts on a blocked route can still overload Nib', () async {
    final run = Attempt(Level.siphon, marks('GFx AHx'));
    expect((await run.forecast)?.outcome, Outcome.stalled);
    const delay = Duration(seconds: 5);
    for (var i = 0; i < 50; i++) {
      run.playFrame(const Duration(milliseconds: 100), delay, () {
        for (var j = 0; j < HeatEngine.hz ~/ 10 && run.outcome == null; j++) {
          run.advance();
        }
      });
    }
    expect(run.taken, greaterThan(0));
    expect(run.outcome, Outcome.extinguished);
    expect(run.stallReason, StallReason.overload);
    expect(run.stoppedAtForecast, isFalse);
  });

  test('live depletion stops physics while the result waits', () {
    final a = Attempt(Level.firstLight, [give(Property.flammable)]);
    const delay = Duration(seconds: 5);
    a.playFrame(const Duration(seconds: 2), delay, () {
      while (a.outcome == null && a.step < 8 * HeatEngine.hz) {
        a.advance();
      }
    });
    expect(a.stallReason, StallReason.depleted);
    expect(a.outcome, isNull);
    final end = a.step;
    a.playFrame(const Duration(seconds: 2), delay, a.advance);
    expect(a.step, end);
    expect(a.outcome, isNull);
    a.playFrame(const Duration(seconds: 1), delay, a.advance);
    expect(a.step, end);
    expect(a.stoppedAtForecast, isFalse);
    expect(a.outcome, Outcome.extinguished);
  });

  test('a timed-out prediction leaves the live attempt playable', () async {
    final run = Attempt(Level.heatThief, [
      transfer(Property.meltable, Spell.upLeft),
    ]);
    expect(await forecastFailure(run, budget: Duration.zero), isNull);
    expect(run.step, 0);
    expect(run.outcome, isNull);
    run.advance();
    expect(run.step, 1);
  });

  test('forecast loops stop at the delay even with future casts', () async {
    for (final seconds in [0, 1, 5]) {
      final run = Attempt(Level.shortGust, marks('LHx'));
      final result = await run.forecast;
      expect(result?.outcome, Outcome.loop);
      expect(result!.lastCastStep, greaterThan(5 * HeatEngine.hz));

      void frame() => run.playFrame(
        const Duration(milliseconds: 100),
        Duration(seconds: seconds),
        () {
          for (var i = 0; i < HeatEngine.hz ~/ 10; i++) {
            run.advance();
          }
        },
      );

      for (var i = 1; i < seconds * 10; i++) {
        frame();
        expect(run.outcome, isNull);
      }
      frame();
      expect(run.outcome, Outcome.loop);
      expect(run.step, lessThan(result.lastCastStep));
      expect(run.blockedBy, run.bodies[result.barrier!]);
      expect(run.stallReason, result.reason);
    }
  });

  test(
    'Until Loop shows three active seconds from the matching motion',
    () async {
      for (final (room, strip) in [
        (Level.conservatory, marks('Cx 1 D')),
        (Level.secondPass, airStrip('Gc PAr')),
        (Level.shortGust, marks('LHx')),
        (Level.twinGalleries, airStrip('PHx')),
      ]) {
        final run = Attempt(room, strip);
        final result = await run.forecast;
        expect(result?.outcome, Outcome.loop, reason: room.title);
        final start = result!.loopStartStep!;
        expect(start, greaterThan(0));
        expect(start, lessThanOrEqualTo(result.lastCastStep));
        if (room == Level.twinGalleries) {
          // This wobble starts long before the three matching windows.
          expect(start, lessThan(10 * HeatEngine.hz));
        }
        // Approach at normal speed, then watch the loop at 4x.
        void frame(int ticks) => run.playFrame(
          const Duration(milliseconds: 100),
          const Duration(seconds: 5),
          () {
            for (var i = 0; i < ticks && run.outcome == null; i++) {
              run.advance();
            }
          },
          untilLoop: true,
        );
        while (run.step < start && run.outcome == null) {
          frame(12);
        }
        expect(run.step, start);
        for (var i = 0; i < 29; i++) {
          frame(48);
          expect(run.outcome, isNull, reason: room.title);
        }
        frame(48);
        expect(run.outcome, Outcome.loop, reason: room.title);
      }
    },
  );

  test('Until Loop also previews a live loop without a forecast', () {
    final run = Attempt(Level.conservatory, marks('Cx 1 D'));
    final reference = Attempt(Level.conservatory, marks('Cx 1 D'));
    while (reference.outcome == null && reference.step < forecastSteps) {
      reference.advance();
    }
    expect(reference.outcome, Outcome.loop);
    void frame() => run.playFrame(
      const Duration(milliseconds: 100),
      const Duration(seconds: 5),
      () {
        for (var i = 0; i < 12; i++) {
          run.advance();
        }
      },
      untilLoop: true,
    );
    while (run.step < reference.step && run.outcome == null) {
      frame();
    }
    for (var i = 0; i < 29; i++) {
      frame();
      expect(run.outcome, isNull);
    }
    frame();
    expect(run.outcome, Outcome.loop);
  });

  test('repeated scooping and dropping forecasts a loop', () async {
    final run = Attempt(Level.conservatory, marks('Cx 1 D'));
    final forecast = run.forecast;
    expect(run.forecast, same(forecast));
    expect((await forecast)?.outcome, Outcome.loop);

    // Play at 4× so the first repetition occurs well before the deadline.
    const delay = Duration(seconds: 5);
    for (var i = 1; i < 50; i++) {
      run.playFrame(const Duration(milliseconds: 100), delay, () {
        for (var j = 0; j < 2 * HeatEngine.beat && run.outcome == null; j++) {
          run.advance();
        }
      });
      expect(run.outcome, isNull);
    }
    expect(run.step, greaterThan(19 * HeatEngine.hz));
    run.playFrame(const Duration(milliseconds: 100), delay, run.advance);
    expect(run.outcome, Outcome.loop);
  });

  test(
    'slow wins keep playing and forecasts identify the final pulse',
    () async {
      for (final reach in [Spell.downRight, Spell.nearby]) {
        final run = Attempt(Level.frozenSill, [
          reach == Spell.nearby
              ? transfer(Property.meltable, Spell.nearby)
              : give(Property.meltable),
          transfer(Property.liquid, reach),
        ]);
        expect(await run.forecast, isNull);
      }
      final burn = Attempt(Level.firstLight, [give(Property.flammable)]);
      final result = await burn.forecast;
      expect(result?.outcome, Outcome.extinguished);
      expect(result?.lastCastStep, 31 * HeatEngine.beat);
      expect(burn.heat, 10);
    },
  );
}
