import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/star_programs.dart';
import 'playback.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final (level, code) in [
    (Level.firstLight, 'ALx ALx ALx GF'),
    (Level.rekindling, 'Bd Bd THMx Cr Cc D KHc Be'),
    (Level.foundry, 'B M AHx'),
    (Level.thirstyBanks, 'THLc B'),
  ]) {
    testWidgets('${level.title} Flame route and goals', (tester) async {
      final run = Attempt(level, starProgram(code));
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(settings: GameSettings(), initial: run, onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      if (level == Level.rekindling &&
          const bool.fromEnvironment('GLYPH_ROOM_PREVIEW')) {
        debugPrint('Eight glyphs ready');
        await tester.pump(const Duration(seconds: 12));
      }
      for (final speed in ['1×', '2×']) {
        await tester.tap(find.text(speed));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.bySemanticsLabel('Release Nib'));
      for (var i = 0; i < 250 && run.outcome == null; i++) {
        await pumpPlayback(tester, run, 80);
      }
      expect(run.outcome, Outcome.escaped);
      if (level != Level.thirstyBanks) expect(run.taken, greaterThan(0));
      await tester.pumpAndSettle();
      if (level == Level.thirstyBanks) {
        expect(find.text('Drain all heat from the lava'), findsOneWidget);
        expect(
          find.text('No glyph may move heat to or from lava'),
          findsOneWidget,
        );
        expect(run.sources.single.remaining, 0);
      }
      if (level == Level.rekindling) {
        expect(find.text('Take heat from the upper iron'), findsOneWidget);
      }
      if (level == Level.foundry) {
        expect(find.text('Give to glass and use Transfer'), findsOneWidget);
      }
    });
  }
}
