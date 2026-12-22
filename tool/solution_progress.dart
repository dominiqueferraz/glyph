// bin/flutter test --no-pub -r expanded tool/solution_progress.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/exit_progress.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import '../test/lesson_order.dart';
import '../test/deepworks_test.dart' show marks;
import '../test/gale_routes.dart' show airStrip;
import '../test/room_support.dart';
import 'check_solutions.dart' show readGlyph;
import 'glyph_choices.dart' show key;
import 'solution_changes.dart' show revisedPrograms;
import 'solution_variety.dart' show eligible, Strip;

// These rooms previously had at least one ten-second progress warning.
const redesigned = {
  Level.pendulum,
  Level.thinNeck,
  Level.counterweight,
  Level.elbow,
  Level.conservatory,
  Level.wetFuse,
  Level.pump,
  Level.ballast,
  Level.twoWells,
  Level.crossCurrent,
  Level.tradingPlaces,
  Level.rainShadow,
  Level.shortPool,
  Level.hotCoals,
  Level.cinderLake,
  Level.afterglow,
  Level.roundAgain,
  Level.returnSpan,
  Level.ebbReturn,
  Level.theExchange,
  Level.runout,
  Level.twoWaysHome,
};

// A route removed from the live key must stay blocked here and downstream.
const replaced = {
  Level.twoTides: ['Pl 3 2 Pr Qx', '3 Pr Pr Pl 2 Qx'],
  Level.slackWater: ['Pr 1 Wx Qc', 'Pl Pl 2'],
  Level.eyeOfTheStorm: ['Pl Pl 3 2 Pr Qx', 'Pr 1 Pl Qx', 'Pl Pl LAe 2 Pr Qx'],
  Level.lastSpark: [
    'Pr 3 Cl Qx',
    'Pr 1 2 PHx PHx Cl Qx LHq',
    'D Pr 3 Cl Qx',
    'PHx Lr Pr 3 Cl Qx D Lr',
  ],
  Level.airPocket: ['Al Gc', 'Ax Gc'],
  Level.crossDraft: ['Tc'],
  Level.shortGust: ['Tr Cr', 'Tc Cr'],
  Level.pipeMouth: ['Cr Tc Ad Gc', 'Cr Ax Gc'],
  Level.borrowedBreath: ['Tr Cr D Au Gc', 'Tr Cr Au Gc D', 'Tc Cr D Au Gc'],
  Level.echoChamber: ['Ax Gc Cr', 'Ad Gc Cr'],
};

Map<Level, Map<String, Strip>> solutions() {
  final revised = revisedPrograms();
  final rows = File('docs/solutions.md')
      .readAsLinesSync()
      .where((line) => line.startsWith(RegExp(r'^\| \d')))
      .toList();
  final result = <Level, Map<String, Strip>>{};
  for (final (i, room) in Level.campaign.indexed) {
    final cells = rows[i].split('|');
    if (cells[1].trim() != '${room.numberLabel} ${room.title}') {
      throw FormatException('Wrong room at ${rows[i]}');
    }
    final strips = [
      ...programs[room]!,
      ...revised[room]!,
      for (final line in cells[4].trim().split('<br>'))
        line.split(', ').map((text) => readGlyph(room, text)).toList(),
    ];
    result[room] = {for (final strip in strips) key(strip): strip};
  }
  return result;
}

// The other 18 of the original 33 flagged strips remain in the live sets.
// Keep the retired ones here so replacing a reference cannot hide a slow win.
const retired = {
  Level.pendulum: [
    'Mx Cz 1 D PAr THMx',
    'Mx Cz 1 D PHr THMx',
    'Mx Cz 1 D PHr THMx AHx',
    'Cz Mx PHr D PAl THMx',
  ],
  Level.thinNeck: ['AMx AF'],
  Level.wetFuse: ['THM THM THM GWd Bd'],
  Level.crossCurrent: ['PHz AM'],
  Level.tradingPlaces: ['GLz TLFr'],
  Level.shortPool: ['AF Cd'],
  Level.cinderLake: ['AM Cl'],
  Level.roundAgain: ['PHx Pr Qx', 'Pl Pr Qx PHx Pl PHz'],
  Level.returnSpan: ['Pl Pr Qx PHx Pl PHz'],
  Level.ebbReturn: ['Wz Pl Qz PHx Qc'],
  Level.runout: ['Cr Gc PHr PHx'],
};

