import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart' show Cavern, SparkNib, nibArt;
import 'package:glyph/chamber.dart';
import 'package:glyph/gale_art.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/lodestone_art.dart';
import 'package:glyph/main.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';
import 'package:glyph/tutorial_bubble.dart';

import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import 'campaign_test.dart' show programs;
import 'lesson_order.dart' show expectSolution, expectTaught;
import 'widget_test.dart' show game, screen, settle;

/// Opens and replays every room of one form. Each form has its own test file
/// because Flutter only runs separate files in parallel.
void testRooms(NibForm form) {
  for (final level in Level.values.where((l) => l.form == form)) {
    testWidgets('the glyph toggles its panel in ${level.title}', (
      tester,
    ) async {
      screen(tester, const Size(390, 844));
      await tester.pumpWidget(const GlyphApp());
      await settle(tester);
      final group = find.text(LevelBook.group(level));
      await tester.ensureVisible(group);
      await tester.tap(group);
      await settle(tester);
      await tester.ensureVisible(find.text(level.title));
      await tester.tap(find.text(level.title));
      await settle(tester);
      if (level.number % 50 == 1) {
        expect(find.text('${level.form.title} Nib'), findsOneWidget);
        expect(find.text('${level.form.resource} reserve'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        await settle(tester);
      }
      final guided = level.guided;
      expect(
        find.byType(TutorialBubble),
        guided || level.mechanicLesson != null ? findsOneWidget : findsNothing,
      );
      final slots = find.bySemanticsLabel(RegExp('Edit glyph [1-8]'));
      expect(slots, findsNWidgets(level.slotCount));
      final bounds = tester.getRect(slots.first);
      final attempt = game(tester);
      final chamber = find.byType(Chamber);
      final boundsOfRoom = tester.getRect(chamber);
      final view = Chamber.viewFor(
        boundsOfRoom.size,
        level,
        Cavern.forLevel(level),
      );
      if (level.frost && find.byType(TutorialBubble).evaluate().isNotEmpty) {
        final top = tester.getTopLeft(find.byType(TutorialBubble)).dy;
        for (final light in Cavern.forLevel(level).lights) {
          final bottom =
              boundsOfRoom.top +
              view.at(light.dx, light.dy).dy +
              Cavern.lightRadius * view.scale;
          expect(bottom, lessThan(top), reason: level.title);
        }
      }
      final title = tester.getCenter(find.text(level.title));
      final back = find.bySemanticsLabel('Back to levels');
      final number = find.descendant(
        of: back,
        matching: find.text(level.numberLabel),
      );
      expect(tester.getCenter(number).dy, closeTo(title.dy, .01));
      expect(
        tester.getRect(number).right,
        lessThan(tester.getRect(find.text(level.title)).left),
      );
      expect(
        tester.getSemantics(back).value,
        'Level ${level.number}, ${level.title}',
      );
      for (final label in [
        '${level.form.resource} reserve ',
        'Momentum',
        'Cargo',
      ]) {
        final rect = tester.getRect(find.bySemanticsLabel(RegExp('^$label')));
        expect(rect.top, tester.getRect(back).bottom + 9.5);
        expect(rect.size, Size(label.endsWith('reserve ') ? 88 : 48, 52));
      }
      if (guided) {
        final floor = view.position(0, level.grid.length.toDouble()).dy;
        expect(
          tester.getTopLeft(find.byType(TutorialBubble)).dy,
          greaterThanOrEqualTo(boundsOfRoom.top + floor),
        );
      }
      final nib = find.descendant(
        of: chamber,
        matching: level.lodestone
            ? find.byType(LodestoneNib)
            : level.gale
            ? find.byType(GaleNib)
            : level.spark
            ? find.byType(SparkNib)
            : find.image(const AssetImage(nibArt)),
      );
      final start = boundsOfRoom.topLeft + view.position(attempt.x, attempt.y);
      expect((tester.getCenter(nib) - start).distance, lessThan(.01));
      for (final taps in [
        <String>[],
        ['Assemble', 'Action', 'Give'],
        if (level.spark || level.form.usesStores)
          [
            'Assemble',
            'Action',
            'Take',
            level.spark ? 'Charged' : 'Pressurized',
            'Nearby',
          ],
        if (level.form.usesStores)
          [
            'Assemble',
            'Action',
            'Transfer',
            'Pressurized',
            'Refillable',
            'Nearby',
          ],
        ['Assemble', 'Reach'],
        [
          'Assemble',
          'Action',
          'Give',
          if (level.spark)
            'Chargeable'
          else if (level.form.usesStores)
            'Refillable'
          else ...[
            'Target',
            level == Level.siphon ? 'Liquid' : 'Flammable',
          ],
          'Reach',
          'Ahead',
        ],
      ]) {
        await tester.tapAt(bounds.center);
        await settle(tester);
        if (!guided &&
            level.newAction == null &&
            ![
              Level.leak,
              Level.crossCurrent,
              Level.falseTwin,
            ].contains(level)) {
          expect(find.byType(TutorialBubble), findsNothing);
        }
        for (final text in taps) {
          await tester.tap(
            find.descendant(of: find.byType(Editor), matching: find.text(text)),
          );
          await settle(tester);
        }
        expect(
          tester.getRect(find.bySemanticsLabel('Close glyph editor')),
          bounds,
        );
        await tester.tapAt(bounds.center);
        await settle(tester);
        expect(find.byType(Editor), findsNothing);
        expect(game(tester), same(attempt));
        expect(attempt.spell, Spell.empty);
      }
    });
  }

  for (final level in Level.values.where((l) => l.form == form)) {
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
        await tester.tap(find.bySemanticsLabel('Release Nib'));
        await tester.pump();
        // One second is the longest frame a room plays without pausing.
        const frames = forecastSteps ~/ HeatEngine.hz;
        for (var i = 0; i < frames && a.outcome == null; i++) {
          await tester.pump(const Duration(seconds: 1));
        }
        expectSolution(a, reason: reason);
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
