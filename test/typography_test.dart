import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart' show displayFont;
import 'package:glyph/main.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'room names and numbers keep their type across groups, play and goals',
    (tester) async {
      const room = Level.siphon;
      await tester.pumpWidget(
        GlyphApp(settings: GameSettings(completed: [room])),
      );
      await tester.pumpAndSettle();

      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      TextStyle style(String text) =>
          tester.widget<Text>(find.text(text)).style!;
      await tap(find.text('Tutorials'));
      final name = style(room.title);
      final number = style('04');
      expect(name.fontFamily, displayFont);
      expect(number.fontFamily, isNull);
      expect(number.fontFeatures, contains(const FontFeature.tabularFigures()));

      await tap(find.text(room.title));
      expect(style(room.title), name);
      expect(style('04'), number);

      await tap(find.byTooltip('Star goals'));
      final title = tester.widget<Text>(find.text('04 · The Siphon'));
      final spans = (title.textSpan! as TextSpan).children!;
      expect(spans.first.style!.fontFamily, number.fontFamily);
      expect(spans.first.style!.fontSize, number.fontSize);
      expect(spans.first.style!.fontFeatures, number.fontFeatures);
      expect(spans.last.style!.fontFamily, name.fontFamily);
    },
    variant: TargetPlatformVariant.mobile(),
  );
}
