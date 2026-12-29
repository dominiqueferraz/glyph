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
  testWidgets('Room prompt and long-press label', (tester) async {
    const level = Level.saltLace;
    await tester.pumpWidget(
      GlyphApp(settings: GameSettings(lastLevel: level.name)),
    );
    await tester.pumpAndSettle();
    for (final label in [LevelBook.group(level), level.title]) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text(level.materialLesson!.detail), findsOneWidget);
    final press = await tester.startGesture(
      tester.getCenter(find.byTooltip('Star goals')),
    );
    await tester.pump(const Duration(milliseconds: 850));
    expect(find.text('Star goals'), findsOneWidget);
    expect(
      tester
          .getRect(find.text('Star goals'))
          .overlaps(tester.getRect(find.byType(TutorialBubble))),
      isFalse,
    );
    await press.up();
    await tester.pumpAndSettle();
  });
}
