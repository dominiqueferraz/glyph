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
    expect(run.step, 0);
    expect(run.outcome, isNull);
    expect(run.sources.single.supplied, 0);
    while (run.step < forecastSteps && run.outcome == null) {
      run.advance();
    }
    expect(run.step, greaterThan(150 * HeatEngine.hz));
    expect(result!.outcome, run.outcome);
    expect(result.reason, run.stallReason);
    expect(run.bodies[result.barrier!], run.blockedBy);
    expect(result.property, run.blockedBy!.property);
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
      const Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.flammable,
        target: Property.hot,
        reach: Spell.downRight,
      )),
      transfer(Property.flammable, Spell.upLeft),
    ]);
    final forecast = run.forecast;
    expect(run.forecast, same(forecast));
    expect((await forecast)?.outcome, Outcome.loop);
  });

  test(
    'slow wins keep playing and exhaustion is forecast immediately',
    () async {
      for (final reach in [Spell.downRight, Spell.nearby]) {
        final run = Attempt(Level.frozenSill, [
          transfer(Property.liquid, reach),
        ]);
        expect(await run.forecast, isNull);
      }
      final burn = Attempt(Level.firstLight, [give(Property.flammable)]);
      expect((await burn.forecast)?.outcome, Outcome.extinguished);
      expect(burn.heat, 10);
    },
  );
}
