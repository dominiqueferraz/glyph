import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/main.dart';
import 'package:glyph/shaft.dart';

void main() {
  testWidgets('the build flag selects the home screen', (tester) async {
    await tester.pumpWidget(const GlyphApp.fromBuild());
    await tester.pumpAndSettle();
    const enabled = bool.fromEnvironment('HOLLOW_CUBE');
    expect(find.text('Campaign'), enabled ? findsOneWidget : findsNothing);
    expect(find.text('Free levels'), enabled ? findsOneWidget : findsNothing);
    expect(find.byType(LevelBook), enabled ? findsNothing : findsOneWidget);
  });
  for (final enabled in [false, true]) {
    for (final (size, scale) in const [
      (Size(390, 844), 1.0),
      (Size(320, 568), 1.0),
      (Size(320, 568), 2.0),
      (Size(800, 600), 1.0),
    ]) {
      testWidgets('Home with Hollow Cube $enabled on $size at $scale×', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.view.padding = const FakeViewPadding(bottom: 34);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(GlyphApp(hollowCube: enabled));
        await tester.pumpAndSettle();
        final cover = find.byType(HomeCover);
        if (enabled) {
          expect(find.text('Campaign').hitTestable(), findsOneWidget);
          expect(find.text('Free levels'), findsOneWidget);
          if (scale == 1) {
            expect(find.text('Free levels').hitTestable(), findsOneWidget);
          }
        } else {
          expect(find.text('Campaign'), findsNothing);
          expect(find.byType(LevelBook), findsOneWidget);
        }
        final settings = find.bySemanticsLabel('Settings');
        final top = tester.getRect(cover);
        final button = tester.getRect(settings);
        expect(find.byIcon(Icons.search_rounded), findsNothing);
        expect(find.byType(TextField), findsNothing);
        expect(button.right, closeTo(size.width - 12, .01));
        expect(button.bottom, lessThan(top.center.dy));
        for (final (target, dy) in [(settings, -100.0), (cover, 100.0)]) {
          final gesture = await tester.startGesture(tester.getCenter(target));
          await gesture.moveBy(Offset(0, dy));
          await gesture.moveBy(Offset(0, dy));
          await tester.pump();
          expect(tester.getRect(cover), top);
          expect(tester.getRect(settings), button);
          await gesture.up();
          await tester.pumpAndSettle();
        }

        if (enabled) {
          expect(find.byType(LevelBook), findsNothing);
          await tester.ensureVisible(find.text('Free levels'));
          await tester.tap(find.text('Free levels'));
          await tester.pumpAndSettle();
          expect(cover, findsNothing);
        }
        for (final group in [
          for (final i in [0, 10, 20, 30, 40])
            LevelBook.group(Level.campaign[i]),
        ]) {
          final title = find.text(group);
          await tester.ensureVisible(title);
          await tester.pumpAndSettle();
          expect(title.hitTestable(), findsOneWidget);
          if (!enabled) {
            expect(tester.getRect(cover), top);
            expect(tester.getRect(settings), button);
          }
        }
      }, variant: TargetPlatformVariant.mobile());
    }
  }
  for (final (size, top, scale, height) in const [
    (Size(390, 844), 47.0, 1.0, 436.8),
    (Size(412, 915), 30.0, 1.0, 461.44),
    (Size(834, 1194), 24.0, 1.0, 620.88),
    (Size(320, 568), 20.0, 2.0, 221.52),
  ]) {
    testWidgets('launch artwork stays in place on $size at $scale×', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      tester.view.padding = FakeViewPadding(top: top);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const LaunchScreen());
      final hills = find.image(HomeCover.landscape);
      final mark = find.image(HomeCover.mark);
      final background = tester.getRect(hills);
      final title = tester.getRect(mark);
      expect(background.topLeft, Offset.zero);
      expect(background.width, size.width);
      expect(background.height, closeTo(height, .01));
      expect(title, background);
      expect(find.text(Level.firstLight.title), findsNothing);
      expect(find.bySemanticsLabel('Settings'), findsNothing);

      await tester.pumpWidget(const GlyphApp.fromBuild());
      await tester.pumpAndSettle();
      expect(tester.getRect(hills), background);
      expect(tester.getRect(mark), title);
      expect(find.bySemanticsLabel(gameTitle), findsOneWidget);
      expect(find.text(Level.firstLight.title), findsNothing);
      expect(
        find.byType(LevelBook),
        const bool.fromEnvironment('HOLLOW_CUBE')
            ? findsNothing
            : findsOneWidget,
      );
      final settings = find.bySemanticsLabel('Settings');
      expect(settings.hitTestable(), findsOneWidget);
      expect(tester.getTopRight(settings).dy, greaterThanOrEqualTo(top));
      expect(tester.getTopRight(settings).dx, closeTo(size.width - 12, .01));
    });
  }
}
