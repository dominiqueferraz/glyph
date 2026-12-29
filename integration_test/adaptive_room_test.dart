import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/drawing_pad.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/main.dart';
import 'package:glyph/room_layout.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('edit, run and inspect a level in the current window', (
    tester,
  ) async {
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const GlyphApp());
    await tester.pumpAndSettle();
    void checkHeader() {
      final help = tester.getRect(find.bySemanticsLabel('How to Play').hitTestable());
      final settings = tester.getRect(find.bySemanticsLabel('Settings').hitTestable());
      expect(settings.left, closeTo(help.right, .01));
      expect(settings.center.dy, closeTo(help.center.dy, .01));
    }

    checkHeader();
    await tap(find.text(LevelBook.group(Level.firstLight)));
    await tap(find.text(Level.firstLight.title));
    final board = find.byType(Chamber);
    final frame = tester.getRect(board);
    final media = MediaQueryData.fromView(tester.view);
    final usable = media.viewPadding.deflateSize(media.size);
    final wide = RoomLayout(media).split;
    debugPrint('Window ${media.size}, usable $usable, level $frame');
    void check(Finder target) {
      expect(tester.getRect(board), frame);
      if (wide) {
        final rect = tester.getRect(target);
        expect(rect.left, greaterThanOrEqualTo(frame.right));
      } else {
        expect(frame.width, closeTo(media.size.width, .01));
      }
    }

    final slot = find.bySemanticsLabel(RegExp('Edit glyph 1'));
    checkHeader();
    final erase = tester.getRect(find.bySemanticsLabel('Erase all glyphs'));
    final play = tester.getRect(find.bySemanticsLabel('Release Nib'));
    expect(erase.right, lessThan(play.left));
    expect(erase.center.dy, closeTo(play.center.dy, .01));
    check(slot);
    if (!wide) {
      expect(tester.getRect(slot).top, greaterThanOrEqualTo(frame.bottom));
    }
    if (const bool.fromEnvironment('GLYPH_ROOM_PREVIEW')) {
      debugPrint('Room ready');
      await tester.pump(const Duration(seconds: 12));
    }
    await tap(slot);
    checkHeader();
    expect(find.bySemanticsLabel('Erase all glyphs').hitTestable(), findsNothing);
    check(find.byType(DrawingPad));
    await tap(find.text('Assemble'));
    await tap(find.text('Transfer'));
    await tap(find.text('Hot'));
    await tap(find.text('Flammable'));
    await tap(find.text('Nearby'));
    check(find.byType(Editor));
    if (const bool.fromEnvironment('GLYPH_PANEL_PREVIEW')) {
      debugPrint('Panel ready');
      await tester.pump(const Duration(seconds: 12));
    }
    await tester.longPress(find.bySemanticsLabel('Middle timber'));
    await tester.pumpAndSettle();
    check(find.text('Middle timber'));
    await tap(find.bySemanticsLabel('Browse objects'));
    await tap(find.text('Nib'));
    check(find.text('Nib'));
    if (const bool.fromEnvironment('GLYPH_INSPECTION_PREVIEW')) {
      debugPrint('Inspection ready');
      await tester.pump(const Duration(seconds: 12));
    }
    await tap(find.bySemanticsLabel('Close'));
    check(find.byType(Editor));
    await tap(find.bySemanticsLabel('Confirm spell'));
    check(find.bySemanticsLabel('Release Nib'));
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    final run = tester.widget<Chamber>(board).attempt;
    expect(run.step, greaterThan(0));
    final paused = run.step;
    await tester.longPress(find.bySemanticsLabel('Middle timber'));
    await tester.pumpAndSettle();
    check(find.text('Middle timber'));
    await tap(find.bySemanticsLabel('Close'));
    expect(run.step, paused);
    check(find.bySemanticsLabel('Resume'));
  });
}
