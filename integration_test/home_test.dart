import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/main.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('find a room and return to its group', (tester) async {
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

    final settings = GameSettings(
      completed: [Level.kindling, Level.thinGlass, Level.firstLight],
    );
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    final cover = find.byType(HomeCover);
    final beforeDrag = tester.getRect(cover);
    final drag = await tester.startGesture(tester.getCenter(cover));
    await drag.moveBy(const Offset(0, 40));
    await drag.moveBy(const Offset(0, 120));
    await tester.pump();
    expect(tester.getRect(cover), beforeDrag);
    await drag.up();
    await tester.pumpAndSettle();
    await capture('home');
    expect(find.byIcon(Icons.search_rounded), findsNothing);
    final settingsButton = find.bySemanticsLabel('Settings');
    final gear = tester.getRect(settingsButton);
    final inset = MediaQuery.paddingOf(tester.element(cover)).right;
    expect(gear.right, closeTo(beforeDrag.right - inset - 12, .01));
    expect(gear.bottom, lessThan(beforeDrag.center.dy));
    expect(find.text('3 / 26'), findsOneWidget);
    final last = Level.campaign.last;
    expect(find.text(LevelBook.group(Level.kindling)), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    await tap(find.text(LevelBook.group(Level.kindling)));
    expect(find.byType(HomeCover), findsNothing);
    expect(find.byType(ListTile), findsNWidgets(10));
    expect(find.text('3 / 26'), findsOneWidget);
    await capture('tutorials');
    await tap(find.text('Kindling'));
    await tap(find.text('Kindling'));
    expect(find.text(LevelBook.group(Level.kindling)), findsOneWidget);
    await tap(find.bySemanticsLabel('Back'));
    expect(find.byType(ListTile), findsNothing);
    await tap(find.text(LevelBook.group(last)));
    await tap(find.widgetWithText(ListTile, last.title));
    expect(tester.widget<Chamber>(find.byType(Chamber)).attempt.level, last);
    await tap(find.text(last.title));
    expect(settings.lastLevel, last.name);
    await capture('returned');
    expect(find.text(LevelBook.group(last)), findsOneWidget);
    expect(
      find.widgetWithText(ListTile, last.title).hitTestable(),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Level ${last.number}, ${last.title}, ${LevelBook.location(last)}',
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();
    expect(find.text(last.title), findsNothing);
    await tap(find.text(LevelBook.group(last)));
    expect(
      find.widgetWithText(ListTile, last.title).hitTestable(),
      findsOneWidget,
    );
    await capture('restored');
    await tap(find.bySemanticsLabel('Back'));

    await tap(find.bySemanticsLabel('Settings'));
    expect(settings.failureDelay, FailureDelay.oneSecond);
    await tap(find.text('After 1s'));
    await tap(find.text('Immediately').last);
    expect(settings.failureDelay, FailureDelay.immediate);
    await tap(find.text('Immediately'));
    await tap(find.text('After 5s').last);
    expect(settings.failureDelay, FailureDelay.fiveSeconds);
    await tap(find.text('After 5s'));
    await tap(find.text('Until Loop').last);
    expect(settings.failureDelay, FailureDelay.untilLoop);
    await capture('settings');
    await tap(find.text('Reset levels'));
    await capture('reset');
    await tap(find.widgetWithText(TextButton, 'Reset levels'));
    expect(settings.lastLevel, isNull);
    expect(settings.failureDelay, FailureDelay.untilLoop);
    expect(find.text('0 / 26').hitTestable(), findsOneWidget);
    await tap(find.text(LevelBook.group(Level.kindling)));
    await tap(find.text(Level.kindling.title));
    expect(find.text('Build a glyph'), findsOneWidget);
    await capture('tutorial');
    await tap(find.text(Level.kindling.title));

    await tap(find.bySemanticsLabel('Back'));
    expect(tester.getRect(settingsButton), gear);
    await capture('reset-home');
  });
}
