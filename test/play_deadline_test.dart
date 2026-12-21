import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/exit_progress.dart';
import 'package:glyph/shaft.dart';

import 'campaign_test.dart' show programs;
import 'deepworks_test.dart' show marks;
import 'gale_routes.dart' show airStrip;
import 'legacy_rooms.dart';
import 'room_support.dart';

void main() {
  test(
    'progress warnings never interrupt a late win inside the limit',
    () async {
      final run = Attempt(longEbbReturn, marks('Wz Pl Qz PHx Qc'));
      final progress = ExitProgress(run);
      expect(await run.forecast, isNull);
      while (run.outcome == null && run.step < playStepLimit) {
        run.advance();
        if (run.step % HeatEngine.beat == 0) progress.sample(run);
      }
      expect(progress.firstWarningStep, isNotNull);
      expect(
        progress.firstWarningStep!,
        greaterThanOrEqualTo(10 * HeatEngine.hz),
      );
      expect(run.outcome, Outcome.escaped);
      expect(run.step, 3582);
    },
  );

  test('an early warning requires a forecast through the deadline', () async {
    final run = Attempt(longIcefall, marks('GLd AMu'));
    expect(await forecastFailure(run, budget: Duration.zero), isNull);
    final prediction = await run.forecast;
    expect(prediction?.reason, StallReason.timeLimit);
    expect(run.step, 0);
    run.playFrame(
      const Duration(milliseconds: 500),
      const Duration(seconds: 1),
      run.advance,
    );
    expect(run.outcome, isNull);
    run.playFrame(
      const Duration(milliseconds: 500),
      const Duration(seconds: 1),
      run.advance,
    );
    expect(run.stoppedAtForecast, isTrue);
    expect(run.outcome, Outcome.stalled);
  });

  test('manual steps stop exactly at 30 seconds without a worker', () {
    final run = Attempt(longIcefall, marks('GLd AMu'));
    for (var step = 1; step < playStepLimit; step++) {
      run.advance();
    }
    expect(run.outcome, isNull);
    run.advance();
    expect(run.outcome, Outcome.stalled);
    expect(run.stallReason, StallReason.timeLimit);
    run.advance();
    expect(run.step, playStepLimit);
  });

  test('a moving attempt without a warning runs to the deadline', () async {
    final level = Level.campaign[197];
    final run = Attempt(level, [...programs[level]!.first]..removeAt(6));
    expect(await run.forecast, isNull);
    while (run.outcome == null && run.step < playStepLimit) {
      run.advance();
    }
    expect(run.step, playStepLimit);
    expect(run.stallReason, StallReason.timeLimit);
  });

  test(
    'the shorter descents keep both alternative exits within 30 seconds',
    () {
      const l = Level.theLastGale;
      checkRoomSupport(l);
      final old = RoomPlan(
        l,
        [...l.grid]..insertAll(11, List.filled(2, '#########.#.#########')),
      );
      for (final code in ['PAr Cr Gc Ae Gz Cd 2', 'PAr Cr Gc Au Gz Cd 2 D']) {
        final before = Attempt.diagnostic(old, airStrip(code));
        while (before.outcome == null && before.step < 4000) {
          before.advance();
        }
        expect(before.outcome, Outcome.escaped);
        expect(before.step, greaterThan(playStepLimit));
        final after = Attempt(l, airStrip(code));
        while (after.outcome == null && after.step < playStepLimit) {
          after.advance();
        }
        expect(after.outcome, Outcome.escaped);
        expect(after.step, lessThan(playStepLimit));
      }
    },
  );

  for (final (old, code, outcome) in [
    (longFirstDraw, 'GMc Cc PAr', Outcome.loop),
    (longTwinLift, 'Tc Cx PAl Gz', Outcome.extinguished),
    for (final code in ['Px', 'PAx', 'Mx PAx'])
      (longLowTide, code, Outcome.loop),
  ]) {
    final level = old.profile;
    test(
      '${level.title} rejects $code through the layout before the deadline',
      () async {
        checkRoomSupport(level);
        final strip = level.gale ? airStrip(code) : marks(code);
        final prior = Attempt(old, strip);
        while (prior.outcome == null && prior.step < playStepLimit) {
          prior.advance();
        }
        expect(prior.stallReason, StallReason.timeLimit);
        final run = Attempt.diagnostic(level, strip);
        while (run.outcome == null && run.step < playStepLimit) {
          run.advance();
        }
        expect(run.outcome, outcome);
        expect(run.step, lessThan(playStepLimit));
        expect((await Attempt(level, strip).forecast)?.outcome, outcome);
      },
    );
  }
}
