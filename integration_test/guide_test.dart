import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:glyph/tutorial_bubble.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Room tips and material lookup', (tester) async {
    final run = Attempt(Level.corkLift);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(initial: run, settings: GameSettings(), onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Push'), findsOneWidget);
    expect(run.program, isEmpty);
    Future<void> proof(String label) async {
      if (Platform.isIOS && const bool.fromEnvironment('GLYPH_GUIDE_PROOF')) {
        await tester.pump(const Duration(milliseconds: 500));
        final bytes = await binding.takeScreenshot(label);
        await File('${Directory.systemTemp.path}/glyph-guide-$label.png')
            .writeAsBytes(bytes);
      }
    }

    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('How to Play'));
    await tap(find.text('Materials'));
    await tester.enterText(find.byType(TextField), 'cork');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('Cork'), findsOneWidget);
    expect(find.text('Loose'), findsWidgets);
    await proof('materials');
    await tap(find.byTooltip('Clear search'));
    await tap(find.text('Properties'));
    expect(find.text('Absorbent'), findsOneWidget);
    await tap(find.byTooltip('Close'));
    expect(find.byType(TutorialBubble), findsOneWidget);
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
    await tap(find.text('Assemble'));
    await tap(find.text('Push'));
    expect(find.text('Heavy'), findsOneWidget);
    expect(find.text('Loose or Heavy'), findsOneWidget);

    await tap(find.text('Loose'));
    await tap(find.bySemanticsLabel('Right'));
    await tap(find.byTooltip('Confirm spell'));
    expect(find.bySemanticsLabel(RegExp('Push · Loose · Right')), findsWidgets);
    final plug = Attempt(Level.plug);
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('plug'),
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(initial: plug, settings: GameSettings(), onAttempt: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    final board = tester.getRect(find.byType(Chamber));
    final view = tester
        .widget<Chamber>(find.byType(Chamber))
        .view(board.size, EdgeInsets.zero);
    final braid = plug.bodies.singleWhere((b) => b.swelling > 0);
    await tester.longPressAt(
      board.topLeft + view.position(braid.column + .5, braid.row + .5),
    );
    await tester.pumpAndSettle();
    expect(find.text('Contains Water'), findsOneWidget);
    expect(find.text('Loose'), findsOneWidget);
    await proof('contents');
    await tap(find.byTooltip('Close'));
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
    await tap(find.text('Assemble'));
    await tester.ensureVisible(find.text('Pick up'));
    await tester.pumpAndSettle();
    await tap(find.text('Pick up'));
    expect(find.text('Wet'), findsNothing);
    await tap(find.text('Loose'));
    await tap(find.bySemanticsLabel('Up'));
    await tap(find.byTooltip('Confirm spell'));
    expect(find.bySemanticsLabel(RegExp('Pick up · Loose · Up')), findsWidgets);
  });
}
