import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'thaw_test.dart' show give, transfer;

void main() {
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
    expect(run.step, greaterThan(30 * HeatEngine.hz));
    expect(result!.outcome, run.outcome);
    expect(result.reason, run.stallReason);
    expect(run.bodies[result.barrier!], run.blockedBy);
    expect(result.property, run.blockedBy!.property);
  });

  test('a predicted stall allows the selected time for motion', () async {
    for (final delay in [Duration.zero, const Duration(seconds: 5)]) {
      final run = Attempt(Level.heatThief, [
        transfer(Property.meltable, Spell.upLeft),
      ]);
      expect((await run.forecast)?.lastCastStep, 0);
      void frame() =>
          run.playFrame(const Duration(milliseconds: 100), delay, () {
            for (var i = 0; i < HeatEngine.hz ~/ 10; i++) {
              run.advance();
            }
          });

      for (var i = 1; i < delay.inMilliseconds ~/ 100; i++) {
        frame();
        expect(run.outcome, isNull);
      }
      frame();
      expect(run.outcome, Outcome.stalled);
      expect(
        run.step,
        delay == Duration.zero ? HeatEngine.hz ~/ 10 : 5 * HeatEngine.hz,
      );
    }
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

  test('a repeating heat exchange forecasts a loop', () async {
    final run = Attempt(Level.firstLight, [
      give(Property.flammable),
      const Inscription.assembled((
        action: HeatAction.take,
        source: null,
        target: Property.flammable,
        reach: Spell.ahead,
      )),
    ]);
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
    'slow wins keep playing and exhaustion includes the final pulse',
    () async {
      for (final reach in [Spell.ahead, Spell.nearby]) {
        final run = Attempt(Level.frozenSill, [
          reach == Spell.nearby
              ? transfer(Property.meltable)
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
