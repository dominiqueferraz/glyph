import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/grid_constructor.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';

import '../tool/construct_rooms.dart' hide main;
import '../tool/glyph_choices.dart';
import '../tool/search_rooms.dart' show Search;
import 'campaign_test.dart' show programs;

void main() {
  test('construction preserves shortcuts and grids with no escape', () {
    expect(rockChannels(5, 3, [(0, 1, 'P...>')]), ['#####', 'P...>', '#####']);
    expect(rockChannels(3, 3, [(1, 1, 'p')]), ['###', '#p#', '###']);
    expect(() => buildGrid(['#', '##']), throwsArgumentError);
    expect(
      () => rockChannels(4, 3, [(1, 1, 'p~'), (2, 1, 'i')]),
      throwsArgumentError,
    );
  });

  test('every stable ID resolves to a unique catalog entry', () {
    for (final level in Level.values) {
      final plan = RoomPlan(level, level.grid);
      expect(plan.profile, level);
      expect(plan.grid, level.grid);
      expect(Attempt(level).grid, same(level.grid));
    }
  });

  test('constructor menus and drawn signs agree for every profile', () {
    // Rooms share most signs. Each form reads a composition once.
    final readings = <(NibForm, Composition), Composition?>{};
    for (final level in Level.campaign) {
      final menu = choices(level).toList();
      final byTag = {for (final mark in menu) tag(mark): mark};
      expect(byTag, hasLength(menu.length), reason: level.name);
      for (final mark in menu) {
        final parts = mark.parts!;
        final read = readings.putIfAbsent(
          (level.form, parts),
          () => parseGlyph([
            parts.action!.stroke,
            if (parts.source case final p?) ...p.signs,
            if (parts.target case final p?) ...p.signs,
            if (parts.reach case final r?) r.stroke,
          ], form: level.form),
        );
        if (read != parts) fail('${level.name}: ${tag(mark)} reads as $read');
      }
      if (level.hasPhysicalGlyphs) {
        for (final verb in ['push', 'pull', 'pickUp']) {
          expect(byTag, contains('$verb.loose.ahead'), reason: level.name);
          expect(byTag, isNot(contains('$verb.ahead')), reason: level.name);
        }
      }
      final plan = RoomPlan(level, level.grid);
      for (final strip in programs[level]!) {
        final marks = [
          for (final mark in strip)
            if (mark.isEmpty)
              mark
            else
              byTag[tag(mark)] ??
                  (throw StateError('${level.name}: ${mark.label}')),
        ];
        final proposal = Attempt(plan, marks);
        while (proposal.outcome == null && proposal.step < forecastSteps) {
          proposal.advance();
        }
        expect(
          proposal.outcome,
          Outcome.escaped,
          reason:
              '${level.name} ${key(marks.where((m) => !m.isEmpty).toList())}',
        );
        expect(
          proposal.program,
          hasLength(strip.where((m) => !m.isEmpty).length),
          reason: level.name,
        );
        expect(
          marks.map((m) => m.parts),
          strip.map((m) => m.parts),
          reason: level.name,
        );
      }
    }
  }, timeout: const Timeout(Duration(minutes: 4)));

  test(
    'search rejects missing properties and mismatched forms before simulation',
    () {
      for (final level in Level.campaign) {
        for (final action in <GlyphAction>[
          ...level.form.actions,
          PhysicalAction.push,
          PhysicalAction.pull,
          PhysicalAction.pickUp,
        ]) {
          final bare = Inscription.assembled((
            action: action,
            source: null,
            target: null,
            reach: Spell.right,
          ));
          expect(
            () => Search(level, [bare], 1, 1, 1),
            throwsArgumentError,
            reason: '${level.name} $action',
          );
        }
      }
      final push = choices(Level.corkLift)
          .firstWhere((m) => tag(m) == 'push.loose.right');
      expect(
        () => Search(Level.kindling, [push], 1, 1, 1),
        throwsArgumentError,
      );
      final give = choices(Level.openCircuit)
          .firstWhere((m) => tag(m) == 'give.chargeable.nearby');
      expect(
        () => Search(Level.firstBreath, [give], 1, 1, 1),
        throwsArgumentError,
      );
      expect(
        Attempt(RoomPlan(Level.firstBreath, Level.firstBreath.grid), [
          give,
        ]).program,
        isEmpty,
      );
    },
  );

  test('candidate layouts are isolated and reject ambiguous starts', () {
    final grid = ['#####', 'P.B.>', '#####'];
    final a = Attempt(RoomPlan(Level.siphon, grid));
    grid[1] = 'PP..>';
    expect(a.grid[1], 'P.B.>');
    expect(a.outlets.single.x, 4);
    expect(a.x, .5);
    expect(() => RoomPlan(Level.siphon, grid), throwsArgumentError);
    expect(() => RoomPlan(Level.siphon, ['P.', '#']), throwsArgumentError);
    expect(() => RoomPlan(Level.siphon, ['...']), throwsArgumentError);
  });

  test(
    'forecast uses the proposed barrier instead of the profile grid',
    () async {
      final run = Attempt(
        RoomPlan(Level.kindling, ['#####', 'P.G.>', '#####']),
      );
      final result = await forecastFailure(run, budget: null);
      expect(result?.property, Property.meltable);
      expect(run.step, 0);
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, result!.outcome);
      expect(run.blockedBy?.property, result.property);
    },
  );

  test('seeded tunnel needs both marks on both trips', () {
    final grid = tunnel(Random(17), 'BG', 1);
    expect(tunnel(Random(17), 'BG', 1), grid);
    final menu = choices(Level.siphon)
        .where(
          (mark) => {
            'give.flammable.ahead',
            'give.meltable.ahead',
          }.contains(tag(mark)),
        )
        .toList();
    final search = Search(Level.siphon, menu, 2, 2, 1);
    for (final rows in [grid, reverseTrip(grid)]) {
      final win = search.solve(rows).first;
      expect(win.a.outcome, Outcome.escaped);
      expect(win.a.program, hasLength(2));
      expect(win.a.escapedThrough!.dx, rows == grid ? 1 : -1);
    }
    expect(search.attempts, 14);
    final required = Search(
      Level.siphon,
      menu,
      2,
      2,
      1,
      requiredActions: {'Transfer'},
    );
    expect(required.solve(grid), isEmpty);
    expect(required.rejects['bypass'], 1);
    expect(search.solve(['#####', 'P...>', '#####']), isEmpty);
    expect(search.rejects['shortcut'], 1);
    expect(search.solve(['#####', 'P.B.>', '#####']), isEmpty);
    expect(search.rejects['shortcut'], 2);
  });

  for (final profile in [
    Level.kindling,
    Level.firstRime,
    Level.firstBreath,
    Level.openCircuit,
    Level.throughStone,
  ]) {
    test('generate a playable ${profile.form.name} variant', () {
      final rng = Random(17);
      final ref = programs[profile]!.first.where((m) => !m.isEmpty).toList();
      final search = Search(profile, ref, ref.length, ref.length, 1);
      final seen = {for (final l in Level.values) l.grid.join('/')};
      for (var i = 0; i < 24; i++) {
        final grid = variant(rng, profile);
        if (seen.add(grid.join('/')) && search.solve(grid).isNotEmpty) return;
      }
      fail('No playable variant: ${search.rejects}');
    });
  }
}
