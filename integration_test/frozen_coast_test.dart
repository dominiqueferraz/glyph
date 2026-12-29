import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/main.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';

import 'playback.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final (level, lesson, operations, exit, captureBeat) in [
    (Level.firstRime, null, <List<String>>[], (0, 0), 63.0),
    (
      Level.firstRime,
      null,
      [
        ['Take', 'Liquid', 'Down'],
        ['Give', 'Liquid', 'Right'],
      ],
      (0, 0),
      0.0,
    ),
    (
      Level.firstRime,
      null,
      [
        ['Give', 'Liquid', 'Up'],
        ['Take', 'Meltable', 'Ahead'],
      ],
      (1, 0),
      30.5,
    ),
    (
      Level.firstRime,
      null,
      [
        ['Give', 'Liquid', 'Up'],
        ['Take', 'Meltable', 'Right'],
      ],
      (1, 0),
      12.5,
    ),
    (
      Level.coldSpark,
      null,
      [
        ['Give', 'Liquid', 'Down'],
        ['Take', 'Meltable', 'Up'],
      ],
      (0, -1),
      11.5,
    ),
    (
      Level.coldSpark,
      null,
      [
        ['Give', 'Liquid', 'Up'],
        ['Give', 'Liquid', 'Up'],
        ['Take', 'Liquid', 'Down'],
        ['Take', 'Liquid', 'Down'],
        ['Wait 3'],
        ['Wait 3'],
        ['Wait 3'],
        ['Wait 3'],
      ],
      (0, 0),
      5.5,
    ),
    (
      Level.twoWells,
      'Sinking granite',
      [
        ['Give', 'Liquid', 'Down left'],
        ['Give', 'Liquid', 'Down right'],
        ['Take', 'Meltable', 'Up'],
        ['Take', 'Meltable', 'Up'],
        ['Wait 3'],
        ['Wait 3'],
      ],
      (0, -1),
      2.5,
    ),
    (
      Level.foothold,
      'Split hull',
      [
        ['Give', 'Liquid', 'Up'],
        ['Give', 'Liquid', 'Left'],
        ['Take', 'Flammable', 'Right'],
        ['Take', 'Flammable', 'Right'],
        ['Take', 'Meltable', 'Right'],
        ['Push', 'Heavy', 'Left'],
      ],
      (1, 0),
      13.5,
    ),
    (
      Level.fourthBeat,
      'Thin margin',
      [
        ['Transfer', 'Hot', 'Meltable', 'Nearby'],
        ['Give', 'Liquid', 'Nearby'],
        ['Take', 'Meltable', 'Right'],
        ['Push', 'Loose or Heavy', 'Left'],
      ],
      (1, 0),
      6.3,
    ),
    (
      Level.letItSink,
      null,
      [
        ['Give', 'Liquid', 'Left'],
        ['Push', 'Loose or Heavy', 'Right'],
        ['Take', 'Meltable', 'Right'],
        ['Take', 'Meltable', 'Right'],
        ['Wait 2'],
      ],
      (1, 0),
      15.2,
    ),
    (
      Level.tradingPlaces,
      'Open water',
      [
        ['Give', 'Liquid', 'Up'],
        ['Take', 'Meltable', 'Ahead'],
      ],
      (1, 0),
      7.3,
    ),
    (
      Level.shortPool,
      'Hot channel',
      [
        ['Give', 'Liquid', 'Left'],
        ['Take', 'Meltable', 'Right'],
        ['Take', 'Flammable', 'Right'],
        ['Take', 'Flammable', 'Right'],
      ],
      (1, 0),
      16.2,
    ),
    (
      Level.borrowedFire,
      null,
      [
        ['Transfer', 'Hot', 'Meltable', 'Ahead'],
      ],
      (1, 0),
      7.5,
    ),
    (
      Level.breakwater,
      null,
      [
        ['Give', 'Liquid', 'Left'],
        ['Give', 'Liquid', 'Nearby'],
        ['Take', 'Meltable', 'Right'],
        ['Take', 'Meltable', 'Up'],
      ],
      (1, 0),
      12.5,
    ),
  ]) {
    final shortcut =
        level == Level.firstRime &&
        exit == (1, 0) &&
        operations.lastOrNull?.last == 'Right';
    final idle = operations.isEmpty;
    final overload = level == Level.firstRime && !idle && exit == (0, 0);
    final bubbles = level == Level.coldSpark && exit == (0, 0);
    testWidgets(
      overload
          ? 'First Rime stops taking cold at overload before the result appears'
          : bubbles
          ? 'Boil water under a shelf'
          : shortcut
          ? 'Cut through the wall in First Rime'
          : idle
          ? 'Linger in First Rime'
          : 'Play ${level.title} from Home',
      (tester) async {
        final settings = GameSettings(
          lastLevel: level.name,
          failureDelay: idle || bubbles
              ? FailureDelay.fiveSeconds
              : FailureDelay.oneSecond,
        );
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
          final bytes = await binding.takeScreenshot(name);
          await File('${Directory.systemTemp.path}/glyph-$name.png')
              .writeAsBytes(bytes, flush: true);
        }

        await tap(find.text(LevelBook.group(level)));
        if (level == Level.firstRime) await capture('frostBook');
        await tap(find.text(level.title));
        if (level.number % 50 == 1) await tap(find.text("Continue"));
        expect(find.text(level.numberLabel), findsOneWidget);
        if (lesson != null) expect(find.text(lesson), findsOneWidget);
        if (level == Level.firstRime) await capture('frostLesson');
        for (final (i, operation) in operations.indexed) {
          await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
          await tap(find.text('Assemble'));
          await tap(find.text(operation.first));
          for (var j = 1; j < operation.length - 1; j++) {
            await tap(find.text(operation[j]));
          }
          if (operation.length > 1) {
            await tap(
              const ['Nearby', 'Ahead'].contains(operation.last)
                  ? find.text(operation.last)
                  : find.bySemanticsLabel(operation.last),
            );
          }
          await tap(find.bySemanticsLabel('Confirm spell'));
        }
        final run = tester.widget<Chamber>(find.byType(Chamber)).attempt;
        Future<void> pauseAt(double beat) async {
          for (
            var i = 0;
            i < 1000 &&
                run.step < HeatEngine.beat * beat &&
                run.outcome == null;
            i++
          ) {
            await pumpPlayback(tester, run, 20);
          }
          await tester.tap(find.bySemanticsLabel('Pause'));
          await tester.pumpAndSettle();
        }

        // Keep the contact warning visible before the deadline.
        if (idle) await tap(find.text('1×'));
        if (idle) await tap(find.text('2×'));
        if (shortcut) {
          await capture('before');
          // The wall stays warm for just two beats. Give slower devices
          // time to render the first pulse before the next one melts it.
          for (final speed in ['1×', '2×', '4×', '¼×']) {
            await tap(find.text(speed));
          }
        }
        await tester.tap(find.bySemanticsLabel('Release Nib'));
        if (shortcut) {
          final wall = run.bodies.singleWhere(
            (b) => b.column == 5 && b.row == 5,
          );
          await pauseAt(5.3);
          expect(wall.solid, isTrue);
          expect(wall.received, greaterThan(0));
          await capture('warming');
          await tap(find.text('½×'));
          await tester.tap(find.bySemanticsLabel('Resume'));
        }
        if (overload) {
          await tester.pumpAndSettle();
          expect(run.step, 4 * HeatEngine.beat);
          expect(run.stallReason, StallReason.overload);
          expect(run.stoppedAtForecast, isFalse);
          expect(find.text('Too much cold.'), findsOneWidget);
          return;
        }
        await pauseAt(captureBeat);
        if (idle) {
          expect(run.chilling, isNotNull);
          expect(run.outcome, isNull);
        }
        if (bubbles) {
          expect(run.mist, hasLength(4));
          expect(run.waters.every((b) => b.gap == 0), isTrue);
          await capture('bubbles');
          await tester.tap(find.bySemanticsLabel('Resume'));
          for (var i = 0; i < 100 && run.mist.isNotEmpty; i++) {
            await pumpPlayback(tester, run, 20);
          }
          expect(run.mist, isEmpty);
          expect(
            run.waters.singleWhere((b) => b.column == 4 && b.row == 5).returned,
            4 * quanta,
          );
          await tester.tap(find.bySemanticsLabel('Pause'));
          await tester.pumpAndSettle();
          return;
        }
        if (shortcut) {
          expect(run.waters.any((b) => b.column == 5 && b.row == 5), isTrue);
          expect(run.x, inExclusiveRange(5, 6));
          expect(run.y, inExclusiveRange(5, 6));
        }
        await capture(
          idle
              ? 'contact'
              : shortcut
              ? 'breach'
              : level.name,
        );
        if (level == Level.firstRime && !idle && !shortcut) {
          expect(run.y, inExclusiveRange(1, 2));
        }
        await tester.tap(find.bySemanticsLabel('Resume'));
        if (shortcut) {
          await pauseAt(29.5);
          expect(run.waters.any((b) => b.column == 8 && b.row == 5), isTrue);
          expect(run.x, inExclusiveRange(8, 9));
          await capture('outerEdge');
          await tester.tap(find.bySemanticsLabel('Resume'));
        }
        for (var i = 0; i < 400 && run.outcome == null; i++) {
          await pumpPlayback(tester, run, 60);
        }
        if (idle) {
          expect(run.stallReason, StallReason.frozen);
          expect(settings.completed, isNot(contains(level)));
          await tester.pumpAndSettle();
          expect(find.textContaining('Nib froze in place'), findsWidgets);
          await capture('trapped');
          await tap(find.text('Edit glyph'));
          final fresh = tester.widget<Chamber>(find.byType(Chamber)).attempt;
          expect(fresh.step, 0);
          expect(fresh.outcome, isNull);
          expect(fresh.immersion, 0);
          expect(fresh.waters.map((b) => b.iceDepth), everyElement(0));
          return;
        }
        expect(run.outcome, Outcome.escaped);
        final port = run.escapedThrough!;
        expect((port.dx, port.dy), exit);
        expect(settings.completed, contains(level));
        await tester.pumpAndSettle();
      },
    );
  }
}
