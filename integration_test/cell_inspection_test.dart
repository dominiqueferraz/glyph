import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/inspection.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('hold a cell during playback without enabling debug mode', (
    tester,
  ) async {
    final run = Attempt(Level.firstLight, const [
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.flammable,
        reach: Spell.ahead,
      )),
    ]);
    while (run.step < 456 && run.outcome == null) {
      run.advance();
    }
    final settings = GameSettings();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: basalt),
        home: Room(initial: run, settings: settings, onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Resume'));
    await tester.pump();
    final target = find.bySemanticsLabel('Middle timber');
    final point = tester.getCenter(target);
    final touched = run.step;
    final before = inspectItem(run, run.fuel[1]);
    final finger = await tester.startGesture(point);
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();
    final stopped = run.step;
    expect(stopped, greaterThan(touched));
    expect(find.text('Middle timber'), findsOneWidget);
    expect(
      find.bySemanticsLabel("Heat now ${before.metrics['Heat now']}"),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Ignites at 12'), findsOneWidget);
    expect(find.bySemanticsLabel('Fuel left 100%'), findsOneWidget);
    expect(
      find.textContaining('${(touched * 1000 / HeatEngine.hz).round()} ms'),
      findsOneWidget,
    );
    await finger.up();
    if (const bool.fromEnvironment('GLYPH_CELL_SCREENSHOT')) {
      debugPrint('Cell properties ready');
      await tester.pump(const Duration(seconds: 5));
    }
    await tester.tap(find.widgetWithText(Tab, 'Details'));
    await tester.pumpAndSettle();
    expect(find.text('Connected squares'), findsOneWidget);
    await tester.tap(find.widgetWithText(Tab, 'Heat'));
    await tester.pumpAndSettle();
    expect(find.text('Glyphs this beat'), findsOneWidget);
    expect(find.text('Heat added'), findsOneWidget);
    expect(find.text('Heat removed'), findsOneWidget);
    expect(find.text('Contact with neighbours'), findsOneWidget);
    expect(run.step, stopped);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(settings.debug, isFalse);
    expect(find.byType(Inspector), findsNothing);
    expect(run.step, stopped);
    await tester.tap(find.byTooltip('Resume'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(run.step, greaterThan(stopped));
  });
}
