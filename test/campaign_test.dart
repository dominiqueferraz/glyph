import 'lesson_routes.dart';
import 'lodestone_routes.dart';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';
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

// Each detour visits a square missed by all other retained solutions.
// The last strip removes the physical action for comparison.
const frostDetours = {
  Level.coldSpark: ('AM TLMu', (3, 5), 'GLr AM'),
  Level.afterglow: ('GLc AM J', (1, 5), 'GLc AM'),
};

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
      if (entry.key == Level.hotSpring) deep.marks('AMl TLFl'),
      if (entry.key == Level.competingSupply) deep.marks('AM AF'),
      if (entry.key == Level.rainShadow) deep.marks('AMl GLr'),
      if (entry.key == Level.theKeel) deep.marks('TLM AF'),
      if (entry.key == Level.saltMarsh) deep.marks('AM GLu AF'),
      if (entry.key == Level.twoWells) deep.marks('GLc AM'),
      if (entry.key == Level.brineLock) deep.marks('AM GLq'),
      if (entry.key == Level.thinNeck) deep.marks('AMx AF'),
      if (entry.key == Level.twinFalls) deep.marks('TLMe TLMx AM'),
      if (entry.key == Level.flue) deep.marks('TLF TLMx Cx TLMx'),
      if (entry.key == Level.emberStair) deep.marks('TLF GLc AMr'),
      if (entry.key == Level.ballast) deep.marks('AM PAr'),
      if (entry.key == Level.firstWash) deep.marks('GLr AM'),
      if (entry.key == Level.letItSink) deep.marks('GLl Cu AM'),
      if (entry.key == Level.saltWheel) ...[deep.marks('AM PHx LHe')],
      if (entry.key == Level.whiteMortar) deep.marks('GLl AM'),
      if (entry.key == Level.hotCoals) deep.marks('Jz AM'),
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
      if (entry.key == Level.breakwater) deep.marks('GLl AMr Jc'),
      if (entry.key == Level.undertow) deep.marks(tide.upper),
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
      if (entry.key == Level.ebbReturn) deep.marks('Wz Pl Qz PHx Qc'),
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
  test(
    'at least half the unguided Frost rooms can omit the Give/Take pair',
    () {
      final rooms = programs.entries.where(
        (entry) =>
            entry.key.frost &&
            !entry.key.guided &&
            entry.key.materialLesson == null &&
            entry.key.starLesson == null,
      );
      expect(rooms, hasLength(43));
      final independent = rooms.where(
        (entry) => entry.value.any((strip) {
          final actions = strip.map((mark) => mark.parts!.action).toSet();
          return !actions.contains(HeatAction.give) ||
              !actions.contains(HeatAction.take);
        }),
      );
      expect(independent.length * 2, greaterThanOrEqualTo(rooms.length));
    },
  );

  test('earlier escapes fail at the revised barriers', () {
    for (final (room, code) in [
      (Level.firstDrops, 'TLMr TLMr'),
      (Level.catchBasin, 'TLM AF'),
      (Level.cinderLake, 'GLd AM PAr'),
      (Level.saltPin, 'PEx Lx 3'),
      (Level.highRegister, 'Cx Aq Gz'),
      (Level.crossStitch, 'Gc Cd D Au Cl Gz'),
      (Level.waxwing, 'Cl Tz'),
      (Level.offBeat, 'Cu Ax Gz'),
      (Level.sandLift, 'Cr Gc Ad'),
      (Level.highShelf, 'Cu Ad Gc'),
      (Level.theDownpour, 'Cd D Au Gc Cr'),
      (Level.twoMouths, 'Cr Gc Au'),
      (Level.graft, 'Tc Cr'),
      (Level.crownFork, 'Cl Au Gz'),
      (Level.brokenRing, 'Ad Gz'),
      (Level.farBank, 'Al Cr Gc Ad'),
      (Level.narrowWindow, 'Al Gc'),
      (Level.splitPulse, 'Al Gc Ad Cr'),
      (Level.fault, 'Cl Gz'),
      (Level.fault, 'Cr Gc'),
      (Level.falseFloor, 'Gc Ad Cr'),
      (Level.warmSpan, 'Cr Gc Ad'),
      (Level.saltTongue, 'Al Cr Gc Ae D'),
      (Level.switchYard, 'Cr Gc'),
      (Level.twoWaysHome, 'Cr Gc'),
    ]) {
      final strip = room.form.usesStores ? airStrip(code) : deep.marks(code);
      final run = Attempt(room, strip);
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(run.outcome, isNotNull, reason: '${room.title} $code');
      expect(
        run.outcome,
        isNot(Outcome.escaped),
        reason: '${room.title} $code',
      );
    }
  });

  test('the old three-glyph shortcut fails at the redesigned forks', () {
    for (final level in [
      Level.firstRime,
      Level.breakwater,
      Level.tradingPlaces,
      Level.undertow,
      Level.splitPan,
    ]) {
      final run = Attempt(level, deep.marks('AF AM GLz'));
      while (run.outcome == null && run.step < forecastSteps) {
        run.advance();
      }
      expect(
        run.outcome,
        anyOf(Outcome.loop, Outcome.stalled, Outcome.extinguished),
        reason: level.title,
      );
    }
  });

  test('the shared Frost shortcuts no longer clear the whole group', () {
    const rooms = [
      Level.coldSpark,
      Level.letItSink,
      Level.twinBells,
      Level.saltWheel,
      Level.calving,
      Level.afterglow,
    ];
    for (final (code, limit) in [
      ('GLl Cl AM', 1),
      ('GLl AF AM', 0),
      ('GLl AM AF', 0),
      ('AF AM GLz', 3),
      ('GLl 2 AM 2 AF', 1),
    ]) {
      final wins = <String>[];
      for (final room in rooms) {
        final a = Attempt(room, deep.marks(code));
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
        }
        if (a.outcome == Outcome.escaped) wins.add(room.title);
      }
      expect(
        wins.length,
        lessThanOrEqualTo(limit),
        reason: '$code won in $wins',
      );
    }
  });

  for (final MapEntry(key: room, value: (code, cell, control))
      in frostDetours.entries) {
    test('${room.title} takes a distinct path through $cell', () {
      final detour = deep.marks(code);
      for (final strip in programs[room]!) {
        final a = Attempt(room, strip);
        var crossed = false;
        while (a.outcome == null && a.step < forecastSteps) {
          a.advance();
          crossed |= (a.x.floor(), a.y.floor()) == cell;
        }
        expect(a.outcome, Outcome.escaped);
        expect(
          crossed,
          strip.map((m) => m.label).join() == detour.map((m) => m.label).join(),
        );
      }
      final a = Attempt(room, deep.marks(control));
      while (a.outcome == null && a.step < forecastSteps) {
        a.advance();
      }
      expect(a.outcome, isNot(Outcome.escaped));
    });
  }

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
