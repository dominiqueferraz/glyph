// bin/test --no-pub -r expanded --dart-define=COMPARE=true tool/room_phases.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/deepworks_test.dart' show marks;
import '../test/gale_routes.dart' show airStrip;
import '../test/room_support.dart';
import 'glyph_choices.dart' show choices, key;
import 'solution_variety.dart' show earlierStrips, eligible, orders, Strip;

typedef Proposal = ({
  Level profile,
  List<String> grid,
  Map<String, List<String>> routes,
});
final proposals = <Proposal>[
  (
    profile: Level.narrowLanding,
    grid: Level.narrowLanding.grid,
    routes: {
      'C M B D': ['M', 'B'],
      'Cr Mr Bu D Cl': ['Mr', 'Bu'],
    },
  ),
  (
    profile: Level.doubleWash,
    grid: Level.doubleWash.grid,
    routes: {
      // Cooling continues into the return passage. Only the scoop and thaw are disjoint.
      'Cl GLr AM': ['Cl', 'AM'],
    },
  ),
  (
    profile: Level.seaFan,
    grid: Level.seaFan.grid,
    routes: {
      'Wz Qc Pr': ['Wz', 'Qc', 'Pr'],
    },
  ),
  (
    profile: Level.fullChorus,
    grid: Level.fullChorus.grid,
    routes: {
      'Cl Gz Cd D': ['Cl', 'Cd'],
      'Cr Gc Cu D': ['Cr', 'Cu'],
    },
  ),
  (
    profile: Level.sandLift,
    grid: Level.sandLift.grid,
    routes: {
      'Cr Gc D Cd': ['Cd'],
    },
  ),
  (
    profile: Level.highShelf,
    grid: Level.highShelf.grid,
    routes: {
      'Cd Gz Pl Cu D': ['Pl'],
    },
  ),
  (
    profile: Level.twoWaysHome,
    grid: Level.twoWaysHome.grid,
    routes: {
      'Cl Gz Cu D': ['Cl', 'Cu'],
      'Gc Cd D Cl Gz': ['Cd', 'Cl'],
    },
  ),
];

// Index by slot so different reaches of the same operation stay distinct.
// An attempted cast without a target does not count as a use.
class Trace {
  final beats = <int, List<int>>{};

  void sample(Attempt run) {
    if (run.step % HeatEngine.beat != 0) return;
    final used = {
      for (final cast in run.casts)
        if (cast.amount != 0) cast.rule,
      ...run.interactions.keys,
    };
    for (final rule in used) {
      final slot = run.program.indexWhere((r) => identical(r, rule));
      (beats[slot] ??= []).add(run.step ~/ HeatEngine.beat);
    }
  }

  // Only the slots named in the sequence must have disjoint windows.
  // Shared support slots (for instance Drop) may run in multiple chambers.
  void checkPhases(List<String> codes, List<String> sequence) {
    expect(codes.toSet(), hasLength(codes.length));
    expect(beats.keys, unorderedEquals(List.generate(codes.length, (i) => i)));
    var previous = 0;
    for (final code in sequence) {
      final uses = beats[codes.indexOf(code)]!;
      expect(uses.first, greaterThan(previous), reason: report(codes));
      previous = uses.last;
    }
  }

  String report(List<String> codes) => [
    for (final (i, code) in codes.indexed)
      '$code=${beats[i]?.first}-${beats[i]?.last} (${beats[i]?.length})',
  ].join(' ');
}

Attempt play(RoomPlan room, Strip strip, [Trace? trace]) {
  final run = Attempt.diagnostic(room, strip);
  while (run.outcome == null && run.step < forecastSteps) {
    run.advance();
    trace?.sample(run);
  }
  return run;
}

// Try all shorter selections of the reference glyphs in any order.
Iterable<Strip> shorterOrders(Strip strip) sync* {
  final full = (1 << strip.length) - 1;
  for (int mask = 1; mask < full; mask++) {
    yield* orders([
      for (final (i, g) in strip.indexed)
        if ((mask & (1 << i)) != 0) g,
    ]);
  }
}

void compare(
  RoomPlan room,
  String name,
  Iterable<Strip> pool, {
  Set<String> expectedWins = const {},
}) {
  var tried = 0, open = 0;
  final wins = <String>{};
  for (final strip in pool) {
    if (!eligible(room.profile, strip)) continue;
    tried++;
    final result = play(room, strip);
    while (result.outcome == null && result.step < 1800 * HeatEngine.hz) {
      result.advance();
    }
    if (result.outcome == null) {
      open++;
      stdout.writeln('OPEN ${room.profile.title} $name ${key(strip)}');
    }
    if (result.outcome == Outcome.escaped) {
      wins.add(key(strip));
      stdout.writeln('BYPASS ${room.profile.title} $name ${key(strip)}');
    }
  }
  stdout.writeln(
    'SCREEN ${room.profile.title} $name ${wins.length}/$tried open=$open',
  );
  expect(open, 0, reason: name);
  expect(wins, unorderedEquals(expectedWins), reason: name);
}

void main() {
  for (final p in proposals) {
    final level = p.profile;
    final room = RoomPlan(level, p.grid);
    Strip parse(String code) =>
        level.form.usesStores ? airStrip(code) : marks(code);
    test(level.title, () {
      checkRoomSupport(room);
      final exits = <Outlet>{};
      expect(play(room, []).outcome, isNot(anyOf(isNull, Outcome.escaped)));
      for (final code in p.routes.keys) {
        final strip = parse(code);
        expect(eligible(level, strip), isTrue, reason: code);
        final codes = code.split(' ');
        final phases = p.routes[code]!;
        final trace = Trace();
        final run = play(room, strip, trace);
        expect(run.outcome, Outcome.escaped, reason: code);
        if (run.escapedThrough case final exit?) exits.add(exit);
        stdout.writeln(
          'TRACE $code ${trace.report(codes)} total=${run.step ~/ HeatEngine.beat}',
        );
        trace.checkPhases(codes, phases);
        for (var i = 0; i < strip.length; i++) {
          final cut = [...strip]..removeAt(i);
          expect(
            play(room, cut).outcome,
            isNot(anyOf(isNull, Outcome.escaped)),
            reason: key(cut),
          );
        }
        if (const bool.fromEnvironment('COMPARE')) {
          var tried = 0, same = 0, other = 0, open = 0;
          for (final order in orders(strip)) {
            tried++;
            final replay = Trace();
            final result = play(room, order, replay);
            replay.checkPhases([
              for (final mark in order) codes[strip.indexOf(mark)],
            ], phases);
            if (result.outcome == null) open++;
            if (result.outcome != Outcome.escaped) continue;
            if (result.escapedThrough == run.escapedThrough) {
              same++;
            } else {
              other++;
            }
          }
          expect(same, tried, reason: code);
          stdout.writeln('ORDERS $code $same/$tried other=$other open=$open');
        }
      }
      expect(exits, gridOutlets(p.grid).toSet());
    }, timeout: const Timeout(Duration(minutes: 5)));
    if (const bool.fromEnvironment('COMPARE')) {
      test('Screen ${level.title}', () {
        compare(room, 'earlier', earlierStrips(level).values);
        compare(room, 'single', choices(level).map((g) => [g]));
        if (level == Level.seaFan) {
          final glyphs = choices(level).toList();
          compare(
            room,
            'pair',
            glyphs.expand((a) => glyphs.map((b) => [a, b])),
          );
        }
        for (final code in p.routes.keys) {
          final strip = parse(code);
          compare(room, 'subsets of $code', shorterOrders(strip));
        }
      }, timeout: const Timeout(Duration(minutes: 5)));
    }
  }
}
