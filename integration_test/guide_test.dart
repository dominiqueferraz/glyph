import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/material_guide.dart';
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

    Finder catalogue({required bool properties}) => find.byWidgetPredicate(
      (widget) => widget is GuideCatalog && widget.properties == properties,
    );
    final materials = catalogue(properties: false);
    final glyphProperties = catalogue(properties: true);
    Finder search(Finder catalog) =>
        find.descendant(of: catalog, matching: find.byType(TextField));
    Finder clear(Finder catalog) =>
        find.descendant(of: catalog, matching: find.bySemanticsLabel('Clear search'));

    await tap(find.bySemanticsLabel('How to Play'));
    await tap(find.text('Materials'));
    await tester.enterText(search(materials), 'cork');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('Cork'), findsOneWidget);
    expect(find.text('Loose'), findsWidgets);
    await tap(clear(materials));
    await tap(find.text('Properties'));
    await tester.enterText(search(glyphProperties), 'Absorbent');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
    await tap(clear(glyphProperties));
    await tester.scrollUntilVisible(
      find.text('Wet'),
      180,
      scrollable: find.descendant(
        of: find.descendant(
          of: glyphProperties,
          matching: find.byType(ListView),
        ),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wet'), findsOneWidget);
    await proof('glyph-properties');
    await tap(find.bySemanticsLabel('Close'));
    expect(find.byType(TutorialBubble), findsOneWidget);
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
    await tap(find.text('Assemble'));
    await tap(find.text('Push'));
    expect(find.text('Heavy'), findsOneWidget);
    expect(find.text('Loose or Heavy'), findsOneWidget);

    await tap(find.text('Loose'));
    await tap(find.bySemanticsLabel('Right'));
    await tap(find.bySemanticsLabel('Confirm spell'));
    expect(find.bySemanticsLabel(RegExp('Push, Loose, Right')), findsWidgets);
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
    expect(find.text('Porous'), findsOneWidget);
    expect(find.text('Absorbent'), findsOneWidget);
    expect(find.text('Thermally conductive'), findsOneWidget);
    await proof('contents');
    await tap(find.bySemanticsLabel('Close'));
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
    await tap(find.text('Assemble'));
    await tester.ensureVisible(find.text('Pick up'));
    await tester.pumpAndSettle();
    await tap(find.text('Pick up'));
    expect(find.text('Wet'), findsNothing);
    await tap(find.text('Loose'));
    await tap(find.bySemanticsLabel('Up'));
    await tap(find.bySemanticsLabel('Confirm spell'));
    expect(find.bySemanticsLabel(RegExp('Pick up, Loose, Up')), findsWidgets);

    var leak = Attempt(Level.leak);
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('leak'),
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(
          initial: leak,
          settings: GameSettings(),
          onAttempt: (a) => leak = a,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')).first);
    await tap(find.text('Assemble'));
    await tap(find.text('Give'));
    final wetTarget = find.text('Wet');
    await tester.ensureVisible(wetTarget);
    await tester.pumpAndSettle();
    await tap(wetTarget);
    await tap(find.text('Nearby'));
    await proof('wet-target');
    await tap(find.bySemanticsLabel('Confirm spell'));
    expect(leak.program.single.target, Property.wet);
  });
}
