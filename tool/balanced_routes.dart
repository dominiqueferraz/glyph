// bin/flutter test --no-pub tool/balanced_routes.dart -r expanded
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;
import '../test/lesson_order.dart';
import 'glyph_choices.dart' show key, tag;
import 'room_scores.dart' show Route;
import 'solution_changes.dart';
import 'solution_variety.dart' show eligible, Strip;

void main() {
  test('revised strips preserve exits and stars and fail in later rooms', () {
    final revised = <Level, Set<int>>{};
    final seen = {
      for (final strips in programs.values)
        for (final s in strips) key(s),
    };
    var trials = 0;
    final balancedPrograms = revisedPrograms();
    for (final change in changes) {
      final (:level, :index, :slot, :line, :strip) = change;
      expect(revised.putIfAbsent(level, () => {}).add(index), isTrue);
      final original = programs[level]![index];
      expectTaught(level, strip);
      expect(strip.length, lessThanOrEqualTo(level.slotCount));
      expect(seen.add(key(strip)), isTrue, reason: line);
      final old = Route(Attempt.diagnostic(level, original))..play();
      final route = Route(Attempt.diagnostic(level, strip))..play();
      expectSolution(route.a, reason: line);
      expect(route.exit, old.exit, reason: line);
      expect(
        route.a.score(null)!.record.toJson()..remove('mostHeat'),
        old.a.score(null)!.record.toJson()..remove('mostHeat'),
        reason: line,
      );
      expect(
        route.destinations.containsKey(route.a.program[slot]),
        isTrue,
        reason: line,
      );
      void reject(Level room, Strip candidate) {
        final run = Attempt.diagnostic(room, candidate);
        while (run.outcome == null && run.step < forecastSteps) {
          run.advance();
        }
        expect(run.outcome, isNotNull, reason: '${room.title} $line');
        expect(
          run.outcome,
          isNot(Outcome.escaped),
          reason: '${room.title} $line',
        );
      }

      reject(level, [...strip]..removeAt(slot));
      for (final room in Level.campaign.skip(level.number)) {
        if (room.form != level.form || !eligible(room, strip)) continue;
        reject(room, strip);
        trials++;
      }
    }
    expect(revised, isNotEmpty);
    for (final level in revised.keys) {
      final signatures = <String, String>{};
      int families(List<Strip> strips) => {
        for (final strip in strips)
          signatures.putIfAbsent(
            key(strip),
            () => (Route(Attempt.diagnostic(level, strip))..play()).signature,
          ),
      }.length;
      expect(
        families(balancedPrograms[level]!),
        greaterThanOrEqualTo(families(programs[level]!)),
        reason: level.title,
      );
    }
    stdout.writeln('${revised.length} rooms, $trials later trials');
    // Count each distinct strip once per destination. A later occurrence
    // of the same strip can put it back into the pool.
    final before = <String, Strip>{}, after = <String>{};
    var removedWins = 0, open = 0;
    NibForm? form;
    for (final level in Level.campaign) {
      if (form != level.form) {
        form = level.form;
        before.clear();
        after.clear();
      }
      for (final entry in before.entries) {
        if (after.contains(entry.key) || !eligible(level, entry.value)) {
          continue;
        }
        final run = Attempt.diagnostic(level, entry.value);
        while (run.outcome == null && run.step < forecastSteps) {
          run.advance();
        }
        if (run.outcome == Outcome.escaped) removedWins++;
        if (run.outcome == null) open++;
      }
      for (final s in programs[level]!) {
        before[key(s)] = s;
      }
      after.addAll(balancedPrograms[level]!.map(key));
    }
    stdout.writeln(
      '$removedWins confirmed repeats removed, $open open old trials',
    );
    for (final tree in [programs, balancedPrograms]) {
      final strips = tree.values.expand((s) => s);
      final actions = <String, int>{};
      for (final glyph in strips.expand((s) => s)) {
        final name = tag(glyph)
            .split('.')
            .first
            .replaceFirst(RegExp(r'wait[123]'), 'wait');
        actions[name] = (actions[name] ?? 0) + 1;
      }
      stdout.writeln(
        '${strips.map(key).toSet().length} strips, ${strips.expand((s) => s).map(tag).toSet().length} glyphs, $actions',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 10)));
}
