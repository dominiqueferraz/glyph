import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import '../test/deepworks_test.dart' show marks;
import '../test/salt_routes.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final entry in routes.entries) {
    final level = entry.key;
    testWidgets('Escape ${level.title}', (tester) async {
      final settings = GameSettings(lastLevel: level.name);
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        await tester.tap(target.first);
        await tester.pumpAndSettle();
      }

      if (level == Level.whiteMortar) {
        await tester.pumpWidget(GlyphApp(settings: settings));
        await tester.pumpAndSettle();
        await tap(find.text(LevelBook.group(level)));
        await tap(find.text(level.title));
        for (final (i, reach) in ['Left', 'Right', ''].indexed) {
          await tap(find.bySemanticsLabel(RegExp('Edit glyph ${i + 1}')));
          await tap(find.text('Assemble'));
          await tap(find.text(reach.isEmpty ? 'Drop' : 'Pick up'));
          if (reach.isNotEmpty) {
            await tap(find.text('Loose'));
            await tap(find.bySemanticsLabel(reach));
          }
          await tap(find.bySemanticsLabel('Confirm spell'));
        }
        for (final (slot, action, property) in [
          (4, 'Give', 'Liquid'),
          (5, 'Take', 'Meltable'),
        ]) {
          await tap(find.bySemanticsLabel(RegExp('Edit glyph $slot')));
          await tap(find.text('Assemble'));
          await tap(find.text(action));
          await tap(find.text(property));
          await tap(
            slot == 4 ? find.bySemanticsLabel('Left') : find.text('Ahead'),
          );
          await tap(find.bySemanticsLabel('Confirm spell'));
        }
        for (final (cell, reading) in [
          ('Brine (4, 1)', 'Solution saturation 100%'),
          ('Salt mortar (3, 2)', 'Dissolved 0%'),
        ]) {
          await tester.longPress(find.bySemanticsLabel(cell).hitTestable());
          await tester.pumpAndSettle();
          expect(find.text(cell), findsOneWidget);
          expect(find.bySemanticsLabel(reading), findsOneWidget);
          await tester.tap(find.bySemanticsLabel('Close'));
          await tester.pumpAndSettle();
        }
        if (const bool.fromEnvironment('GLYPH_SALTWORKS_SCREEN')) {
          final bytes = await binding.takeScreenshot('white-mortar');
          await File('${Directory.systemTemp.path}/white-mortar.png')
              .writeAsBytes(bytes);
        }
      } else {
        await tester.pumpWidget(
          MaterialApp(
            home: Room(
              settings: settings,
              initial: Attempt(
                level,
                marks(level == Level.motherLiquor ? lower : entry.value.$1),
              ),
              onAttempt: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
      }
      final a = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      expect(a.level, level);
      await tap(find.text('1×'));
      await tap(find.text('2×'));
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      for (var i = 0; i < 500 && a.outcome == null; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(a.outcome, Outcome.escaped);
      expect(settings.completed, contains(level));
      if (level == Level.motherLiquor) expect(a.escapedThrough!.dy, 1);
      await tester.pumpAndSettle();
    });
  }
}
