import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/hollow_cube.dart';
import 'package:glyph/level_book.dart';
import 'package:glyph/main.dart';
import 'package:glyph/settings.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const enabled = bool.fromEnvironment('HOLLOW_CUBE');
  testWidgets(
    enabled
        ? 'play both campaign rooms without changing Free levels'
        : 'standard Home opens the level list directly',
    (tester) async {
      final settings = GameSettings();
      final before = settings.lastLevel;
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> proof(String name) async {
        if (const bool.fromEnvironment('HOLLOW_PROOF')) {
          debugPrint('Ready for $name');
          await tester.pump(const Duration(seconds: 6));
        }
      }

      Future<void> play(String name, String destination) async {
        expect(find.text(name), findsOneWidget);
        if (name == 'North Door') await proof(name);
        await tester.tap(find.bySemanticsLabel('Release Nib'));
        for (
          int i = 0;
          i < 300 && find.text(destination).evaluate().isEmpty;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        if (name == 'Vestibule') {
          expect(find.textContaining('other end of the shoot'), findsOneWidget);
          await proof('Crossing');
          await tap(find.text('Back to Vestibule'));
          await proof('Open');
          await tap(find.bySemanticsLabel('North, North Door, open'));
          await tap(find.bySemanticsLabel('South, Vestibule, open'));
          expect(
            find.bySemanticsLabel('South, Crossing, open'),
            findsOneWidget,
          );
          await tap(find.bySemanticsLabel('East, Map Stair, open'));
          expect(find.text('East, Map Stair'), findsOneWidget);
          expect(find.textContaining('copper fruit'), findsOneWidget);
          await tap(find.bySemanticsLabel('Close'));
          await tap(find.bySemanticsLabel('Home'));
          return;
        }
        await tap(find.text(destination));
      }

      await tester.pumpWidget(GlyphApp.fromBuild(settings: settings));
      await tester.pumpAndSettle();
      if (enabled) {
        final context = tester.element(find.byType(HomeOptions));
        await Future.wait([
          precacheImage(HomeOptions.campaignArt, context),
          precacheImage(HomeOptions.freeArt, context),
        ]);
        await tester.pumpAndSettle();
      }
      await proof('Home');
      if (!enabled) {
        expect(find.byType(LevelBook), findsOneWidget);
        expect(find.text('Campaign'), findsNothing);
        expect(find.text('Free levels'), findsNothing);
        return;
      }
      await tap(find.text('Campaign'));
      for (int i = 0; i < 4; i++) {
        await tap(find.bySemanticsLabel('Next page'));
      }
      await tap(find.bySemanticsLabel('Enter North Door'));
      await play('North Door', 'Vestibule');
      await proof('Closed');
      await tap(find.bySemanticsLabel('North, North Door, open'));
      expect(find.text('North Door'), findsOneWidget);
      await tap(find.bySemanticsLabel('East, Door School, open'));
      expect(find.textContaining('Three little seals'), findsOneWidget);
      await tap(find.bySemanticsLabel('Close'));
      await tap(find.bySemanticsLabel('South, Vestibule, open'));
      await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
      for (final choice in ['Assemble', 'Give', 'Meltable', 'Ahead']) {
        await tap(find.text(choice));
      }
      await tap(find.bySemanticsLabel('Apply and restart'));
      await play('Vestibule', 'Home');
      expect(find.text('Free levels'), findsOneWidget);
      expect(settings.lastLevel, before);
    },
  );
}
