import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import 'gale_routes.dart';
import 'lodestone_routes.dart';

Attempt play(Level room, String code) {
  final a = Attempt(room, airStrip(code));
  while (a.outcome == null && a.step < forecastSteps) {
    a.advance();
  }
  return a;
}

void main() {
  test('Lodestone has five pages and 56 stars', () {
    expect(lodestoneRoutes.keys, orderedEquals(Level.campaign.skip(200)));
    expect(lodestoneRoutes.keys.fold(0, (n, l) => n + l.starCount), 56);
  });
  test('a full relay runs for six seconds and a winding for three', () {
    final field = Attempt(Level.graft).magnet!;
    final relay = field.relays.values.single..units = quanta;
    final winding = field.tanks.values.singleWhere((t) => t.enabled)
      ..units = quanta;
    for (var tick = 1; tick <= 6 * HeatEngine.hz; tick++) {
      field.flow();
      expect(relay.units, quanta - tick * 5 ~/ 2);
      expect(winding.units, (quanta - tick * 5).clamp(0, quanta));
      expect(field.exhausted + relay.units + winding.units, 2 * quanta);
    }
  });

  test('earlier strips miss the new drain or induction step', () {
    for (final (room, code) in [
      (Level.featherweight, 'Gz'),
      (Level.ironBallast, 'Gc'),
      (Level.acrossTheSeam, 'Tz'),
      (Level.wedge, 'Au Gc Ad'),
      (Level.overhead, 'Tc'),
      (Level.twinGalleries, 'Tz'),
      (Level.heartwood, 'Gu'),
      (Level.fullShell, 'Tz'),
      (Level.borrowedLift, 'Tx'),
      (Level.crownFork, 'Tz'),
      (Level.fallingStar, 'Gz'),
      (Level.fallingStar, 'Gc'),
      (Level.blindShaft, 'Ar Gz Gc'),
      (Level.secondPass, 'Gc PAr'),
      (Level.acrossThePool, 'PAl Tx'),
      (Level.clearWater, 'Ar Gz'),
      (Level.clearWater, 'PHx'),
      (Level.clearWater, 'PWl'),
    ]) {
      expect(
        play(room, code).outcome,
        isNot(Outcome.escaped),
        reason: '${room.title} accepted $code',
      );
    }
  });

  for (final room in lodestoneRoutes.keys) {
    test('${room.title} requires a strip and all its exits are reachable', () {
      expect(play(room, '').outcome, Outcome.stalled);
      final exits = <Outlet>{};
      for (final code in lodestoneRoutes[room]!) {
        final a = play(room, code);
        expect(a.outcome, Outcome.escaped, reason: code);
        expect(a.remaining, inInclusiveRange(1, a.capacity * quanta));
        exits.add(a.escapedThrough!);
      }
      expect(exits, unorderedEquals(room.outlets));
    });
  }
  for (final room in [Level.runout, Level.rootLoop, Level.oldFooting]) {
    test('${room.title} offers a circuit and a direct escape', () {
      final routes = lodestoneRoutes[room]!;
      for (final code in routes) {
        final loop = code == routes.last;
        final run = Attempt(room, airStrip(code));
        final path = <(int, int)>[];
        while (run.outcome == null && run.step < forecastSteps) {
          final cell = (run.x.floor(), run.y.floor());
          if (path.isEmpty || path.last != cell) path.add(cell);
          run.advance();
        }
        expect(run.outcome, Outcome.escaped, reason: code);
        final start = room == Level.rootLoop ? 5 : 4;
        final side = room == Level.oldFooting ? 3 : start + 1;
        final circuit = [
          (start, 4),
          (side, 4),
          (side, 3),
          (start, 3),
          (start, 4),
        ];
        final match = containsAllInOrder(circuit);
        expect(path, loop ? match : isNot(match), reason: code);
        if (room != Level.runout) {
          final upperBank = run.magnet!.tanks[(side, 2)]!;
          expect(upperBank.units, loop ? lessThan(quanta) : equals(quanta));
        }
      }
    });
  }
  // Disable just the second device. The original route must still work.
  for (final (room, x, y) in [
    (Level.wedge, 2, 5),
    (Level.heartwood, 2, 5),
    (Level.fullShell, 5, 5),
    (Level.blindShaft, 4, 9),
    (Level.longSlide, 2, 5),
    (Level.heavyRain, 4, 11),
    (Level.longWayUp, 2, 5),
    (Level.clearWater, 5, 3),
    (Level.floodLine, 4, 5),
    (Level.lastPin, 8, 9),
    (Level.underpass, 2, 3),
  ]) {
    test('${room.title} has an independent way to power the crossing', () {
      final grid = room.grid.toList();
      grid[y] = grid[y].replaceRange(x, x + 1, '#');
      final disabled = RoomPlan(room, grid);
      final paths = lodestoneRoutes[room]!;
      for (final code in [paths.first, paths.last]) {
        final a = Attempt(disabled, airStrip(code));
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        expect(a.outcome == Outcome.escaped, code == paths.first, reason: code);
      }
    });
  }

  test('one wide pulse launches two separate magnets', () {
    final a = Attempt(Level.throughStone, airStrip('Gc'));
    for (int i = 0; i < HeatEngine.beat * 2; i++) {
      a.advance();
    }
    expect(a.bodies.where((b) => b.rising), hasLength(2));
    expect(
      a.remaining -
          a.recovered +
          a.boundCost +
          a.magnet!.exhausted +
          a.magnet!.tanks.values.fold<int>(0, (n, t) => n + t.units),
      a.initialReserve,
    );
  });
  test('water blocks induction until the slider is drained', () {
    final wet = play(Level.graft, 'Tz');
    expect(wet.magnet!.induced, isFalse);
    expect(wet.outcome, Outcome.stalled);
    expect(play(Level.graft, 'Tz Cl').magnet!.induced, isTrue);
  });
  test('the downstroke waits for the return, then brakes once', () {
    final a = Attempt(
      Level.backstroke,
      airStrip(lodestoneRoutes[Level.backstroke]!.single),
    );
    final field = a.magnet!;
    final b = a.bodies.firstWhere((b) => b.initialColumn == 3);
    var passed = false;
    while (a.outcome == null && a.step < forecastSteps && !field.induced) {
      a.advance();
      if (b.rising && b.top < 3) {
        passed = true;
        expect(field.induced, isFalse);
      }
    }
    expect(passed, isTrue);
    expect(field.fired, hasLength(1));
    expect(b.rising, isFalse);
    expect(field.relays[(6, 5)]!.active, isTrue);
  });
  test('The Bell Rope separates the compact route from both full returns', () {
    const room = Level.bellRope;
    for (final (code, expected) in [
      ('Cl D Ax Cx Pr Gz', [true, false, false]),
      ('Cl Tz D Ac Cd PAr Gz 2', [false, true, false]),
      ('Cl Tz D Ac Cx PAr Gz 2', [false, false, true]),
      ('Cl Tz D Ac Cx Pr Gz', [false, true, false]),
      ('Cl Tz D Ad Cx Pr Gz', [false, false, false]),
    ]) {
      final run = play(room, code);
      expect(run.magnet!.fired, unorderedEquals([(7, 2), (5, 9)]));
      final score = run.score(null)!.record;
      expect(
        [score.ingenuity, score.discovery, score.mastery],
        expected,
        reason: code,
      );
    }
  });

  test('Gale and Lodestone finales require different strips', () {
    for (final (wind, field) in [
      (Level.stormLadder, Level.bellRope),
      (Level.theLastGale, Level.lastAnchor),
    ]) {
      for (final code in galeRoutes[wind]!) {
        expect(play(field, code).outcome, isNot(Outcome.escaped), reason: code);
      }
      for (final code in lodestoneRoutes[field]!) {
        expect(play(wind, code).outcome, isNot(Outcome.escaped), reason: code);
      }
    }
  });

  test('The Last Anchor keeps braking separate from a compact exit', () {
    const room = Level.lastAnchor;
    final left = play(room, 'Gz Pl Cr Au Gc').score(null)!.record;
    expect(left.ingenuity && left.discovery, isTrue);
    expect(left.mastery, isFalse);
    expect(play(room, 'PAr Cl Gc JHz Gz Cd D').outcome, isNot(Outcome.escaped));
    final right = play(room, 'PAr Cl Gc JHz Gz Cd 3 D').score(null)!.record;
    expect(right.mastery, isTrue);
    expect(right.ingenuity || right.discovery, isFalse);
  });

  for (final level in [Level.bellRope, Level.lastAnchor]) {
    test('${level.title} Mastery depends on every glyph', () {
      final code = lodestoneRoutes[level]!.firstWhere(
        (s) => play(level, s).score(null)!.record.mastery,
      );
      final words = code.split(' ');
      expect(words, hasLength(8));
      for (var i = 0; i < words.length; i++) {
        final shorter = (words.toList()..removeAt(i)).join(' ');
        final run = play(level, shorter);
        expect(run.score(null)?.record.mastery, isNot(true), reason: shorter);
      }
    });
  }
}
