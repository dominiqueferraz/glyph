import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/inspection_data.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

import 'deepworks_test.dart' show marks;

void main() {
  test('every campaign instance exposes its material traits', () {
    const fuels = {
      Appearance.cork,
      Appearance.sponge,
      Appearance.wick,
      Appearance.braid,
      Appearance.rush,
      Appearance.timber,
      Appearance.flax,
      Appearance.resin,
      Appearance.rope,
      Appearance.moss,
      Appearance.charcoal,
      Appearance.pitch,
    };
    final seen = <Appearance>{};
    for (final level in Level.campaign) {
      final run = Attempt(level);
      for (final cell in <ThermalCell>[...run.sources, ...run.bodies]) {
        expect(
          run.hasProperty(cell, Property.hot),
          cell.inPlace && cell.thermalEnergy > 0,
          reason: '${level.title} at ${cell.column},${cell.row}',
        );
      }
      for (final store in run.sources) {
        expect(run.hasProperty(store, Property.liquid), store.isLava);
        expect(run.hasProperty(store, Property.electrical), !store.isLava);
        if (store.isLava) {
          expect(inspectItem(run, store).states, contains('Liquid'));
        }
      }
      for (final b in run.bodies) {
        final art = run.appearance(b);
        if (fuels.contains(art) && b.inPlace && b.faceBottom > b.faceTop) {
          seen.add(art);
          expect(
            run.hasProperty(b, Property.flammable),
            isTrue,
            reason: '${level.title} $art',
          );
          expect(
            run.hasProperty(b, Property.wetFlammable),
            run.hasProperty(b, Property.wet),
          );
        }
        if (art == Appearance.charcoal ||
            b.waterUnits > 0 && b.soluteUnits > 0) {
          expect(run.hasProperty(b, Property.electrical), isTrue);
        }
        if (art == Appearance.pumice || art == Appearance.granite) {
          expect(run.hasProperty(b, Property.flammable), isFalse);
        }
      }
    }
    expect(seen, containsAll(fuels));
  });

  test('a warm scoop keeps Hot only while it has positive heat', () {
    final run = Attempt(Level.cistern);
    final scoop = Load(Property.liquid, .25, .25, 1);
    expect(run.hasProperty(scoop, Property.hot), isTrue);
    scoop.heat = 0;
    expect(run.hasProperty(scoop, Property.hot), isFalse);
  });

  test('a broad cast shares heat with cork, aiming avoids it', () {
    for (final code in ['Bx', 'Bq']) {
      final run = Attempt(Level.lastGrain, marks(code));
      final cork = run.bodies.singleWhere((b) => run.art[b] == Appearance.cork);
      var hit = false;
      while (run.outcome == null && run.step < 30 * HeatEngine.hz) {
        run.advance();
        hit |= run.casts.any((c) => c.transfers.containsKey(cork));
      }
      expect(hit, code == 'Bx');
      expect(run.outcome == Outcome.escaped, code == 'Bq');
    }
  });

  for (final level in [Level.firstLight, Level.siphon]) {
    test('${level.title} recognises lava as a Liquid donor', () {
      final run = Attempt(level, [
        Inscription.assembled((
          action: HeatAction.transfer,
          source: Property.liquid,
          target: level.examples.first.target,
          reach: level.examples.first.reach,
        )),
      ]);
      expect(
        run.missingExamples(1).any((r) => r.action == HeatAction.transfer),
        isFalse,
      );
      while (run.casts.isEmpty &&
          run.step < 10 * HeatEngine.hz &&
          run.outcome == null) {
        run.advance();
      }
      expect(run.casts.first.donor, isA<HeatSource>());
      expect(run.casts.first.amount, greaterThan(0));
    });
  }
}
