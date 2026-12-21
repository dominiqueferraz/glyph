// bin/test tool/check_solutions.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

import '../test/lesson_order.dart';

const _directions = {
  '↑': Spell.up,
  '↗': Spell.upRight,
  '→': Spell.right,
  '↘': Spell.downRight,
  '↓': Spell.down,
  '↙': Spell.downLeft,
  '←': Spell.left,
  '↖': Spell.upLeft,
  'Ahead': Spell.ahead,
  'Nearby': Spell.nearby,
};

// Translate the printed signs, leaving composition and form restrictions
// to the same parser that reads the player's strokes.
Inscription readGlyph(Level level, String text) {
  final actions = <GlyphAction>[
    ...level.form.actions,
    if (level.hasPhysicalGlyphs) ...PhysicalAction.values,
  ];
  final action = actions.singleWhere(
    (a) => text == a.label || text.startsWith('${a.label} '),
  );
  final words = text.substring(action.label.length).trim().split(' ');
  final reach = _directions[words.last];
  if (reach != null) words.removeLast();
  final properties = switch (words.join(' ')) {
    '' => <Property>[],
    'Wet + Flammable' => [Property.liquid, Property.flammable],
    'Loose + Wet' => [Property.looseWet],
    'Loose + Electrically conductive' => [Property.looseElectrical],
    final pair => [
      for (final label in pair.split(' to '))
        Property.values.singleWhere((p) => p.label == label),
    ],
  };
  final parts = parseGlyph([
    action.stroke,
    for (final property in properties) ...property.signs,
    if (reach != null) reach.stroke,
  ], form: level.form);
  if (parts == null) fail('${level.title} cannot read "$text"');
  return Inscription.assembled(parts);
}

void main() {
  test('Home lists the available stars in campaign order', () {
    final pages = File('docs/05-mobile.md')
        .readAsLinesSync()
        .where((line) => RegExp(r'^\| \w+ \| \d+–\d+ \|').hasMatch(line));
    final expected = <String>[];
    for (var i = 0; i < Level.campaign.length; i += 10) {
      final page = Level.campaign.skip(i).take(10);
      final range = '${page.first.numberLabel}–${page.last.numberLabel}';
      final count = page.fold<int>(0, (n, level) => n + level.starCount);
      expected.add('| ${page.first.form.title} | $range | $count |');
    }
    expect(pages, orderedEquals(expected));
  });

  test('every printed solution escapes and earns the listed stars', () {
    final rows = File('docs/solutions.md')
        .readAsLinesSync()
        .where((line) => line.startsWith(RegExp(r'^\| \d')))
        .toList();
    expect(rows, hasLength(Level.campaign.length));
    var runs = 0, stars = 0;
    for (final (i, level) in Level.campaign.indexed) {
      final cells = rows[i].split('|').map((s) => s.trim()).toList();
      final name = '${level.numberLabel} ${level.title}';
      expect(cells[1], name);
      expect(cells[2], levelNumber(level.index), reason: name);
      expect(cells[3], '${level.slotCount}', reason: name);
      final routes = cells[4].split('<br>');
      final totals = cells[5].split('<br>');
      expect(totals, hasLength(routes.length), reason: name);
      StarRecord? record;
      for (final (j, route) in routes.indexed) {
        final reason = '$name · $route';
        final marks = route
            .split(', ')
            .map((s) => readGlyph(level, s))
            .toList();
        expect(
          marks.length,
          lessThanOrEqualTo(level.slotCount),
          reason: reason,
        );
        expectTaught(level, marks);
        final run = Attempt(level, marks);
        expect(run.program, hasLength(marks.length), reason: reason);
        while (run.outcome == null && run.step < forecastSteps) {
          run.advance();
        }
        expectSolution(run, reason: reason);
        record = run.score(record)!.record;
        expect(record.count, int.parse(totals[j]), reason: reason);
        runs++;
      }
      expect(record!.count, level.starCount, reason: name);
      stars += record.count;
    }
    // Keep the summary in sync when the key grows.
    expect(
      File('docs/solutions.md').readAsStringSync(),
      contains('$runs escapes and check all $stars stars'),
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