(Attempt, int?) replay(Level room, Strip strip) {
  final run = Attempt(room, strip);
  final progress = ExitProgress(run);
  while (run.outcome == null && run.step < playStepLimit) {
    run.advance();
    if (run.outcome == null && run.step % HeatEngine.beat == 0) {
      progress.sample(run);
    }
  }
  return (run, progress.firstWarningStep);
}

void main() {
  final all = solutions();
  test('every reference, revised and printed route keeps making progress', () {
    var total = 0, longest = 0;
    final issues = <String>[];
    for (final room in Level.campaign) {
      var latest = 0;
      for (final entry in all[room]!.entries) {
        final (run, warning) = replay(room, entry.value);
        if (run.outcome != Outcome.escaped || warning != null) {
          issues.add(
            '${room.title} ${entry.key} at ${run.step}, ${run.outcome}, warning $warning',
          );
        }
        if (run.step > latest) latest = run.step;
        total++;
      }
      if (latest > longest) longest = latest;
      stdout.writeln('PACE|${room.number}|${all[room]!.length}|$latest');
    }
    stdout.writeln('$total unique routes, longest $longest steps');
    expect(issues, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 6)));
  test('the split also rejects slow wins after multiple omissions', () {
    const room = Level.theExchange;
    final variants = <String, Strip>{};
    for (final strip in all[room]!.values) {
      for (var mask = 1; mask < (1 << strip.length); mask++) {
        final subset = [
          for (var i = 0; i < strip.length; i++)
            if ((mask >> i).isOdd) strip[i],
        ];
        variants[key(subset)] = subset;
      }
    }
    var escaped = 0;
    for (final entry in variants.entries) {
      final (run, warning) = replay(room, entry.value);
      if (run.outcome != Outcome.escaped) continue;
      expect(warning, isNull, reason: entry.key);
      escaped++;
    }
    stdout.writeln(
      'The Final Split: $escaped escapes from ${variants.length} strips',
    );
  });
  test('retired strips and single omissions never produce a slow win', () {
    var checked = 0, escaped = 0;
    for (final room in redesigned) {
      final variants = <String, Strip>{};
      for (final code in retired[room] ?? const <String>[]) {
        final strip = room.form.usesStores ? airStrip(code) : marks(code);
        variants[key(strip)] = strip;
      }
      for (final strip in all[room]!.values) {
        for (var i = 0; i < strip.length; i++) {
          final shorter = [...strip]..removeAt(i);
          variants[key(shorter)] = shorter;
        }
      }
      for (final entry in variants.entries) {
        final (run, warning) = replay(room, entry.value);
        checked++;
        if (run.outcome != Outcome.escaped) continue;
        escaped++;
        expect(warning, isNull, reason: '${room.title} ${entry.key}');
      }
    }
    stdout.writeln(
      'Checked $checked retired strips and omissions, $escaped escaped',
    );
  }, timeout: const Timeout(Duration(minutes: 6)));
  final protected = {
    ...redesigned,
    Level.breakBeforeMake,
    Level.quietBeat,
    ...replaced.keys,
  };
  for (final room in protected) {
    test('${room.title} rejects reused solutions within the play limit', () {
      checkRoomSupport(room);
      final trials = <String, Strip>{};
      void add(Strip strip) {
        if (eligible(room, strip)) trials[key(strip)] = strip;
      }

      // Check new layouts against the whole form. Also run every new
      // solution backwards in rooms we already finished.
      for (final source in Level.campaign) {
        if (source.form != room.form) continue;
        if (source != room &&
            (source.number < room.number ||
                replaced.containsKey(room) ||
                replaced.containsKey(source))) {
          all[source]!.values.forEach(add);
        }
        if (replaced.containsKey(room)) {
          for (final code in replaced[source] ?? const <String>[]) {
            add(room.form.usesStores ? airStrip(code) : marks(code));
          }
        }
      }
      final wins = <String>[];
      for (final entry in trials.entries) {
        final run = Attempt(room, entry.value);
        while (run.outcome == null && run.step < solutionStepLimit) {
          run.advance();
        }
        if (run.outcome == Outcome.escaped) wins.add(entry.key);
      }
      stdout.writeln('REUSE|${room.number}|${trials.length}|${wins.length}');
      expect(wins, isEmpty, reason: room.title);
    }, timeout: const Timeout(Duration(minutes: 6)));
  }
}
