import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'playback.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('First Breath introduces Gale and displays a live bond', (
    tester,
  ) async {
    var a = Attempt(Level.firstBreath);
    final settings = GameSettings();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(
          introduce: true,
          initial: a,
          settings: settings,
          onAttempt: (edited) => a = edited,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Air reserve'), findsOneWidget);
    await capture('INTRO_READY');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(settings.shouldIntroduce(a.level), isFalse);
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder.first);
      await tester.pumpAndSettle();
      await tester.tap(finder.first);
      await tester.pumpAndSettle();
    }

    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tap(find.text('Assemble'));
    await tap(find.text('Bind'));
    await tap(find.text('Loose'));
    await tap(find.bySemanticsLabel('Right'));
    await tap(find.bySemanticsLabel('Confirm spell'));
    expect(a.program.single.action, PhysicalAction.bind);
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    while (a.step < 48 && a.outcome == null) {
      await pumpPlayback(tester, a, 55);
    }
    await tester.tap(find.bySemanticsLabel('Pause'));
    await tester.pumpAndSettle();
    expect(a.bonds, isNotEmpty);
    await capture('BOND_READY');
  });
}

Future<void> capture(String marker) async {
  if (const bool.fromEnvironment('CAPTURE_BIND')) {
    // ignore: avoid_print
    print(marker);
    await Future<void>.delayed(const Duration(seconds: 4));
  }
}
