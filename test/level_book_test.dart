import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'search and browse 500 levels without paging through all of them',
    (tester) async {
      final levels = List.filled(500, Level.kindling)..[486] = Level.siphon;
      Level? opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                LevelBook(
                  levels: levels,
                  initialLevel: Level.siphon,
                  attempts: const {},
                  onOpen: (level) => opened = level,
                  onSettings: () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> search(String text) async {
        await tester.enterText(find.byType(TextField), text);
        await tester.pumpAndSettle();
      }

      expect(find.text('485–488'), findsOneWidget);
      await tap(find.text('All levels'));
      await tap(find.text('01–25'));
      expect(find.text('01'), findsOneWidget);
      await search('no such name');
      expect(find.text('No matching levels'), findsOneWidget);
      await search('sIpHon');
      await tap(find.text('487'));
      expect(opened, Level.siphon);
      expect(find.text('485–488'), findsOneWidget);
      await tap(find.text('All levels'));
      await search('500');
      await tap(find.widgetWithText(ListTile, '500'));
      expect(find.text('497–500'), findsOneWidget);
      expect(opened, Level.kindling);
    },
    variant: TargetPlatformVariant.mobile(),
  );

  testWidgets('browse a longer book and open its final single room', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    Level? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              LevelBook(
                levels: [
                  for (int i = 0; i < 3; i++) ...Level.values.take(4),
                  Level.siphon,
                ],
                attempts: const {},
                records: const {Level.kindling: StarRecord()},
                onOpen: (level) => opened = level,
                onSettings: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    expect(find.text('01–04'), findsOneWidget);
    expect(find.text('05'), findsNothing);
    expect(
      find.bySemanticsLabel('Level 1, Kindling, complete'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    await tap(find.byTooltip('Next levels'));
    expect(find.text('05–08'), findsOneWidget);
    await tester.drag(find.text('First Light'), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(find.text('09–12'), findsOneWidget);
    await tap(find.byTooltip('Previous levels'));
    expect(find.text('05–08'), findsOneWidget);
    await tap(find.text('All levels'));
    await tester.enterText(find.byType(TextField), '13');
    await tester.pumpAndSettle();
    await tap(find.widgetWithText(ListTile, '13'));
    expect(find.text('12'), findsNothing);
    expect(find.text('14'), findsNothing);
    expect(opened, Level.siphon);
    opened = null;
    await tap(find.bySemanticsLabel('Level 13, The Siphon'));
    expect(opened, Level.siphon);
    await tap(find.byTooltip('Previous levels'));
    expect(find.text('09–12'), findsOneWidget);

    // Reflow without losing the current page.
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(find.text('09–12'), findsOneWidget);
    final first = tester.getRect(find.text('Kindling'));
    final second = tester.getRect(find.text('Thin Glass'));
    expect(second.top, greaterThan(first.bottom));
  }, variant: TargetPlatformVariant.mobile());
}
