import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/main.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final (level, lesson, operations, exit, captureBeat) in [
    (
      Level.plug,
      'Cork braid',
      [
        ['Pick up', 'Up'],
        ['Give', 'Flammable', 'Up'],
      ],
      (0, -1),
      1.5,
    ),
    (
      Level.overTheCrest,
      'Lamp wick',
      [
        ['Give', 'Meltable', 'Down'],
      ],
      (-1, 0),
      9,
    ),
    (
      Level.narrowLanding,
      'Falling wick',
      [
        ['Pick up', 'Down'],
        ['Push', 'Left'],
        ['Wait 1'],
        ['Drop'],
      ],
      (0, 1),
      2.5,
    ),
    (
      Level.conservatory,
      null,
      [
        ['Pick up', 'Up'],
        ['Push', 'Left'],
        ['Wait 2'],
        ['Drop'],
      ],
      (0, 1),
      7,
    ),
  ]) {
    testWidgets('Play ${level.title} from Home', (tester) async {
      final settings = GameSettings(lastLevel: level.name);
      await tester.pumpWidget(GlyphApp(settings: settings));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('The Wickworks'));
      await tester.tap(find.text('The Wickworks'));
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        await tester.tap(target.first);
        await tester.pumpAndSettle();
      }

      var converted = false;
      Future<void> capture(String name) async {
        if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
        if (Platform.isAndroid && !converted) {
          await binding.convertFlutterSurfaceToImage();
          converted = true;
          await tester.pump();
        }
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-$name.png')
            .writeAsBytes(bytes, flush: true);
      }

      await tap(find.text(level.title));
      expect(find.text(levelNumber(level.index)), findsOneWidget);
      if (lesson != null) expect(find.text(lesson), findsOneWidget);
      for (final (i, operation) in operations.indexed) {
        await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
        await tap(find.text('Assemble'));
        await tap(find.text(operation.first));
        if (operation.length == 3) await tap(find.text(operation[1]));
        if (operation.length > 1) {
          await tap(find.bySemanticsLabel(operation.last));
        }
        await tap(find.byTooltip('Confirm spell'));
      }
      final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      if (level == Level.conservatory) await capture('dryConservatory');
      await tester.tap(find.byTooltip('Release Pip'));
      for (final (beat, name) in [
        (captureBeat, level.name),
        if (level == Level.narrowLanding) (4.5, 'landed'),
      ]) {
        for (
          var i = 0;
          i < 250 && run.step < HeatEngine.beat * beat && run.outcome == null;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.tap(find.byTooltip('Pause'));
        await tester.pumpAndSettle();
        if (level == Level.narrowLanding) {
          final wick = run.bodies.singleWhere((b) => b.capillaryRate > 0);
          if (name == 'landed') {
            expect(wick.top, 7);
            expect(wick.falling, isFalse);
          } else {
            expect(wick.top, inExclusiveRange(6, 7));
            expect(wick.falling, isTrue);
          }
        }
        await capture(name);
        await tester.tap(find.byTooltip('Resume'));
      }
      for (var i = 0; i < 400 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(run.outcome, Outcome.escaped);
      final port = run.escapedThrough!;
      expect((port.dx, port.dy), exit);
      expect(settings.completed, contains(level));
      await tester.pumpAndSettle();
    });
  }
}
