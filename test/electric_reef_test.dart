import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'deepworks_test.dart' show marks;
import 'spark_test.dart' show replay;
import 'star_programs.dart' show sparkRoutes;

void main() {
  final rooms = Level.campaign.where((level) => level.reef);
  test('the Reef teaches flooded contacts before timed drainage', () {
    expect(rooms, hasLength(10));
    expect(Level.twinPools.number, lessThan(Level.ebbLine.number));
  });
  for (final level in rooms) {
    test('${level.title} needs a program and spends one pulse per shutter', () {
      final idle = Attempt(level, []);
      while (idle.outcome == null && idle.step < forecastSteps) {
        idle.advance();
      }
      expect(idle.outcome, isNot(Outcome.escaped));
      final run = replay(level, marks(sparkRoutes[level]!));
      expect(run.outcome, Outcome.escaped);
      expect(run.circuit!.lost, 0);
      expect(run.circuit!.spent, run.circuit!.coils.length);
    });
  }
  test('Slack Water loses a premature pulse', () {
    expect(replay(Level.slackWater, marks('Wx 3 Qx')).outcome, Outcome.stalled);
    expect(replay(Level.slackWater, marks('Pr 1 Wx Qc')).taken, greaterThan(0));
  });
  test('Backwash returns with brine and the near branch disconnected', () {
    final a = Attempt(Level.backwash, marks('Cd Pl 2 PHd Pr Qx'));
    final c = a.circuit!;
    final visits = <(int, int)>[];
    while (a.outcome == null && a.step < forecastSteps) {
      a.advance();
      final cell = (a.x.floor(), a.y.floor());
      if (visits.lastOrNull != cell) visits.add(cell);
      if (visits.length == 3) {
        expect(a.cargo?.volume, .25);
        expect(c.contacts.contains((3, 6)), isFalse);
      }
    }
    expect(visits.take(3), [(4, 5), (3, 5), (4, 5)]);
    expect(a.outcome, Outcome.escaped);
    expect(c.lost, 0);
  });
  test('Two Tides accepts either firing order', () {
    for (final (code, first) in [
      (sparkRoutes[Level.twoTides]!, (0, 4)),
      ('3 Pr Pr Pl 2 Qx', (8, 1)),
    ]) {
      final run = Attempt(Level.twoTides, marks(code));
      final circuit = run.circuit!;
      while (circuit.spent == 0 &&
          run.outcome == null &&
          run.step < forecastSteps) {
        run.advance();
      }
      expect(circuit.coils[first]!.solid, isFalse);
      expect(replay(Level.twoTides, marks(code)).outcome, Outcome.escaped);
    }
  });
  test('fresh and salty braids at the same fill differ at exactly 25%', () {
    final run = Attempt(Level.saltLace);
    final c = run.circuit!;
    final fresh = c.pads[(2, 4)]!;
    expect(fresh.waterUnits, c.pads[(6, 4)]!.waterUnits);
    expect(c.contacts.contains((2, 4)), isFalse);
    expect(c.contacts.contains((6, 4)), isTrue);
    fresh.soluteUnits = fresh.waterUnits ~/ 4 - 1;
    expect(c.contacts.contains((2, 4)), isFalse);
    fresh.soluteUnits++;
    expect(c.contacts.contains((2, 4)), isTrue);
    fresh.waterUnits--;
    expect(c.contacts.contains((2, 4)), isFalse);
  });
  test('drainage, wicking and scoops conserve water and salt every beat', () {
    for (final level in rooms) {
      final a = Attempt(level, marks(sparkRoutes[level]!));
      final c = a.circuit!;
      (int, int) inventory() {
        final all = <Solution>[
          ...c.pads.values,
          ...?a.cargo?.loads,
          ...a.released,
        ];
        return (
          all.fold<int>(0, (n, p) => n + p.waterUnits),
          all.fold<int>(0, (n, p) => n + p.soluteUnits),
        );
      }

      final before = inventory();
      expect(before.$1, greaterThan(0));
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
        if (a.step % HeatEngine.beat == 0) {
          expect(inventory(), before, reason: level.title);
        }
      }
      if ([Level.ebbLine, Level.backwash, Level.rainFork].contains(level)) {
        expect(a.cargo!.loads.single.soluteUnits, greaterThan(0));
      }
    }
  });
  test('a second drip turns a fresh braid into an electrical contact', () {
    final c = Attempt(Level.undertowReef).circuit!;
    const cell = (6, 4);
    final braid = c.pads[cell]!;
    expect(braid.saturation, 0);
    expect(c.contacts.contains(cell), isFalse);
    c.flow();
    expect(braid.waterUnits, 3 * ReefPad.drip);
    expect(braid.saturation, closeTo(1 / 6, 1e-9));
    expect(c.contacts.contains(cell), isFalse);
    c.flow();
    expect(braid.saturation, .25);
    expect(c.contacts.contains(cell), isTrue);
    expect(c.contacts.touches(cell, (7, 4)), isTrue);
  });

  test('a wick rises from its tank and a restart restores both', () {
    final c = Attempt(Level.reefCrest).circuit!;
    const cell = (5, 6);
    expect(c.contacts.contains(cell), isFalse);
    c.flow();
    expect(c.contacts.contains(cell), isFalse);
    c.flow();
    expect(c.contacts.contains(cell), isTrue);
    expect(c.pads[(5, 7)]!.waterUnits, 6 * ReefPad.drip);
    final retry = Attempt(Level.reefCrest).circuit!;
    expect(retry.pads[cell]!.waterUnits, 0);
    expect(retry.pads[(5, 7)]!.waterUnits, 8 * ReefPad.drip);
  });

  test('grates pass the first drip, through pads retain one scoop', () {
    final grate = Attempt(Level.seaFan).circuit!..flow();
    expect(grate.pads[(9, 3)]!.waterUnits, 0);
    expect(grate.pads[(9, 4)]!.waterUnits, ReefPad.drip);
    final through = Attempt(Level.twinPools).circuit!
      ..flow()
      ..flow()
      ..flow()
      ..flow();
    expect(through.pads[(2, 1)]!.waterUnits, ReefPad.minimum + ReefPad.drip);
    expect(through.pads[(2, 2)]!.waterUnits, ReefPad.drip);
    expect(through.pads[(6, 2)]!.waterUnits, 0);
    for (var beat = 4; beat < 9; beat++) {
      through.flow();
    }
    expect(through.pads[(2, 1)]!.waterUnits, ReefPad.minimum);
    expect(through.pads[(2, 2)]!.waterUnits, 6 * ReefPad.drip);
  });
  test('drain early and break a pulse, drain behind it and escape', () {
    expect(
      replay(Level.ebbLine, marks('Pr 2 Cl Qx')).outcome,
      isNot(Outcome.escaped),
    );
    expect(replay(Level.ebbLine, marks('Pr 3 Cl Qx')).outcome, Outcome.escaped);
  });
}
