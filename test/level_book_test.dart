import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/completion_mark.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Home opens one separate page for each group', (tester) async {
    Level? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LevelBook(
            levels: Level.values,
            attempts: const {},
            onOpen: (level) async => opened = level,
          ),
        ),
      ),
    );
    expect(find.text('All levels'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(Card), findsNWidgets(11));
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
    expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(11));
    expect(find.text('0 / 10'), findsOneWidget);
    expect(find.text('0 / 8'), findsOneWidget);
    expect(find.text('0 / 32'), findsNWidgets(2));
    expect(find.text('0 / 44'), findsOneWidget);
    expect(find.text('0 / 31'), findsNWidgets(4));
    expect(find.text('0 / 39'), findsOneWidget);
    expect(find.text('0 / 30'), findsOneWidget);
    expect(find.byType(ExpansionTile), findsNothing);
    for (final (heading, first, last) in [
      ('Tutorials', Level.kindling, Level.siphon),
      ('The Thaw', Level.frozenSill, Level.threeChimneys),
      ('The Deepworks', Level.corkLift, Level.cathedral),
      ('The Wickworks', Level.plug, Level.conservatory),
      ('The Kilns', Level.firstDraw, Level.rekindling),
      ('The Frozen Coast', Level.firstRime, Level.breakwater),
      ('The Tide Caves', Level.buoyancy, Level.undertow),
      ('The Saltworks', Level.saltLine, Level.motherLiquor),
      ('The Hanging Glacier', Level.firstDrops, Level.icefall),
      ('The Thermal Divide', Level.bankedFire, Level.lastCrossing),
      ('The Copper Orchard', Level.openCircuit, Level.theRelay),
    ]) {
      await tester.ensureVisible(find.text(heading));
      await tester.pumpAndSettle();
      final box = find.ancestor(
        of: find.text(heading),
        matching: find.byType(Card),
      );
      expect(box, findsOneWidget);
      await tester.tap(find.text(heading));
      await tester.pumpAndSettle();
      expect(find.byType(LevelBook), findsNothing);
      expect(find.text(heading), findsOneWidget);
      final rows = find.byType(ListTile);
      final count = last.index - first.index + 1;
      expect(rows, findsNWidgets(count));
      for (var i = 0; i < count; i++) {
        final title = Level.values[first.index + i].title;
        expect(
          find.descendant(of: rows.at(i), matching: find.text(title)),
          findsOneWidget,
        );
        if (i > 0) {
          final gap =
              tester.getRect(rows.at(i)).top -
              tester.getRect(rows.at(i - 1)).bottom;
          final setting = Level.values[first.index + i].coast;
          if (setting != null &&
              setting != Level.values[first.index + i - 1].coast) {
            final heading = tester.getRect(find.text(setting.title));
            expect(
              heading.top,
              greaterThan(tester.getRect(rows.at(i - 1)).bottom),
            );
            expect(heading.bottom, lessThan(tester.getRect(rows.at(i)).top));
          } else {
            expect(gap, closeTo(1, .01));
          }
        }
      }
      expect(find.text(first.title).hitTestable(), findsOneWidget);
      final firstRoom = tester.getSemantics(find.text(first.title));
      final nextRoom = tester.getSemantics(
        find.text(Level.values[first.index + 1].title),
      );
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
            levels: Level.values,
            attempts: const {},
            record: (level) => level.index > Level.siphon.index
                ? null
                : level.starCount == 1
                ? const StarRecord()
                : const StarRecord(ingenuity: true, discovery: true),
            onOpen: (_) async {},
          ),
        ),
      ),
    );
    expect(find.text('8 / 8'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(10));
    await tester.tap(find.text('Tutorials'));
    await tester.pumpAndSettle();
    expect(find.text('8 / 8'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(9));
    expect(find.byIcon(Icons.star_outline_rounded), findsNothing);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('restore and open a room in a group of 500 levels', (
    tester,
  ) async {
    final levels = List.filled(500, Level.kindling)..[486] = Level.siphon;
    Level? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LevelBook(
            levels: levels,
            initialLevel: Level.siphon,
            attempts: const {},
            onOpen: (level) async => opened = level,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tutorials'));
    await tester.pumpAndSettle();
    expect(find.text('487').hitTestable(), findsOneWidget);
    await tester.tap(find.text('487'));
    await tester.pumpAndSettle();
    expect(opened, Level.siphon);
    await tester.ensureVisible(find.text('500'));
    await tester.tap(find.text('500'));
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
              levels: Level.values,
              attempts: const {},
              record: (level) => const {
                Level.kindling: StarRecord(),
                Level.siphon: StarRecord(discovery: true),
              }[level],
              onOpen: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('3 / 8'), findsOneWidget);
      expect(find.bySemanticsLabel('Tutorials, 3 of 8 stars'), findsOneWidget);
      expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(11));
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
      await tester.tap(find.text('Tutorials'));
      await tester.pumpAndSettle();
      expect(find.text('3 / 8'), findsOneWidget);
      checkStars();
      expect(
        find.bySemanticsLabel('Level 1, Kindling, complete'),
        findsOneWidget,
      );
      for (final (room, filled, empty) in [
        (Level.kindling, 1, 0),
        (Level.thinGlass, 0, 1),
        (Level.firstLight, 0, 3),
        (Level.siphon, 2, 1),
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
