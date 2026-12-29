import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/main.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Room prompt stays separate from star goals', (tester) async {
    const level = Level.undercroft;
    await tester.pumpWidget(
      GlyphApp(settings: GameSettings(lastLevel: level.name, tipMode: true)),
    );
    await tester.pumpAndSettle();
    for (final label in [LevelBook.group(level), level.title]) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text(level.mechanicLesson!.detail), findsOneWidget);
    final press = await tester.startGesture(
      tester.getCenter(find.bySemanticsLabel(RegExp('^Star goals,'))),
    );
    await tester.pump(const Duration(milliseconds: 850));
    expect(find.text('Star goals'), findsNothing);
    expect(find.byType(TutorialBubble), findsOneWidget);
    await press.up();
    await tester.pumpAndSettle();
    final detail = level.routeLesson!.prompt.detail;
    expect(find.text(detail), findsNothing);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text(detail), findsOneWidget);
    expect(find.bySemanticsLabel('Tips'), findsOneWidget);
    expect(find.byType(TutorialBubble), findsOneWidget);
    if (const bool.fromEnvironment('GLYPH_LESSON_PROOF')) {
      await tester.pump(const Duration(milliseconds: 500));
      debugPrint('GLYPH_TABLET_READY');
      await Future<void>.delayed(const Duration(seconds: 6));
    }
  });
}
