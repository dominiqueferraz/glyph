import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../tool/construct_rooms.dart' hide main;
import '../tool/glyph_choices.dart';
import 'campaign_test.dart' show programs;

void main() {
  test('every stable ID resolves to a unique catalog entry', () {
    for (final level in Level.values) {
      final plan = RoomPlan(level, level.grid);
      expect(plan.profile, level);
      expect(plan.grid, level.grid);
      expect(Attempt(level).grid, same(level.grid));
    }
  });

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
