import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/completion_mark.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _EarlierSave extends Fake implements SharedPreferencesAsync {
  @override
  Future<Map<String, Object?>> getAll({Set<String>? allowList}) async => {
    'lastLevel': 'siphon',
    'roomStars': '{"siphon":{"discovery":true}}',
  };

  @override
  Future<List<String>?> getStringList(String key) async => ['otherDiamond'];
}

void main() {
  test('play order preserves form and location', () {
    expect(Level.campaign, unorderedEquals(Level.values));
    for (final (i, level) in Level.campaign.indexed) {
      expect(level.number, i + 1);
      expect(level.numberLabel, (i + 1).toString().padLeft(2, '0'));
      expect(
        level.form,
        i < 50
            ? NibForm.flame
            : i < 100
            ? NibForm.frost
            : i < 150
            ? NibForm.spark
            : i < 200
            ? NibForm.gale
            : NibForm.lodestone,
      );
      if (level.lodestone) {
        expect(LevelBook.location(level), isNotEmpty);
        continue;
      }
      if (level.gale) {
        expect(
          LevelBook.location(level),
          i < 160
              ? 'The Seed Vault'
              : i < 170
              ? 'The Organ Cliffs'
              : i < 180
              ? 'The Black Dunes'
              : i < 190
              ? 'The High Vents'
              : 'The Storm Canopy',
        );
        continue;
      }
      if (level.spark) {
        expect(
          LevelBook.location(level),
          level.exchange
              ? 'The Drowned Exchange'
              : level.reef
              ? 'The Electric Reef'
              : level.desert
              ? 'The Glass Desert'
              : level.gusts.isNotEmpty
              ? 'The Thunder Reeds'
              : 'The Copper Orchard',
        );
        continue;
      }
      if (i < 4) continue;
      if (level.form == NibForm.flame) {
        if (i >= 4) {
          expect(
            [level, Level.campaign[i - 1]].any((l) => l.complexity > 2),
            isTrue,
            reason: level.title,
          );
        }
        continue;
      }
    }
  });

  test(
    'Frost introduces materials before revisiting them and ends in Mastery',
    () {
      for (final (lesson, practice) in [
        (Level.buoyancy, Level.ballast),
        (Level.foothold, Level.fourthBeat),
        (Level.saltLine, Level.firstWash),
        (Level.firstWash, Level.saltWheel),
        (Level.firstDrops, Level.rainShadow),
        (Level.iceRaft, Level.calving),
        (Level.bankedFire, Level.longBurn),
      ]) {
        expect(lesson.number, lessThan(practice.number), reason: lesson.title);
      }
      expect(Level.afterglow.number, 99);
      expect(Level.lastCrossing.number, 100);
    },
  );

  test('old saves retain the same rooms after renumbering', () async {
    final settings = await GameSettings.load(store: _EarlierSave());
    expect(Level.values[3], Level.siphon);
    expect(Level.campaign[3], Level.corkLift);
    expect(Level.campaign[Level.siphon.number - 1].name, settings.lastLevel);
    expect(settings.record(Level.campaign[Level.siphon.number - 1])?.count, 2);
    expect(settings.record(Level.campaign[3]), isNull);
    expect(settings.completed, {Level.siphon, Level.otherDiamond});
  });

  testWidgets('Home opens one separate page for each group', (tester) async {
    Level? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LevelBook(
            levels: Level.campaign,
            attempts: const {},
            onOpen: (level) async => opened = level,
          ),
        ),
      ),
    );
    expect(find.text('All levels'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(25));
    expect(find.byType(ListTile), findsNothing);
    final cards = find.byType(Card);
    for (final i in [0, 2]) {
      final left = tester.getRect(cards.at(i));
      final right = tester.getRect(cards.at(i + 1));
      expect(left.top, right.top);
      expect(left.bottom, right.bottom);
      expect(left.right, lessThan(right.left));
    }
    expect(
      tester.getBottomLeft(cards.first).dy,
      lessThan(tester.getTopLeft(cards.at(2)).dy),
    );
    expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(25));
    expect(find.byType(ExpansionTile), findsNothing);
    final headings = [
      'Flame · 01–10',
      'Flame · 11–20',
      'Flame · 21–30',
      'Flame · 31–40',
      'Flame · 41–50',
      'Frost · 51–60',
      'Frost · 61–70',
      'Frost · 71–80',
      'Frost · 81–90',
      'Frost · 91–100',
      'Spark · 101–110',
      'Spark · 111–120',
      'Spark · 121–130',
      'Spark · 131–140',
      'Spark · 141–150',
      'Gale · 151–160',
      'Gale · 161–170',
      'Gale · 171–180',
      'Gale · 181–190',
      'Gale · 191–200',
      'Lodestone · 201–210',
      'Lodestone · 211–220',
      'Lodestone · 221–230',
      'Lodestone · 231–240',
      'Lodestone · 241–250',
    ];
    for (final (page, heading) in headings.indexed) {
      final rooms = Level.campaign.sublist(page * 10, page * 10 + 10);
      final first = rooms.first;
      final total = rooms.fold<int>(0, (sum, room) => sum + room.starCount);
      final box = find.ancestor(
        of: find.text(heading),
        matching: find.byType(Card),
      );
      expect(box, findsOneWidget);
      final title = switch (page) {
        1 => 'The Deepworks',
        7 => 'The Saltworks',
        _ => null,
      };
      if (title != null) {
        expect(
          find.descendant(of: box, matching: find.text(title)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: box, matching: find.text('0 / $total')),
        findsOneWidget,
      );
      final target = find.text(title ?? heading);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(find.byType(LevelBook), findsNothing);
      expect(find.text(heading), findsOneWidget);
      if (title != null) {
        expect(find.text(title).first.hitTestable(), findsOneWidget);
      }
      final rows = find.byType(ListTile);
      expect(rows, findsNWidgets(10));
      for (final (i, room) in rooms.indexed) {
        for (final label in [
          room.title,
          room.numberLabel,
          LevelBook.location(room),
        ]) {
          expect(
            find.descendant(of: rows.at(i), matching: find.text(label)),
            findsOneWidget,
          );
        }
        if (i > 0) {
          final gap =
              tester.getRect(rows.at(i)).top -
              tester.getRect(rows.at(i - 1)).bottom;
          expect(gap, closeTo(1, .01));
        }
      }
      expect(find.text(first.title).hitTestable(), findsOneWidget);
      final firstRoom = tester.getSemantics(find.text(first.title));
      final nextRoom = tester.getSemantics(find.text(rooms[1].title));
      expect(firstRoom, isSemantics(hasTapAction: true));
      expect(nextRoom, isSemantics(hasTapAction: true));
      expect(firstRoom.id, isNot(nextRoom.id));
      expect(
        tester.getBottomLeft(find.text(heading)).dy,
        lessThan(tester.getTopLeft(find.text(first.title)).dy),
      );
      await tester.tap(find.text(first.title));
      await tester.pumpAndSettle();
      expect(opened, first);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsNothing);
    }
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('only a full group gets a filled star on its box and page', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LevelBook(
            levels: Level.campaign,
            attempts: const {},
            record: (level) => level.number > 10
                ? null
                : level.starCount == 1
                ? const StarRecord()
                : StarRecord(
                    ingenuity: true,
                    discovery: true,
                    mastery: level.starCount == 4,
                  ),
            onOpen: (_) async {},
          ),
        ),
      ),
    );
    expect(find.text('26 / 26'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(24));
    await tester.tap(find.text('Flame · 01–10'));
    await tester.pumpAndSettle();
    expect(find.text('26 / 26'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(27));
    expect(find.byIcon(Icons.star_outline_rounded), findsNothing);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('restore and open a room in a group of 500 levels', (
    tester,
  ) async {
    final levels = List.filled(500, Level.kindling)..[486] = Level.lastGrain;
    Level? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LevelBook(
            levels: levels,
            initialLevel: Level.lastGrain,
            attempts: const {},
            onOpen: (level) async => opened = level,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flame · 01–10'));
    await tester.pumpAndSettle();
    expect(find.text(Level.lastGrain.title).hitTestable(), findsOneWidget);
    await tester.tap(find.text(Level.lastGrain.title));
    await tester.pumpAndSettle();
    expect(opened, Level.lastGrain);
    await tester.ensureVisible(find.text(Level.kindling.title).last);
    await tester.tap(find.text(Level.kindling.title).last);
    await tester.pumpAndSettle();
    expect(opened, Level.kindling);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets(
    'group totals and individual stars stay visible with large type',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LevelBook(
              levels: Level.campaign,
              attempts: const {},
              record: (level) => const {
                Level.kindling: StarRecord(),
                Level.corkLift: StarRecord(discovery: true),
              }[level],
              onOpen: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('3 / 26'), findsOneWidget);
      expect(
        find.bySemanticsLabel('The Ember Caves, Flame · 01–10, 3 of 26 stars'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(25));
      void checkStars() {
        final stars = tester.widgetList<Icon>(
          find.byWidgetPredicate(
            (w) =>
                w is Icon &&
                (w.icon == Icons.star_outline_rounded ||
                    w.icon == Icons.star_rounded),
          ),
        );
        expect(stars.map((star) => star.color), everyElement(StarIcon.gold));
      }

      checkStars();
      expect(find.byIcon(Icons.star_rounded), findsNothing);
      await tester.tap(find.text('Flame · 01–10'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 26'), findsOneWidget);
      checkStars();
      expect(
        find.bySemanticsLabel('Level 1, Kindling, The Ember Caves, complete'),
        findsOneWidget,
      );
      for (final (room, filled, empty) in [
        (Level.kindling, 1, 0),
        (Level.thinGlass, 0, 1),
        (Level.firstLight, 0, 3),
        (Level.corkLift, 2, 1),
      ]) {
        final row = find.widgetWithText(ListTile, room.title);
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: row, matching: find.byIcon(Icons.star_rounded)),
          findsNWidgets(filled),
        );
        expect(
          find.descendant(
            of: row,
            matching: find.byIcon(Icons.star_outline_rounded),
          ),
          findsNWidgets(empty),
        );
      }
    },
    variant: TargetPlatformVariant.mobile(),
  );
}
