import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import 'deepworks_test.dart' as deep;
import 'glacier_routes.dart' as glacier;
import 'salt_routes.dart' as salt;
import 'tide_routes.dart' as tide;
import 'thaw_test.dart' as thaw;
import 'frost_test.dart' as frost;
import 'kilns_test.dart' as kilns;
import 'wickworks_test.dart' as wick;
import 'star_programs.dart' show sparkRoutes;
import 'widget_test.dart' show screen;

// Replay the same solutions as the engine tests through the room's release
// button, ticker and completion path. Use the actual hints for the tutorials.
final programs = <Level, List<List<Inscription>>>{
  for (final level in Level.values.take(4))
    level: [
      [
        for (final rule in level.examples)
          Inscription.assembled((
            action: rule.action,
            source: rule.source,
            target: rule.target,
            reach: rule.reach,
          )),
      ],
    ],
  for (final entry in thaw.routes.entries)
    entry.key: [for (final route in entry.value) route.$3],
  for (final entry in {...deep.routes, ...wick.routes}.entries)
    entry.key: entry.value.keys.map(deep.marks).toList(),
  for (final entry in {
    ...kilns.routes,
    ...frost.routes,
    ...tide.routes,
    ...salt.routes,
    ...glacier.routes,
  }.entries)
    entry.key: [
      deep.marks(entry.value.$1),
      deep.marks(entry.value.$2),
      if (entry.key == Level.icefall) deep.marks(glacier.lower),
      if (entry.key == Level.afterglow) deep.marks(glacier.circuit),
      if (entry.key == Level.lastCrossing) deep.marks(glacier.fullLoad),
      if (entry.key == Level.motherLiquor) deep.marks(salt.lower),
      if (entry.key == Level.undertow) deep.marks(tide.upper),
    ],
  for (final entry in sparkRoutes.entries) entry.key: [deep.marks(entry.value)],
};

void main() {
  test('every playable room has a replay', () {
    expect(programs.keys, orderedEquals(Level.values));
  });

  for (final level in programs.keys) {
    testWidgets('${level.title} completes through every exit', (tester) async {
      screen(tester, const Size(390, 844));
      final exits = <Outlet>{};
      final chimneys = <int>{};
      for (final program in programs[level]!) {
        final settings = GameSettings();
        final a = Attempt(level, program);
        final reason = program.map((g) => g.label).join(' / ');
        expect(a.program, hasLength(program.length), reason: reason);
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            home: Room(settings: settings, initial: a, onAttempt: (_) {}),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Release Nib'));
        await tester.pump();
        const frames = forecastSteps ~/ (HeatEngine.hz ~/ 2);
        for (var i = 0; i < frames && a.outcome == null; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        expect(a.outcome, Outcome.escaped, reason: reason);
        expect(
          a.remaining,
          !a.needsHeat ? greaterThanOrEqualTo(0) : greaterThan(0),
          reason: reason,
        );
        expect(settings.isComplete(level), isTrue, reason: reason);
        if (level.outlets.isEmpty) {
          expect(a.isOutlet(a.x.floor()), isTrue, reason: reason);
          if (level == Level.threeChimneys) chimneys.add(a.x.floor());
        } else {
          exits.add(a.escapedThrough!);
        }
      }
      expect(exits, unorderedEquals(level.outlets));
      if (level == Level.threeChimneys) {
        expect(chimneys, unorderedEquals([0, 2, 4]));
      }
    });
  }
}
