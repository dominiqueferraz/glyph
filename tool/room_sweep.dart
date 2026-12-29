import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:material_ui/material_ui.dart';

import '../test/widget_test.dart' show screen;

void main() {
  for (final size in [const Size(320, 568), const Size(600, 500)]) {
    testWidgets('Campaign controls and lessons fit $size', (tester) async {
      screen(tester, size);
      final window = Offset.zero & size;
      for (final level in Level.campaign) {
        await tester.pumpWidget(
          MaterialApp(
            home: Room(
              key: ValueKey(level),
              initial: Attempt(level),
              settings: GameSettings(),
              onAttempt: (_) {},
            ),
          ),
        );
        final slots = find.bySemanticsLabel(RegExp('Edit glyph [0-9]'));
        expect(slots, findsNWidgets(level.slotCount), reason: level.name);
        for (var i = 0; i < level.slotCount; i++) {
          final rect = tester.getRect(slots.at(i));
          expect(window.intersect(rect), rect, reason: level.name);
        }
        final bubble = find.byType(TutorialBubble);
        if (bubble.evaluate().isNotEmpty) {
          final rect = tester.getRect(bubble);
          expect(window.intersect(rect), rect, reason: level.name);
          if (size.width < size.height) {
            expect(rect.height, lessThanOrEqualTo(60), reason: level.name);
          }
          expect(
            rect.overlaps(tester.getRect(slots.first)),
            isFalse,
            reason: level.name,
          );
        }
        expect(tester.takeException(), isNull, reason: level.name);
      }
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}
