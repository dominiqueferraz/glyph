import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../tool/glyph_choices.dart' show choices;
import 'deepworks_test.dart' show marks;
import 'star_programs.dart' show sparkAlternatives, sparkRoutes;

void main() {
  // Each pair differs at an actual pulse crossing. A timing change on
  // the same wire or an extra cast after opening the gate cannot pass.
  for (final (level, pulse, mainCell, alternateCell) in [
    (Level.buriedLine, 0, (3, 5), (7, 5)),
    (Level.afterthought, 0, (5, 2), (3, 5)),
    (Level.shelter, 0, (2, 3), (7, 3)),
    (Level.turnstile, 0, (3, 4), (7, 4)),
    (Level.highBell, 0, (2, 5), (7, 5)),
    (Level.ballastBell, 1, (5, 4), (2, 5)),
    (Level.lowFlame, 0, (3, 3), (7, 3)),
    (Level.shortBranch, 1, (5, 5), (6, 5)),
    (Level.theRelay, 0, (4, 6), (3, 6)),
    (Level.breakBeforeMake, 0, (6, 5), (2, 5)),
    (Level.passingContact, 1, (6, 5), (7, 5)),
    (Level.slackWater, 0, (6, 5), (2, 2)),
  ]) {
    test('${level.title} has two distinct live circuits', () {
      for (final (code, crossing) in [
        (sparkRoutes[level]!, mainCell),
        (sparkAlternatives[level]!.first, alternateCell),
      ]) {
        final a = Attempt(level, marks(code));
        final c = a.circuit!;
        final cells = <(int, int)>[];
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          if (a.step % HeatEngine.beat == 0 &&
              c.spent == pulse &&
              c.pulse.isNotEmpty) {
            cells.add(c.pulse.first);
          }
        }
        expect(a.outcome, Outcome.escaped, reason: code);
        expect(c.lost, 0);
        expect(c.spent, c.coils.length);
        if (level == Level.theRelay) {
          expect(cells.first, crossing);
        } else {
          expect(cells, contains(crossing));
          expect(
            cells,
            isNot(contains(crossing == mainCell ? alternateCell : mainCell)),
          );
        }
      }
    });
  }

  test('Ballast Bell needs recoil to delay the low refill', () {
    for (final (strip, won) in [('3 3 Qz', false), ('PHu 3 3 Qz', true)]) {
      final a = Attempt(Level.ballastBell, marks(strip));
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
      }
      expect(a.outcome == Outcome.escaped, won, reason: strip);
    }
  });

  // Trace the live pulse. Empty only the supply under study on a second
  // run to distinguish a required link from a choice of parallel paths.
  for (final (level, supply, link) in [
    (Level.seaFan, (7, 1), (7, 3)),
    (Level.seaFan, (9, 2), (9, 4)),
    (Level.returnSpan, (1, 0), (1, 2)),
    (Level.followThrough, (7, 0), (7, 2)),
    (Level.ebbReturn, (7, 0), (7, 1)),
    (Level.slowLane, (1, 2), (1, 4)),
    (Level.crosswind, (1, 0), (1, 2)),
    (Level.quietBeat, (2, 4), (2, 6)),
    (Level.silverSeam, (1, 2), (1, 4)),
    (Level.backwash, (1, 0), (1, 2)),
    (Level.lastSpark, (7, 0), (7, 2)),
    (Level.twoTides, (1, 0), (1, 1)),
    (Level.rainFork, (3, 0), (3, 3)),
    (Level.eyeOfTheStorm, (1, 0), (1, 2)),
    (Level.ebbLine, (6, 0), (6, 1)),
    (Level.slackWater, (7, 0), (7, 1)),
    (Level.theRelay, (1, 0), (1, 1)),
    (Level.theExchange, (1, 2), (1, 4)),
  ]) {
    test(
      '${level.title} uses its changing contact on the reference escape',
      () {
        for (final dry in [false, true]) {
          final a = Attempt(level, marks(sparkRoutes[level]!));
          final c = a.circuit!;
          expect(c.conducts(link), isFalse);
          if (dry) c.pads[supply]!.draw(c.pads[supply]!.waterUnits);
          final crossed = <(int, int)>{};
          while (a.outcome == null && a.step < forecastSteps) {
            a.advance();
            if (a.step % HeatEngine.beat == 0 && c.pulse.isNotEmpty) {
              crossed.add(c.pulse.first);
            }
          }
          expect(crossed.contains(link), !dry);
          final bypass = switch (level) {
            Level.twoTides => (1, 2),
            Level.followThrough => (8, 3),
            _ => null,
          };
          if (bypass != null) expect(crossed.contains(bypass), dry);
          expect(
            a.outcome,
            dry && bypass == null ? isNot(Outcome.escaped) : Outcome.escaped,
          );
        }
      },
    );
  }
  test('Passing Contact sends its later charge across the evaporated tray', () {
    final level = Level.passingContact;
    final a = Attempt(level, marks(sparkRoutes[level]!));
    final c = a.circuit!;
    const tray = (6, 3);
    expect(c.conducts(tray), isFalse);
    var crossed = false;
    while (a.outcome == null && a.step < forecastSteps) {
      a.advance();
      if (c.pulse.firstOrNull == tray) {
        expect(c.spent, 1);
        crossed = true;
      }
    }
    expect(crossed, isTrue);
    expect(a.outcome, Outcome.escaped);
  });

  final rooms = Level.campaign.where((l) => l.spark).toList();
  test(
    'Salt Pin resists repeated Nearby pushes and the split resists a scoop',
    () {
      for (final (l, code) in [
        (Level.saltPin, 'Px'),
        (Level.saltPin, 'Pl 2'),
        (Level.theExchange, 'Cx Qc'),
      ]) {
        final a = Attempt(l, marks(code));
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        expect(a.outcome, isNot(Outcome.escaped), reason: code);
      }
    },
  );
  for (final room in [
    Level.buriedLine,
    Level.afterthought,
    Level.shelter,
    Level.lowFlame,
    Level.shortBranch,
    Level.theRelay,
    Level.breakBeforeMake,
    Level.passingContact,
    Level.slackWater,
    Level.turnstile,
    Level.highBell,
    Level.ballastBell,
    Level.glassHook,
    Level.seaFan,
  ]) {
    test('${room.title} resists single glyph escapes within the forecast', () {
      for (final glyph in [null, ...choices(room)]) {
        final run = Attempt(room, [?glyph]);
        while (run.outcome == null && run.step < forecastSteps) {
          run.advance();
        }
        expect(
          run.outcome,
          isNot(Outcome.escaped),
          reason: glyph?.label ?? 'idle',
        );
      }
    });
  }

  test('Spark timing windows rule out repeated shortcuts', () {
    for (final (room, code) in [
      (Level.emptyShell, 'Pr'),
      (Level.twoTides, 'Pl Pl 3 2 Pr Qx'),
      (Level.ebbReturn, 'PHx Pr Qx'),
    ]) {
      final run = Attempt(room, marks(code));
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, isNot(Outcome.escaped), reason: room.title);
    }
  });

  test('Spark builds across pages with room for shorter puzzles', () {
    expect(rooms, unorderedEquals(sparkRoutes.keys));
    expect(rooms.first, Level.openCircuit);
    expect(rooms.last, Level.theExchange);
    var previous = 0;
    for (var i = 0; i < rooms.length; i += 10) {
      final page = rooms.skip(i).take(10);
      final cost = page.fold<int>(0, (sum, l) => sum + l.complexity);
      expect(cost, greaterThan(previous), reason: page.first.title);
      previous = cost;
    }
    for (var i = 1; i < rooms.length; i++) {
      expect(
        (rooms[i].complexity - rooms[i - 1].complexity).abs(),
        lessThanOrEqualTo(3),
        reason: rooms[i].title,
      );
    }
  });

  test('contacts and materials recur before the combined challenges', () {
    for (final (material, lesson, practice) in [
      (SparkMaterial.pane, Level.steelReturn, Level.buriedLine),
      (SparkMaterial.hollow, Level.buriedLine, Level.shelter),
      (SparkMaterial.waterFilm, Level.firstContact, Level.afterthought),
      (SparkMaterial.sled, Level.falseTwin, Level.twinPools),
      (SparkMaterial.reserve, Level.twinVaults, Level.turnstile),
      (SparkMaterial.sealed, Level.highBell, Level.emptyShell),
      (SparkMaterial.flooded, Level.seaFan, Level.ballastBell),
      (SparkMaterial.grate, Level.seaFan, Level.glassHook),
      (SparkMaterial.braid, Level.saltLace, Level.drawIn),
      (SparkMaterial.wick, Level.reefCrest, Level.crosswind),
      (SparkMaterial.stop, Level.saltPin, Level.lowFlame),
      (SparkMaterial.petrol, Level.lowFlame, Level.shortBranch),
      (SparkMaterial.solder, Level.inTheLee, Level.undertowReef),
      (SparkMaterial.filament, Level.hotWire, Level.returnSpan),
      (SparkMaterial.shoal, Level.ebbReturn, Level.theExchange),
    ]) {
      final seen = rooms.where((l) => l.grid.join().contains(material.tile));
      expect(seen.first, lesson, reason: material.label);
      expect(seen, contains(practice));
      expect(
        practice.number - lesson.number,
        inInclusiveRange(1, 9),
        reason: material.label,
      );
    }
    expect(Level.cutLoose.number, lessThan(Level.backwash.number));
    expect(Level.cutLoose.number, lessThan(Level.ebbLine.number));
  });

  for (final (level, code) in [
    (Level.shelter, 'Pl 2'),
    (Level.reefCrest, '3 1 PEx'),
    (Level.silverSeam, 'Pr 3 1 Pl Qx'),
  ]) {
    test('${level.title} depends on the mass or drag of its contact', () {
      for (final control in [false, true]) {
        final a = Attempt(level, marks(code));
        final c = a.circuit!;
        if (control) {
          if (level == Level.silverSeam) {
            expect(c.fixed[(3, 6)], SparkMaterial.pitchFilm);
            c.fixed[(3, 6)] = SparkMaterial.copper;
          } else {
            final body = c.parts.keys.singleWhere(
              (b) => c.parts[b] == SparkMaterial.hollow,
            );
            body.mass = level.jumperMass!;
          }
        }
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        expect(a.outcome, control ? isNot(Outcome.escaped) : Outcome.escaped);
      }
    });
  }
}
