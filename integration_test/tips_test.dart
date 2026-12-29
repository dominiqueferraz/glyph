import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tips.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('stars and optional tips before the first escape', (
    tester,
  ) async {
    final settings = GameSettings();
    const level = Level.foundry;
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(
          settings: settings,
          initial: Attempt(level),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    expect(find.bySemanticsLabel('Tips'), findsNothing);
    await tap(find.bySemanticsLabel(RegExp('^Star goals,')));
    expect(find.text('Escape'), findsOneWidget);
    expect(find.text('Use only Transfer'), findsOneWidget);
    await tap(find.text('Close'));
    await tap(find.bySemanticsLabel('Settings'));
    await tap(find.text('Tip mode'));
    await tap(find.bySemanticsLabel('Back'));
    await tap(find.bySemanticsLabel('Tips'));
    await tap(find.text('Escape without Transfer'));
    expect(find.text(level.tips[3]), findsOneWidget);
    expect(find.text(level.tips[2]), findsNothing);
    await tap(find.text('Close'));
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    await tap(find.bySemanticsLabel(RegExp('^Star goals,')));
    await tap(find.text('Close'));
    await tap(find.bySemanticsLabel('Tips'));
    await tap(find.text('Close'));
    expect(find.bySemanticsLabel('Confirm spell'), findsOneWidget);
    expect(settings.records, isEmpty);
  });
}
