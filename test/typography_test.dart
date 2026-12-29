import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/cavern.dart' show displayFont;
import 'package:glyph/main.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('app text stays free of middle dots', () {
    final dots = RegExp(
      r'[·•∙⋅]|\\u(?:00b7|2022|2219|22c5)',
      caseSensitive: false,
    );
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>();
    for (final file in sources) {
      if (!file.path.endsWith('.dart')) continue;
      expect(
        file.readAsStringSync().contains(dots),
        isFalse,
        reason: file.path,
      );
    }
  });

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
      await tap(find.text(LevelBook.group(room)));
      final name = style(room.title);
      final number = style(room.numberLabel);
      expect(name.fontFamily, displayFont);
      expect(number.fontFamily, isNull);
      expect(number.fontFeatures, contains(const FontFeature.tabularFigures()));

      await tester.ensureVisible(find.text(room.title));
      await tester.pumpAndSettle();
      await tap(find.text(room.title));
      expect(style(room.title), name);
      expect(style(room.numberLabel), number.copyWith(color: Colors.white));
      final badge = find
          .ancestor(
            of: find.text(room.numberLabel),
            matching: find.byWidgetPredicate(
              (w) => w is Container && w.decoration is BoxDecoration,
            ),
          )
          .first;
      final decoration =
          tester.widget<Container>(badge).decoration! as BoxDecoration;
      expect(decoration.shape, BoxShape.circle);
      final bounds = tester.getRect(badge);
      expect(bounds.width, bounds.height);
      expect(
        (tester.getCenter(find.text(room.numberLabel)) - bounds.center)
            .distance,
        lessThan(.01),
      );
      expect(decoration.border, isNotNull);
      expect(decoration.color, isNotNull);

      await tap(find.bySemanticsLabel(RegExp('^Star goals,')));
      final title = tester.widget<Text>(
        find.text('${room.numberLabel} The Siphon'),
      );
      final spans = (title.textSpan! as TextSpan).children!;
      expect(spans.first.style!.fontFamily, number.fontFamily);
      expect(spans.first.style!.fontSize, number.fontSize);
      expect(spans.first.style!.fontFeatures, number.fontFeatures);
      expect(spans.last.style!.fontFamily, name.fontFamily);
    },
    variant: TargetPlatformVariant.mobile(),
  );
}
