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
  for (final (level, resource, count, hint) in [
    (Level.firstLight, 'Heat', 10, 'slowly recovers heat'),
    (Level.firstRime, 'Cold', 8, 'Give cold to freeze'),
    (Level.breakBeforeMake, 'Charge', 1, 'Give refills an empty capacitor'),
  ]) {
    testWidgets('Inspect $resource in ${level.title}', (tester) async {
      final run = Attempt(
        level,
        level.spark ? starProgram(sparkRoutes[level]!) : [],
      );
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('$resource reserve $count'), findsOneWidget);
      if (level.spark) {
        await tester.tap(find.bySemanticsLabel('Release Nib'));
        for (
          var i = 0;
          i < 160 && run.step < 12 * HeatEngine.beat && run.outcome == null;
          i++
        ) {
          await pumpPlayback(tester, run, 30);
        }
        await tester.tap(find.bySemanticsLabel('Pause'));
        await tester.pumpAndSettle();
        expect(run.reserve, 0);
      }
      final title = '$resource reserve ${run.reserve.round()}';
      Future<void> tap(Finder target) async {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.bySemanticsLabel(title));
      expect(find.text(title), findsNothing);
      await tap(find.bySemanticsLabel('Settings'));
      await tap(find.text('Debug mode'));
      await tap(find.bySemanticsLabel('Back'));
      await tap(find.bySemanticsLabel(title));
      expect(find.text(title), findsOneWidget);
      expect(find.textContaining(hint), findsOneWidget);
      expect(find.textContaining('Max '), findsNothing);
      await tap(find.bySemanticsLabel('Close'));
    });
  }
}
