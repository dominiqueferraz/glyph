import 'lesson_routes.dart';
import 'lodestone_routes.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import 'lesson_order.dart';
import 'gale_routes.dart';
import 'deepworks_test.dart' as deep;
import 'glacier_routes.dart' as glacier;
import 'salt_routes.dart' as salt;
import 'tide_routes.dart' as tide;
import 'thaw_test.dart' as thaw;
import 'frost_test.dart' as frost;
import 'kilns_test.dart' as kilns;
import 'wickworks_test.dart' as wick;
import 'star_programs.dart' show sparkAlternatives, sparkMastery, sparkRoutes;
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
      if (level == Level.firstLight) deep.marks('ALx ALx ALx GF'),
    ],
  for (final entry in thaw.routes.entries)
    entry.key: [
      for (final route in entry.value) route.$3,
      if (entry.key == Level.longFuse) deep.marks('Bx M'),
    ],
  for (final entry in {...deep.routes, ...wick.routes}.entries)
    entry.key: [
      ...entry.value.keys.map(deep.marks),
      // Keep shorter escapes exposed by the material audit in the score.
      if (entry.key == Level.spillway) deep.marks('B'),
      if (entry.key == Level.undercroft) deep.marks('Bx'),
      if (entry.key == Level.shuttle) deep.marks('Cz PAl D PAr'),
    ],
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
      if (kilns.detours[entry.key] case final route?) deep.marks(route.$1),
      if (entry.key == Level.competingSupply) deep.marks('GLl AM'),
      if (entry.key == Level.theLoom) deep.marks('GLz AM'),
      if (entry.key == Level.brineLock) deep.marks('AM GLq'),
      if (entry.key == Level.saltMarsh) deep.marks('GLr AM'),
      if (entry.key == Level.twinFalls) deep.marks('GLz AM'),
      if (entry.key == Level.thinNeck) deep.marks('AM GLz'),
      if (entry.key == Level.coldStorage) deep.marks('GLr AM'),
      if (entry.key == Level.kilnMouth) deep.marks('GLl AMr'),
      if (entry.key == Level.twoWells) deep.marks('GLl AM'),
      if (entry.key == Level.ballast) deep.marks('GLx AMr'),
      if (entry.key == Level.slipstream) deep.marks('GLx AMr'),
      if (entry.key == Level.firstWash) deep.marks('GLr AM'),
      if (entry.key == Level.saltWheel) deep.marks('GLx AMr'),
      if (entry.key == Level.whiteMortar) deep.marks('GLl AM'),
      if (entry.key == Level.catchBasin) deep.marks('GLl AM'),
      if (entry.key == Level.flue) deep.marks('AF AM GLz'),
      if (entry.key == Level.hotCoals) deep.marks('GLx AM'),
      if (entry.key == Level.emberStair) deep.marks('AFc AM GLu'),
      if (entry.key == Level.fourthBeat) deep.marks('GLl AM'),
      if (entry.key == Level.wetFuse) deep.marks('THM Bd'),
      if (entry.key == Level.chimney) deep.marks('Bd THMx'),
      if (entry.key == Level.wetFuse) ...[
        deep.marks('THM THM THM GWd Bd'),
        deep.marks('THM THM THM GWx B'),
      ],
      if (entry.key == Level.icefall) deep.marks(glacier.lower),
      if (entry.key == Level.afterglow) deep.marks(glacier.circuit),
      if (entry.key == Level.lastCrossing) deep.marks(glacier.fullLoad),
      if (entry.key == Level.motherLiquor) deep.marks(salt.lower),
      if (entry.key == Level.crossCurrent) deep.marks('GLu AM PWx'),
      if (entry.key == Level.ballast) deep.marks('GLd AM PAr'),
      if (entry.key == Level.breakwater) deep.marks('PHd GLz AMd'),
      if (entry.key == Level.undertow) ...[
        deep.marks(tide.upper),
        deep.marks('GLu PAc PAl AMd'),
      ],
    ],
  for (final entry in sparkRoutes.entries)
    entry.key: [
      deep.marks(entry.value),
      if (sparkMastery[entry.key] case final code?) deep.marks(code),
      ...?sparkAlternatives[entry.key]?.map(deep.marks),
      if (entry.key == Level.falseTwin) deep.marks('Pl 3'),
      if (entry.key == Level.roundAgain) deep.marks('Pl Pr Qx PHx Pl PHz'),
      if (entry.key == Level.drawIn) deep.marks('Wx 2 Lr Qx'),
      if (entry.key == Level.inSeries) deep.marks('PHx'),
      if (entry.key == Level.eyeOfTheStorm) deep.marks('Pr 1 Pl Qx'),
      if (entry.key == Level.returnSpan) deep.marks('Pl Pr Qx PHx Pl PHz'),
      if (entry.key == Level.backwash) ...[
        deep.marks('Pr 1 Pl Qx'),
        deep.marks('Cd Pl 2 PHd Pr Qx'),
      ],
      if (entry.key == Level.ebbReturn) deep.marks('Wz Pl Pr Qz PHx Qc'),
      if (entry.key == Level.theExchange) ...[
        deep.marks('Wz 3 3 Qz Qc 3'),
        deep.marks('Wz 3 Qz Qc'),
      ],
      if (entry.key == Level.twoTides) deep.marks('3 Pr Pr Pl 2 Qx'),
    ],
  for (final e in {...galeRoutes, ...lodestoneRoutes}.entries)
    e.key: e.value.map(airStrip).toList(),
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
        expectTaught(level, program);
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
          chimneys.add(a.x.floor());
        } else {
          exits.add(a.escapedThrough!);
        }
      }
      expect(exits, unorderedEquals(level.outlets));
      if (level.spark) {
        expect(
          chimneys,
          unorderedEquals([
            for (var x = 0; x < level.grid.first.length; x++)
              if (level.grid.first[x] == '.') x,
          ]),
        );
      }
      if (level == Level.threeChimneys) {
        expect(chimneys, unorderedEquals([0, 2, 4]));
      }
    });
  }
}
