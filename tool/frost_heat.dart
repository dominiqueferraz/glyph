// bin/test --no-pub -r expanded --dart-define=COMPARE=true tool/frost_heat.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/grid_constructor.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import '../test/deepworks_test.dart' show marks;
import '../test/granite_ledge.dart';
import '../test/room_support.dart';
import 'construct_rooms.dart' show kilnPassage;
import 'glyph_choices.dart' show choices, key;
import 'room_phases.dart' show Trace, play, compare, shorterOrders;
import 'solution_variety.dart' show orders, eligible, Strip;

const profile = Level.borrowedFire;

final kiln = RoomPlan(profile, kilnPassage('<.S.i.iii'), title: 'Kiln stair');
final fork = RoomPlan(profile, kilnPassage('<.S.i.i...>'), title: 'Kiln fork');

const siltFork = Level.twinBells;

Body granite(Attempt run) => run.bodies.singleWhere(
  (b) =>
      b.property == Property.loose && b.initialColumn == 4 && b.initialRow == 3,
);
Body shelf(Attempt run) =>
    run.bodies.singleWhere((b) => b.initialColumn == 4 && b.initialRow == 1);

void main() {
  test('each thermal layout has more ice than fixed rock', () {
    expect(siltFork.grid, kilnPassage('<SSai_i_SS>', inset: true));
    for (final plan in [graniteLedge, kiln, fork, siltFork]) {
      checkRoomSupport(plan);
      final cells = plan.grid.join();
      expect(cells, isNot(contains('L')), reason: plan.title);
      expect(
        'i'.allMatches(cells).length,
        greaterThan('#'.allMatches(cells).length),
      );
    }
  });

  for (final (name, room, code, phases) in [
    ('Granite ledge', graniteLedge, 'THFu GHd AM', ['GHd', 'AM']),
    ('Kiln stair', kiln, 'THFu Cl D', ['THFu', 'Cl']),
    ('Silt fork left', siltFork, 'THFu AFl Cl D', ['THFu', 'AFl', 'Cl']),
    ('Silt fork right', siltFork, 'THFu GHd AMr Cr D', ['THFu', 'AMr', 'Cr']),
    ('Kiln fork left', fork, 'THFu Cl D', ['THFu', 'Cl']),
    ('Kiln fork right', fork, 'THFu GHd AMr', ['GHd', 'AMr']),
  ]) {
    test(name, () {
      final strip = marks(code);
      final labels = code.split(' ');
      expect(eligible(room.profile, strip), isTrue);
      expect(play(room, []).outcome, Outcome.stalled);
      for (final order in orders(strip)) {
        final trace = Trace();
        final run = play(room, order, trace);
        final codes = [for (final mark in order) labels[strip.indexOf(mark)]];
        stdout.writeln('$name ${trace.report(codes)} ${run.outcome}');
        expect(run.outcome, Outcome.escaped);
        trace.checkPhases(codes, phases);
        if (room == graniteLedge) {
          expect(granite(run).row, 3);
          expect(run.sources.single.isLava, isFalse);
        } else if (room == fork || room == siltFork) {
          expect(run.escapedThrough!.dx, code.contains('AMr') ? 1 : -1);
        } else {
          expect(run.canPass(shelf(run)), isTrue);
        }
      }
      for (final cut in shorterOrders(strip)) {
        expect(
          play(room, cut).outcome,
          isNot(anyOf(isNull, Outcome.escaped)),
          reason: cut.map((m) => m.label).join(' '),
        );
      }
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
  if (const bool.fromEnvironment('COMPARE')) {
    for (final room in [fork, siltFork]) {
      test('${room.title} against single glyphs', () {
        compare(
          room,
          '${room.title} single',
          choices(room.profile).map((g) => [g]),
        );
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
    for (final (name, room) in [
      ('Granite ledge', graniteLedge),
      ('Kiln stair', kiln),
      ('Kiln fork', fork),
      ('Silt fork', siltFork),
    ]) {
      test('$name against the entire Frost campaign', () {
        // The thermal profile supplies starting values only. Include later rooms.
        final pool = <String, Strip>{};
        for (final level in Level.campaign.where((l) => l.frost)) {
          for (final ref in programs[level]!) {
            final strip = ref.where((g) => !g.isEmpty).toList();
            if (level != room && eligible(room.profile, strip)) {
              pool[key(strip)] = strip;
            }
          }
        }
        expect(pool, isNotEmpty);
        // The two shorter kiln prototypes share the Silt Fork entrance.
        // Record their known overlaps and reject any new ones.
        compare(
          room,
          name,
          pool.values,
          expectedWins: {
            if (room == kiln || room == fork) key(marks('THFu AFl Cl D')),
            if (room == fork) key(marks('THFu GHd AMr Cr D')),
          },
        );
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
  }
  test('The fork needs room for cold from the right-hand ice', () {
    expect(play(fork, marks('THFu AMr')).outcome, Outcome.extinguished);
  });
  test('Uncooled iron releases granite into the return channel', () {
    final fall = play(graniteLedge, marks('THFu AM'));
    expect(fall.outcome, Outcome.stalled);
    expect(granite(fall).row, 6);
  });
  test('Cooling the upper iron too fast leaves ice across the stair', () {
    final cold = play(kiln, marks('THFu GHq Cl D'));
    expect(cold.outcome, Outcome.stalled);
    expect(cold.canPass(shelf(cold)), isFalse);
    expect(cold.y.floor(), 1);
  });
  test('Both heat sources are needed for the stair route', () {
    for (final (x, y) in [(4, 2), (5, 4)]) {
      final grid = kiln.grid.toList();
      grid[y] = grid[y].replaceRange(x, x + 1, '#');
      final run = play(RoomPlan(profile, buildGrid(grid)), marks('THFu Cl D'));
      expect(run.outcome, Outcome.stalled);
      expect(run.y.floor(), y == 2 ? 1 : 3);
    }
  });
}
