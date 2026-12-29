import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Nearby melts both panes while vapour vents and slag drains', (
    tester,
  ) async {
    final run = Attempt(Level.siphon, [
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.liquid,
        reach: Spell.nearby,
      )),
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.meltable,
        reach: Spell.nearby,
      )),
    ]);
    while (!run.hasProperty(run.panes.last, Property.wet) &&
        run.outcome == null) {
      run.advance();
    }
    expect(run.panes.last.solid, isTrue);
    expect(run.outcome, isNull);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Room(
          initial: run,
          settings: GameSettings(lines: false),
          onAttempt: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Resume'));
    var venting = false, simultaneous = false, draining = false;
    for (var i = 0; i < 3000 && run.outcome == null; i++) {
      await tester.pump();
      if (run.flows.length != 2) continue;
      final left = run.flows.firstWhere((f) => f.parent == run.panes.first);
      final right = run.flows.firstWhere((f) => f.parent == run.panes.last);
      venting |= run.mist.any((p) => p.evaporation != null && p.y < 1);
      simultaneous |= !left.settled && right.coating;
      draining |= left.settled && right.coating && right.rivulets.isNotEmpty;
    }
    expect(venting, isTrue);
    expect(simultaneous, isTrue);
    expect(draining, isTrue);
    expect(run.outcome, Outcome.escaped);
  });
}
