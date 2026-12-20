import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../tool/glyph_choices.dart' show choices;
import 'deepworks_test.dart' show marks;
import 'star_programs.dart' show sparkRoutes;

void main() {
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
  test('Buried Copper requires more than one glyph', () {
    for (final glyph in choices(Level.buriedLine)) {
      final run = Attempt(Level.buriedLine, [glyph]);
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, isNot(Outcome.escaped), reason: glyph.label);
    }
  });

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
    (Level.shelter, 'Pl'),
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
