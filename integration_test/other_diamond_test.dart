import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/phase_painter.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('The Other Diamond thaws and ash lands on the intact pane', (
    tester,
  ) async {
    final run = Attempt(Level.otherDiamond, [
      const Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.meltable,
        reach: Spell.nearby,
      )),
      const Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.flammable,
        reach: Spell.ahead,
      )),
    ]);
    Future<void> showAt(int step, String name) async {
      while (run.outcome == null && run.step < step) {
        run.advance();
      }
      expect(run.outcome, isNull);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(
            initial: run,
            settings: GameSettings(lines: false),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
        await tester.pump(const Duration(milliseconds: 350));
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/diamond-$name.png')
            .writeAsBytes(bytes);
      }
    }

    await showAt(3 * HeatEngine.beat, 'solid');
    await showAt(5 * HeatEngine.beat, 'melt');
    Iterable<CustomPainter?> painters() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter);
    expect(painters().whereType<IcePainter>(), hasLength(1));
    final depths = painters().whereType<PoolPainter>().map((w) => w.depth);
    expect(depths, hasLength(3));
    expect(depths, everyElement(inExclusiveRange(0, 1 / 3)));
    await showAt(6 * HeatEngine.beat, 'pool');
    expect(painters().whereType<IcePainter>(), isEmpty);
    await showAt(10 * HeatEngine.hz, 'shower');
    await showAt(12 * HeatEngine.hz, 'ash');
    expect(run.deposits[(4, 4)]?.grains, greaterThan(0));
    expect(run.panes.single.solid, isTrue);

    await tester.longPress(find.bySemanticsLabel('Resume'));
    await tester.pumpAndSettle();
    final replay = tester.widget<Chamber>(find.byType(Chamber)).attempt;
    if (const bool.fromEnvironment('GLYPH_CAPTURE')) {
      debugPrint('Recording The Other Diamond');
      await tester.pump(const Duration(seconds: 2));
    }
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    for (var i = 0; i < 400 && replay.outcome == null; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(replay.outcome, Outcome.escaped);
    expect(replay.deposits[(4, 4)]?.grains, run.deposits[(4, 4)]?.grains);
  });
}
