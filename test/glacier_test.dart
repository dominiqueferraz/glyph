import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show marks;
import 'glacier_routes.dart';
import 'legacy_rooms.dart';
import 'thaw_test.dart' show totals;
import 'tide_caves_test.dart' show replay, singleGlyphs;

void main() {
  test('no ordering of the Salt Marsh trio opens the nine new crossings', () {
    for (final level in [
      Level.catchBasin,
      Level.highWater,
      Level.bankedFire,
      Level.twinFalls,
      Level.coldStorage,
      Level.thinNeck,
      Level.flue,
      Level.kilnMouth,
      Level.emberStair,
    ]) {
      for (final code in [
        'AM GLu AF',
        'AM AF GLu',
        'GLu AM AF',
        'GLu AF AM',
        'AF AM GLu',
        'AF GLu AM',
      ]) {
        final run = Attempt(level, marks(code));
        while (run.outcome == null && run.step < forecastSteps) {
          run.advance();
        }
        expect(
          run.outcome,
          isNot(Outcome.escaped),
          reason: '${level.title} $code',
        );
      }
    }
  });

  test('pumice sinks, cork rises and the thawed support drops granite', () {
    for (final (level, kind, down) in [
      (Level.highWater, Appearance.pumice, true),
      (Level.twinFalls, Appearance.cork, false),
      (Level.thinNeck, Appearance.granite, true),
    ]) {
      final code = level == Level.thinNeck
          ? routes[level]!.$2
          : routes[level]!.$1;
      final a = replay(level, code, Outcome.escaped);
      final body = a.art.keys.singleWhere((b) => a.art[b] == kind);
      expect(
        body.row,
        down ? greaterThan(body.initialRow) : lessThan(body.initialRow),
      );
      if (kind == Appearance.pumice) expect(body.boundWater, greaterThan(0));
    }
  });

  test(
    'the timed Flue route makes vapour and the other moves heat directly',
    () {
      final (direct, timed, _) = routes[Level.flue]!;
      for (final code in [direct, timed]) {
        final a = Attempt(Level.flue, marks(code));
        var steam = false;
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          steam |= a.mist.any((p) => p.phase == Phase.vapour);
        }
        expect(a.outcome, Outcome.escaped);
        expect(steam, code == timed);
      }
    },
  );

  test('Icefall blocks the old routes and needs each step to go right', () {
    for (final code in [
      'TLM PHu',
      'GLd AM',
      'GLz GLc AMd',
      'JHu GLc AMd',
      'GLc AM',
      'Cx AM',
      'Cx GLc',
    ]) {
      final run = Attempt(Level.icefall, marks(code));
      while (run.outcome == null && run.step < playStepLimit) {
        run.advance();
      }
      expect(run.outcome, isNot(Outcome.escaped), reason: code);
    }
  });

  test('The original Icefall returns the exposed corner of drifting ice to the pool', () {
    final run = Attempt.diagnostic(longIcefall, marks('GLd AMu'));
    final (energy, mass) = totals(run);
    // The second thaw straddles the burnt rush at tick 8928.
    while (run.step < 9000 && run.outcome == null) {
      run.advance();
      if (run.step % HeatEngine.beat != 0) continue;
      final (e, m) = totals(run);
      expect(e, closeTo(energy, 1e-7), reason: 'tick ${run.step}');
      expect(m, closeTo(mass, 1e-7), reason: 'tick ${run.step}');
    }
    expect(run.step, 9000);
  });

  for (final entry in routes.entries) {
    final level = entry.key;
    final (first, second, miss) = entry.value;
    test(
      '${level.number} · ${level.title} balances the escapes and rejects a near miss',
      () {
        for (final strip in [
          first,
          second,
          if (level == Level.icefall) lower,
          if (level == Level.afterglow) circuit,
          if (level == Level.lastCrossing) fullLoad,
        ]) {
          replay(level, strip, Outcome.escaped);
        }
        replay(level, miss, Outcome.stalled);
        replay(level, '', Outcome.stalled);
      },
    );
    test(
      '${level.number} · no single glyph escapes within the forecast window',
      () {
        for (final mark in singleGlyphs()) {
          final a = Attempt(level, [mark]);
          while (a.outcome == null && a.step < forecastSteps) {
            a.advance();
          }
          expect(a.outcome, isNot(Outcome.escaped), reason: mark.label);
        }
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }

  test('81 · the first drip enters water and ice closes its feed', () {
    final run = Attempt(Level.firstDrops, marks(routes[Level.firstDrops]!.$1));
    final stone = run.art.keys.singleWhere(
      (b) => run.art[b] == Appearance.dripstone,
    );
    expect(stone.boundWater, .75);
    final water = run.waters.singleWhere((b) => b.column == 2 && b.row == 2);
    expect(water.sea, isTrue);
    expect(water.liquidDepth, 1);
    while (run.step < HeatEngine.beat && run.outcome == null) {
      run.advance();
    }
    expect(stone.boundWater, .75 - 1 / 16);
    final frozen = Attempt(Level.firstDrops, marks('GLx AM'));
    while (frozen.step < 24 && frozen.outcome == null) {
      frozen.advance();
    }
    final bed = frozen.art.keys.singleWhere(
      (b) => b.initialColumn == 2 && b.initialRow == 2,
    );
    expect(bed.iceDepth, greaterThan(0));
    expect(
      frozen.art.keys
          .singleWhere((b) => frozen.art[b] == Appearance.dripstone)
          .boundWater,
      // The ice stops a second drop. Conducted heat can still dry a
      // fraction of a water quantum from the remaining pore water.
      closeTo(.75 - 1 / 16, 1 / Body.waterLatent),
    );
  });

  test('The Long Burn blocks the Salt Wheel circuit', () {
    replay(Level.longBurn, 'AM PHx Jz PHr', Outcome.stalled);
  });

  test('92 · a bond speeds the charcoal crossing', () {
    final slow = replay(
      Level.longBurn,
      routes[Level.longBurn]!.$1,
      Outcome.escaped,
    );
    final fast = replay(
      Level.longBurn,
      routes[Level.longBurn]!.$2,
      Outcome.escaped,
    );
    // Some heat can flow back to a touching well before ignition.
    Body fuel(Attempt run, Appearance type) =>
        run.art.keys.singleWhere((b) => run.art[b] == type);
    final coal = fuel(slow, Appearance.charcoal);
    final resin = fuel(fast, Appearance.resin);
    final start = Attempt(Level.longBurn);
    expect(fuel(start, Appearance.charcoal).heatLimit, 4 * quanta);
    expect(fuel(start, Appearance.resin).heatLimit, 8 * quanta);
    expect(coal.reacted, 48);
    expect(resin.reacted, 32);
    expect(slow.given, lessThan(fast.given));
    expect(slow.boundCost, greaterThan(0));
    expect(slow.step, lessThan(fast.step));
    expect(slow.escapedThrough!.dx, -1);
    expect(fast.escapedThrough!.dx, 1);
  });

  test(
    '99 · the sponge sinks and the bond opens a route through the joint',
    () {
      final a = Attempt(Level.afterglow, marks(circuit));
      final sponges = a.art.keys
          .where((b) => a.art[b] == Appearance.sponge)
          .toList();
      expect(sponges, hasLength(2));
      final ice = a.art.keys.singleWhere(
        (b) => b.initialColumn == 8 && b.initialRow == 5,
      );
      final trail = <(int, int)>[];
      expect(ice.detached, isFalse);
      while (a.outcome == null && a.step < 40 * HeatEngine.hz) {
        a.advance();
        final cell = (a.x.floor(), a.y.floor());
        if (trail.lastOrNull == cell) continue;
        trail.add(cell);
        if (cell == (9, 1)) {
          expect(
            a.art.keys
                .where((b) => a.art[b] == Appearance.mortar)
                .map((b) => b.binderUnits),
            everyElement(0),
          );
          expect(ice.detached, isTrue);
        }
      }
      expect(a.mouth, Mouth.right);
      expect(ice.row, lessThan(ice.initialRow));
      for (final sponge in sponges) {
        expect(sponge.row, greaterThan(sponge.initialRow));
      }
      expect(trail, containsAllInOrder([(1, 5), (2, 1), (9, 1)]));
      expect(a.boundCost, quanta);
      expect(a.score(null)!.record.mastery, isTrue);
      final direct = replay(Level.afterglow, 'GLz AMr', Outcome.escaped);
      expect(direct.boundCost, 0);
      expect(direct.mouth, Mouth.right);
      expect(direct.score(null)!.record.count, 2);
    },
  );

  test('100 · the resin route carries water through the washed joint', () {
    final a = replay(
      Level.lastCrossing,
      routes[Level.lastCrossing]!.$2,
      Outcome.escaped,
    );
    final joint = a.art.keys.singleWhere((b) => a.art[b] == Appearance.mortar);
    final resin = a.art.keys.singleWhere((b) => a.art[b] == Appearance.resin);
    expect(a.mouth, Mouth.bottom);
    expect(joint.binderUnits, 0);
    expect(resin.reacted, 32);
    expect(a.cargo?.mass, HeatEngine.payloadLimit);
    expect(a.score(null)!.record.discovery, isTrue);
    final withoutTransfer = replay(
      Level.lastCrossing,
      'GLq AF AM',
      Outcome.escaped,
    );
    expect(withoutTransfer.mouth, Mouth.bottom);
    expect(withoutTransfer.given, greaterThan(a.given));
    expect(withoutTransfer.score(null)!.record.discovery, isFalse);
  });

  test('100 · only the charcoal crossing earns Mastery with a full load', () {
    for (final code in [fullLoad, 'AMz GLu AM Cd']) {
      final a = replay(Level.lastCrossing, code, Outcome.escaped);
      final coal = a.art.keys.singleWhere(
        (b) => a.art[b] == Appearance.charcoal,
      );
      expect(a.mouth, Mouth.left);
      expect(coal.reacted, code == fullLoad ? 48 : 0);
      expect(a.reserve, greaterThan(0));
      expect(a.cargo?.mass, HeatEngine.payloadLimit);
      expect(a.score(null)!.record.mastery, code == fullLoad);
    }
  });
}
