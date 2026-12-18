import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/deepworks_test.dart' show marks;
import 'playback.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> capture(String name) async {
    if (!const bool.fromEnvironment('GLYPH_PROPERTY_PROOF') ||
        !Platform.isIOS) {
      return;
    }
    final bytes = await binding.takeScreenshot(name);
    await File('${Directory.systemTemp.path}/glyph-$name.png')
        .writeAsBytes(bytes);
  }

  for (final (level, strip, index) in [
    (Level.drawIn, 'Wx 2 Lr Qx', 0),
    (Level.wetFuse, 'THM THM THM GWx B', 3),
    (Level.falseTwin, 'PEx 1 3', 0),
    (Level.crossCurrent, 'GLu AM PWx', 2),
    (Level.roundAgain, 'Pl Pr Qx PHx Pl PHz', -1),
    (Level.shuttle, 'Cz Pl D Pr', -1),
  ]) {
    testWidgets('Play ${level.title} with material and route choices', (
      tester,
    ) async {
      final program = marks(strip);
      final settings = GameSettings();
      final initial = Attempt(level, [
        for (final (i, m) in program.indexed)
          if (i == index) const Inscription.empty() else m,
      ]);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(initial: initial, settings: settings, onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        await tester.tap(target.first);
        await tester.pumpAndSettle();
      }

      if (index >= 0) {
        final part = program[index].parts!;
        await tap(find.bySemanticsLabel(RegExp('Edit glyph ${index + 1}')));
        await tap(find.text('Assemble'));
        await tap(find.text(part.action!.label));
        if (part.action is PhysicalAction) {
          await tap(find.text('Optional'));
        }
        if (level != Level.drawIn) await tap(find.text(part.target!.label));
        await tap(
          part.reach == Spell.nearby
              ? find.text('Nearby')
              : find.bySemanticsLabel(part.reach!.reachLabel),
        );
        if (level == Level.drawIn || level == Level.wetFuse) {
          await capture(level.name);
        }
        await tap(find.byTooltip('Confirm spell'));
      }
      final a = tester.widget<Chamber>(find.byType(Chamber)).attempt;
      expect(
        a.marks.take(program.length).map((m) => m.parts),
        program.map((m) => m.parts),
      );
      await tester.tap(find.byTooltip('Release Nib'));
      for (var i = 0; i < 370 && a.outcome == null; i++) {
        await pumpPlayback(tester, a, 60);
      }
      expect(a.outcome, Outcome.escaped);
      if (level == Level.drawIn) expect(a.taken, greaterThan(0));
      if (level == Level.roundAgain) {
        expect(a.score(null)!.record.discovery, isTrue);
      }
      if (level == Level.shuttle) {
        expect(a.score(null)!.record.mastery, isTrue);
        await tester.pumpAndSettle();
        expect(find.text('Circle four squares by the braid'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 500));
        await capture(level.name);
      }
    });
  }
}
