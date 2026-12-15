import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/main.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('find a room and return to its page', (tester) async {
    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      await tester.pump(const Duration(milliseconds: 450));
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/book-$name.png')
          .writeAsBytes(bytes);
    }

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final settings = GameSettings();
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    final cover = find.byType(HomeCover);
    final beforeDrag = tester.getRect(cover);
    final drag = await tester.startGesture(tester.getCenter(cover));
    await drag.moveBy(const Offset(0, 40));
    await drag.moveBy(const Offset(0, 120));
    await tester.pump();
    expect(tester.getRect(cover), beforeDrag);
    await capture('home');
    await drag.up();
    await tester.pumpAndSettle();
    final theme = Theme.of(tester.element(find.byType(LevelBook)));
    if (Level.values.length > 4) {
      await tap(find.byTooltip('Next levels'));
      await capture('browse');
      final last = Level.values.last;
      await tap(find.text('All levels'));
      await capture('index');
      await tester.enterText(find.byType(TextField), last.title);
      await tester.pumpAndSettle();
      await tap(find.widgetWithText(ListTile, last.title));
      expect(tester.widget<Chamber>(find.byType(Chamber)).attempt.level, last);
      await tap(find.text(last.title));
      expect(settings.lastLevel, last.name);
      expect(
        find.bySemanticsLabel('Level ${Level.values.length}, ${last.title}'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(GlyphApp(settings: settings));
      await tester.pumpAndSettle();
      expect(find.text(last.title), findsOneWidget);

      await tap(find.byTooltip('Settings'));
      await capture('settings');
      await tap(find.text('Reset levels'));
      await capture('reset');
      await tap(find.widgetWithText(TextButton, 'Reset levels'));
      expect(settings.lastLevel, isNull);
      expect(find.text('01–04'), findsOneWidget);
      await tap(find.text(Level.kindling.title));
      expect(find.text('Add a glyph'), findsOneWidget);
      await capture('tutorial');
      await tap(find.text(Level.kindling.title));
    }

    // Stress the picker without adding placeholder rooms to the game.
    final levels = List.generate(
      500,
      (index) => Level.values[index % Level.values.length],
    );
    Level? selected;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: HomeScreen(
          child: LevelBook(
            levels: levels,
            attempts: const {},
            onOpen: (level) => selected = level,
            onSettings: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    double settingsX() => tester.getCenter(find.byTooltip('Settings')).dx;
    final before = settingsX();
    await tap(find.text('All levels'));
    await capture('ranges');
    await tester.enterText(find.byType(TextField), '487');
    await tester.pumpAndSettle();
    await capture('search');
    await tap(find.widgetWithText(ListTile, '487'));
    expect(selected, levels[486]);
    expect(find.text('485–488'), findsOneWidget);
    expect(settingsX(), before);
    await capture('jump');
    await tap(find.byTooltip('Next levels'));
    expect(find.text('489–492'), findsOneWidget);
  });
}
