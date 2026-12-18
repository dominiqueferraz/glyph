import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/main.dart';
import 'package:glyph/recognizer.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeData;

import '../test/freehand.dart';
import 'drawing_test.dart' show drawStroke;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  Future<void> capture(String name) async {
    if (!Platform.isIOS ||
        !const bool.fromEnvironment('GLYPH_PROPERTY_PROOF')) {
      return;
    }
    final bytes = await binding.takeScreenshot(name);
    await File('${Directory.systemTemp.path}/glyph-$name.png')
        .writeAsBytes(bytes);
  }

  testWidgets('Flame opens with rooms from several locations', (tester) async {
    await tester.pumpWidget(GlyphApp(settings: GameSettings()));
    await tester.pumpAndSettle();
    final page = find.text('Flame · 01–10');
    await tester.ensureVisible(page);
    await tester.pumpAndSettle();
    await tester.tap(page);
    await tester.pumpAndSettle();
    final locations = Level.campaign.take(10).map(LevelBook.location).toSet();
    expect(locations.length, greaterThan(1));
    for (final name in locations) {
      expect(find.text(name), findsWidgets);
    }
    await capture('locations');
  });

  for (final mode in ['Draw', 'Assemble', 'Transfer']) {
    testWidgets('Wet Fuse · $mode reads the material pair', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(
            initial: Attempt(Level.wetFuse),
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        await tester.tap(target.first);
        await tester.pumpAndSettle();
      }

      await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      final transfer = mode == 'Transfer';
      if (mode == 'Assemble') {
        for (final label in [
          'Assemble',
          'Give',
          Property.wetFlammable.label,
          'Ahead',
        ]) {
          await tap(find.text(label));
        }
      } else {
        await drawStroke(tester, transferAhead[GlyphStroke.ahead]!);
        await drawStroke(
          tester,
          transfer
              ? transferAhead[GlyphStroke.transfer]!
              : [
                  for (final p in liquidAhead[GlyphStroke.give]!)
                    p * .65 - const Offset(0, 36),
                ],
        );
        await drawStroke(tester, transferAhead[GlyphStroke.flammable]!);
        Future<void> drop(double shift) => drawStroke(tester, [
          for (final p in transferAhead[GlyphStroke.liquid]!)
            p - Offset(shift, 0),
        ]);
        await drop(transfer ? 60 : 110);
        expect(
          find.text(
            transfer
                ? 'Separate the two properties'
                : 'Touch the drop to the peaks',
          ),
          findsWidgets,
        );
        await tap(find.byTooltip('Undo'));
        await drop(transfer ? 110 : 60);
        expect(
          find.text(
            transfer ? 'Liquid → Flammable' : Property.wetFlammable.label,
          ),
          findsWidgets,
        );
      }
      await capture(mode.toLowerCase());
      await tap(find.byTooltip('Confirm spell'));
      final parts = tester
          .widget<Chamber>(find.byType(Chamber))
          .attempt
          .marks
          .first
          .parts!;
      expect(parts.action, transfer ? HeatAction.transfer : HeatAction.give);
      expect(parts.source, transfer ? Property.liquid : null);
      expect(
        parts.target,
        transfer ? Property.flammable : Property.wetFlammable,
      );
      expect(parts.reach, Spell.ahead);
    });
  }
}
