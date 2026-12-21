// bin/flutter test --no-pub tool/gale_audit.dart -r expanded
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/gale_routes.dart';
import 'glyph_choices.dart' show choices, tag;

void main() {
  test('try the whole one-slot vocabulary in Gale', () {
    for (final level in Level.campaign.where((l) => l.gale)) {
      final wins = <String>[];
      var limits = 0, tested = 0;
      for (final mark in choices(level)) {
        final a = Attempt.diagnostic(level, [mark]);
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        tested++;
        if (a.outcome == null) limits++;
        if (a.outcome == Outcome.escaped) wins.add(tag(mark));
      }
      stdout.writeln(
        '${level.number} $tested strips, $limits unresolved, escapes $wins',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('compare recurring strips across Gale', () {
    for (final code in {
      'Ax Gc',
      'Ax Gz',
      'Ax Cr Gc',
      'Ax Cl Gz',
      'Ax Gc Cr D',
      ...galeRoutes.values.expand((routes) => routes),
    }) {
      final wins = <int>[], limits = <int>[];
      for (final level in galeRoutes.keys) {
        final strip = airStrip(code);
        if (strip.length > level.slotCount) continue;
        final a = Attempt.diagnostic(level, strip);
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        if (a.outcome == null) limits.add(level.number);
        if (a.outcome == Outcome.escaped) wins.add(level.number);
      }
      stdout.writeln('$code wins $wins, unresolved $limits');
    }
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('check ordered pairs of air actions and Pick up', () {
    for (final level in galeRoutes.keys.where((l) => l.slotCount >= 2)) {
      final marks = choices(level).where((mark) {
        final action = mark.parts!.action;
        return action is HeatAction || action == PhysicalAction.pickUp;
      }).toList();
      expect(marks, hasLength(40));
      int wins = 0, limits = 0;
      for (final first in marks) {
        for (final second in marks) {
          final a = Attempt.diagnostic(level, [first, second]);
          while (a.outcome == null && a.step < forecastSteps) {
            a.advance();
          }
          if (a.outcome == Outcome.escaped) wins++;
          if (a.outcome == null) limits++;
        }
      }
      stdout.writeln(
        '${level.number} pairs: $wins escapes, $limits unresolved',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 10)));
}
