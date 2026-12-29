import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeData;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final level in [Level.leak, Level.wetFuse]) {
    testWidgets('${level.title} checks joined sign guidance', (tester) async {
      final attempt = Attempt(level);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(
            initial: attempt,
            settings: GameSettings(),
            onAttempt: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bubble = find.byType(TutorialBubble);
      final sign = find.descendant(of: bubble, matching: find.byType(Mark));
      expect(sign, findsNothing);
      expect(bubble, level == Level.leak ? findsOneWidget : findsNothing);
      if (level == Level.leak) {
        expect(find.text('Combine properties'), findsOneWidget);
      }
      expect(attempt.program, isEmpty);
      if (Platform.isIOS &&
          (level == Level.leak
              ? const bool.fromEnvironment('GLYPH_LEAK_PROOF')
              : const bool.fromEnvironment('GLYPH_LESSON_PROOF'))) {
        final name = level == Level.leak ? 'leak' : 'lesson';
        for (var i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final bytes = await binding.takeScreenshot(name);
        await File('${Directory.systemTemp.path}/glyph-$name.png')
            .writeAsBytes(bytes);
      }
      await tester.tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
      await tester.pumpAndSettle();
      expect(bubble, level == Level.leak ? findsOneWidget : findsNothing);
      if (level == Level.leak) {
        expect(tester.widget<Mark>(sign).slot, Property.wetFlammable);
      }
      expect(attempt.program, isEmpty);
    });
  }

  testWidgets('lava shows both Liquid and Hot before casting', (tester) async {
    final attempt = Attempt(Level.firstLight);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(
          initial: attempt,
          settings: GameSettings(),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.longPress(find.bySemanticsLabel('Left lava'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Liquid'), findsWidgets);
    expect(find.textContaining('Hot'), findsWidgets);
    if (Platform.isIOS && const bool.fromEnvironment('GLYPH_LESSON_PROOF')) {
      await tester.pump(const Duration(milliseconds: 450));
      final bytes = await binding.takeScreenshot('material');
      await File('${Directory.systemTemp.path}/glyph-material.png')
          .writeAsBytes(bytes);
    }
    expect(attempt.step, 0);
  });
}
