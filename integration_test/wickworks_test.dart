import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/level_book.dart';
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
        ['Pick up', 'Loose', 'Up'],
        ['Give', 'Flammable', 'Ahead'],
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
        ['Pick up', 'Loose', 'Down'],
        ['Push', 'Loose or Heavy', 'Left'],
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
        ['Pick up', 'Loose', 'Up'],
        ['Push', 'Loose or Heavy', 'Left'],
        ['Wait 2'],
        ['Drop'],
        ['Give', 'Meltable', 'Down'],
      ],
      (0, 1),
      7,
    ),
    (
      Level.firstDraw,
      'Flax thread',
      [
        ['Pick up', 'Loose', 'Left'],
        ['Drop'],
      ],
      (0, 1),
      6.5,
    ),
    (
      Level.pump,
      null,
      [
        ['Pick up', 'Loose', 'Down left'],
        ['Push', 'Loose or Heavy', 'Right'],
        ['Push', 'Loose or Heavy', 'Right'],
        ['Wait 3'],
        ['Wait 3'],
        ['Drop'],
      ],
      (1, 0),
      43.5,
    ),
    (
      Level.returnFlame,
      'Resin knot',
      [
        ['Give', 'Flammable', 'Up right'],
        ['Give', 'Flammable', 'Up right'],
        ['Transfer', 'Flammable', 'Flammable', 'Right'],
      ],
      (1, 0),
      4.5,
    ),
    (
      Level.chimney,
      null,
      [
        ['Give', 'Flammable', 'Down'],
        ['Give', 'Flammable', 'Down'],
        ['Transfer', 'Hot', 'Meltable', 'Ahead'],
      ],
      (0, -1),
      6.5,
    ),
    (
      Level.dryWell,
      null,
      [
        ['Give', 'Flammable', 'Up'],
        ['Give', 'Flammable', 'Up'],
        ['Transfer', 'Hot', 'Meltable', 'Ahead'],
        ['Pick up', 'Loose', 'Left'],
        ['Drop'],
      ],
      (0, 1),
      5.5,
    ),
    (
      Level.pendulum,
      null,
      [
        ['Pick up', 'Loose', 'Down left'],
        ['Give', 'Meltable', 'Nearby'],
        ['Push', 'Loose or Heavy', 'Right'],
        ['Push', 'Loose or Heavy', 'Right'],
        ['Wait 3'],
        ['Wait 3'],
        ['Drop'],
        ['Transfer', 'Hot', 'Meltable', 'Ahead'],
      ],
      (0, -1),
      44.5,
    ),
    (
      Level.rekindling,
      null,
      [
        ['Give', 'Flammable', 'Down'],
        ['Give', 'Flammable', 'Down'],
        ['Transfer', 'Hot', 'Meltable', 'Ahead'],
        ['Pick up', 'Loose', 'Right'],
        ['Pick up', 'Loose', 'Down right'],
        ['Drop'],
        ['Transfer', 'Hot', 'Flammable', 'Ahead'],
        ['Give', 'Flammable', 'Ahead'],
      ],
      (0, -1),
      5.5,
    ),
  ]) {
    testWidgets('Play ${level.title} from Home', (tester) async {
      final settings = GameSettings(lastLevel: level.name);
      await tester.pumpWidget(GlyphApp(settings: settings));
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
        await tester.pump(const Duration(milliseconds: 250));
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-$name.png')
            .writeAsBytes(bytes, flush: true);
      }

      await tap(find.text(LevelBook.group(level)));
      if (level == Level.dryWell) await capture('kilnsBook');
      await tap(find.text(level.title));
      expect(find.text(level.numberLabel), findsOneWidget);
      if (lesson != null) expect(find.text(lesson), findsOneWidget);
      if (level == Level.firstDraw) await capture('flaxLesson');
      for (final (i, operation) in operations.indexed) {
        await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
        if (i == 7) await capture('${level.name}Draw');
        await tap(find.text('Assemble'));
        await tap(find.text(operation.first));
        for (var j = 1; j < operation.length - 1; j++) {
          await tap(find.text(operation[j]));
        }
        if (operation.length > 1) {
          await tap(
            operation.last == 'Ahead' || operation.last == 'Nearby'
                ? find.text(operation.last)
                : find.bySemanticsLabel(operation.last),
          );
        }
        if (i == 7) await capture('${level.name}Editor');
        await tap(find.bySemanticsLabel('Confirm spell'));
      }
      final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      if (level.slotCount == 8) {
        expect(run.program, hasLength(8));
        final last = find.bySemanticsLabel(RegExp('Edit glyph 8'));
        final bounds = tester.getRect(last);
        await tap(last);
        expect(
          tester.getRect(find.bySemanticsLabel('Close glyph editor')),
          bounds,
        );
        await tap(find.bySemanticsLabel('Erase glyph'));
        await tap(find.bySemanticsLabel('Cancel changes').last);
        expect(tester.widget<Chamber>(find.byType(Chamber)).attempt, same(run));
        await capture('${level.name}Ready');
      }
      if (level == Level.conservatory) await capture('dryConservatory');
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      for (final (beat, name) in [
        (captureBeat, level.name),
        if (level == Level.narrowLanding) (4.5, 'landed'),
        if (level == Level.rekindling) (73.0, 'lastTimber'),
        if (level == Level.dryWell) (53.0, 'dryWellWater'),
      ]) {
        for (
          var i = 0;
          i < 1000 && run.step < HeatEngine.beat * beat && run.outcome == null;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.tap(find.bySemanticsLabel('Pause'));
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
        await tester.tap(find.bySemanticsLabel('Resume'));
      }
      for (var i = 0; i < 400 && run.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(run.outcome, Outcome.escaped);
      final port = run.escapedThrough!;
      expect((port.dx, port.dy), exit);
      expect(settings.completed, contains(level));
      await tester.pumpAndSettle();
      if (level.slotCount == 8) {
        expect(settings.record(level)!.count, 2);
        expect(
          find.text(
            level == Level.pendulum
                ? 'Escape without Wait'
                : 'Take heat from the upper iron',
          ),
          findsOneWidget,
        );
        await capture('${level.name}Stars');
      }
    });
  }
}
