import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/inspection_data.dart';

import 'deepworks_test.dart' show marks;
import 'spark_test.dart' show replay;
import 'star_programs.dart' show sparkRoutes;

void main() {
  final rooms = Level.campaign.where((l) => l.exchange);
  test('the Exchange spans early practice through the finale', () {
    expect(rooms, hasLength(10));
    expect(rooms.first, Level.twinVaults);
    expect(rooms.last, Level.theExchange);
  });
  for (final room in rooms) {
    test(
      '${room.title} requires a program and opens every shutter without loss',
      () {
        final idle = Attempt(room);
        while (idle.outcome == null && idle.step < forecastSteps) {
          idle.advance();
        }
        expect(idle.outcome, isNot(Outcome.escaped));
        final a = replay(room, marks(sparkRoutes[room]!));
        expect(a.outcome, Outcome.escaped);
        expect(a.circuit!.lost, 0);
        expect(a.circuit!.spent, a.circuit!.coils.length);
      },
    );
  }
  test(
    'Nearby chooses the closest matching store, breaking ties clockwise',
    () {
      for (final (x, expected) in [
        (4.25, (3, 6)),
        (4.5, (5, 6)),
        (4.75, (5, 6)),
      ]) {
        final a = Attempt(Level.twinVaults)..x = x;
        final c = a.circuit!;
        c.exchange(
          const Rule(Property.charged, Spell.nearby, action: HeatAction.take),
        );
        expect(c.charged, isEmpty);
        c.exchange(const Rule(Property.chargeable, Spell.nearby));
        expect(c.charged.single, expected);
        expect(c.charge, 0);
      }
    },
  );
  test('the oil layer keeps two eighths out of the mixed water', () {
    final a = Attempt(Level.oilSlick);
    final c = a.circuit!;
    final cap = c.pads[(7, 2)]!;
    final tank = c.pads[(7, 0)]!;
    final salt = tank.soluteUnits;
    c.flow();
    expect(cap.conducts, isFalse);
    c.flow();
    expect(cap.saturation, .25);
    expect(cap.conducts, isTrue);
    for (var i = 0; i < 8; i++) {
      c.flow();
    }
    expect(cap.waterUnits, 6 * ReefPad.drip);
    expect(tank.waterUnits, 4 * ReefPad.drip);
    expect(cap.soluteUnits + tank.soluteUnits, salt);
    expect(inspectItem(a, (7, 2)).metrics['Oil'], '2/8 (separate)');
    expect(replay(Level.oilSlick, marks('3 2 Qd')).circuit!.lost, 1);
  });
  test('the high and low seats never bridge simultaneously', () {
    for (final (room, x, y, beat, up) in [
      (Level.highBell, 6, 3, 5, true),
      (Level.ballastBell, 5, 4, 4, false),
      (Level.saltPin, 6, 3, 3, false),
    ]) {
      final c = Attempt(room).circuit!;
      for (var i = 0; i <= 8; i++) {
        final raised = i >= beat ? up : !up;
        expect(c.conducts((x, y - 1)), raised);
        expect(c.conducts((x, y)), !raised);
        c.flow();
      }
    }
    expect(replay(Level.ballastBell, marks('2 Qe')).circuit!.lost, 1);
  });
  test('saturated water leaves the stop intact, fresh water and brine conserve salt', () {
    for (final (feed, beats) in [
      (SparkMaterial.rinse, 3),
      (SparkMaterial.feed, 6),
    ]) {
      final tank = ReefPad(feed);
      final stop = ReefPad(SparkMaterial.stop);
      final total = stop.soluteUnits + stop.stopUnits + tank.soluteUnits;
      for (var i = 0; i < beats; i++) {
        expect(stop.raised, isTrue);
        tank.send(stop);
        expect(stop.soluteUnits + stop.stopUnits + tank.soluteUnits, total);
      }
      expect(stop.conducts, isTrue);
    }
    final saturated = ReefPad(SparkMaterial.stop);
    final other = ReefPad(SparkMaterial.stop);
    saturated.send(other);
    expect(other.stopUnits, 3 * ReefPad.drip);
  });
  test(
    'one-way contacts constrain both entry and departure, including inspection',
    () {
      final c = Attempt(Level.turnstile).circuit!;
      final network = c.contacts;
      expect(network.component((5, 6)), containsAll([(3, 6), (7, 6)]));
      expect(network.component((3, 6)), isNot(contains((5, 6))));
      expect(network.touches((7, 6), (6, 6)), isFalse);
      expect(network.touches((4, 6), (5, 6)), isFalse);
      expect(
        replay(Level.twinVaults, marks('Wz Qz')).outcome,
        isNot(Outcome.escaped),
      );
    },
  );
  test(
    'Ebb Return refills the left store after disconnection on both paths',
    () {
      for (final code in [
        sparkRoutes[Level.ebbReturn]!,
        'Pl 2 Qz PHl PHe PHx',
      ]) {
        final a = Attempt(Level.ebbReturn, marks(code));
        final c = a.circuit!;
        final far = c.stores.singleWhere((cell) => cell != c.capacitor);
        expect(c.contacts.component(c.capacitor), contains(far));
        var refilled = false;
        var launched = false;
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          if (a.step % HeatEngine.beat != 0) continue;
          if (a.step == HeatEngine.beat) {
            expect(a.taken > 0, code == sparkRoutes[Level.ebbReturn]);
          }
          for (final hit in a.interactions.entries) {
            if (hit.key.action == HeatAction.give &&
                (hit.value.$1.floor(), hit.value.$2.floor()) == far) {
              expect(c.contacts.component(c.capacitor), isNot(contains(far)));
              refilled = true;
            }
          }
          if (c.pulse.firstOrNull == far) {
            expect(c.contacts.component(c.capacitor), isNot(contains(far)));
            launched = true;
          }
        }
        expect(launched, isTrue);
        expect(refilled, isTrue);
        expect(a.outcome, Outcome.escaped);
      }
    },
  );

  test(
    'Cut Loose disconnects the braid while the first pulse still travels',
    () {
      final a = Attempt(Level.cutLoose, marks(sparkRoutes[Level.cutLoose]!));
      while (a.cargo == null && a.step < forecastSteps && a.outcome == null) {
        a.advance();
      }
      final c = a.circuit!;
      expect(c.conducts((3, 5)), isFalse);
      expect(c.pulse.last, (1, 4));
      expect(c.spent, 0);
    },
  );
  test(
    'Last Spark crosses the heated strip before fusing the other branch',
    () {
      final a = Attempt(Level.lastSpark, marks(sparkRoutes[Level.lastSpark]!));
      final c = a.circuit!;
      var crossed = false;
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
        if (c.pulse.firstOrNull == (5, 8)) {
          expect(c.spent, 1);
          expect(c.conducts((5, 6)), isFalse);
          crossed = true;
        }
      }
      expect(crossed, isTrue);
      expect(c.desert!.fused, hasLength(1));
      expect(a.outcome, Outcome.escaped);
    },
  );
  test('Last Spark closes the reed on the late Rain Fork refill', () {
    for (final code in [
      'Pl 3 1 Cr Qx',
      'Pl 3 1 Cx Qx',
      'Pr 3 Cl Qx',
      'D Pr 3 Cl Qx',
      'Pr 1 2 PHx PHx Cl Qx LHq',
      'PHx Lr Pr 3 Cl Qx D Lr',
    ]) {
      final a = replay(Level.lastSpark, marks(code));
      expect(a.outcome, isNot(Outcome.escaped), reason: code);
    }
  });
  test('the split dries out before either late refill', () {
    for (final code in ['Qc 3 3 Qz 3', 'Wz 3 3 Qz 1 Wz Qc']) {
      final a = Attempt(Level.theExchange, marks(code));
      final c = a.circuit!;
      expect(c.conducts((1, 4)), isTrue);
      while (a.outcome == null && a.step < playStepLimit) {
        a.advance();
      }
      expect(c.conducts((1, 4)), isFalse);
      expect(c.coils[(0, 4)]!.solid, isTrue, reason: code);
      expect(a.outcome, isNot(Outcome.escaped), reason: code);
    }
  });
  test('the split supports a fast crossing and a later washed joint', () {
    for (final (code, fast) in [
      (sparkRoutes[Level.theExchange]!, true),
      ('Wz 3 3 Qz Qc 3', false),
    ]) {
      final a = Attempt(Level.theExchange, marks(code));
      final c = a.circuit!;
      final crossed = <(int, int)>{};
      final writes = <(int, int), bool>{};
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
        if (a.step % HeatEngine.beat != 0) continue;
        if (c.pulse.isNotEmpty) crossed.add(c.pulse.first);
        for (final entry in a.interactions.entries) {
          if (entry.key.action == HeatAction.give) {
            writes[(entry.value.$1.floor(), entry.value.$2.floor())] = c
                .conducts((5, 7));
          }
        }
      }
      expect(a.outcome, Outcome.escaped);
      expect(writes[(6, 6)], fast);
      expect(writes[(4, 6)], isFalse);
      expect(crossed.contains((7, 7)), !fast);
      expect(crossed.contains((7, 6)), fast);
    }
  });
}
