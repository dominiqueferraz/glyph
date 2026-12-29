import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/phase_painter.dart';
import 'package:glyph/room.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' hide Flow;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Rising vapour and falling slag during escape', (tester) async {
    // The usual solutions vent the steam before Nib reaches the sill.
    // Start just below it with a fresh plume and a newly released pane.
    final run = Attempt(Level.siphon)
      ..x = 5.5
      ..y = .08
      ..velocity = -1
      ..remaining = 20 * quanta;
    for (final pane in run.panes) {
      pane.received = pane.heatLimit;
    }
    final slag = Flow(run.panes.first);
    run.flows.add(slag);
    // The other pane has already fallen through the open shaft.
    run.flows.add(
      Flow(run.panes.last)
        ..liquid = 1
        ..y = run.grid.length - .15
        ..settledAt = 0,
    );
    final pool = run.waters.last;
    pool.received = pool.warmup + 4 * quanta;
    final steam = Condensate(pool, 5.5, 2, -1, 4 * quanta, 0);
    run.mist.add(steam);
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
    final glass = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is FlowPainter,
    );
    while (glass.evaluate().isEmpty) {
      await tester.pump();
    }
    await tester.tap(find.bySemanticsLabel('Release Nib'));
    final flight = tester.widget<Chamber>(find.byType(Chamber)).ending;
    while (run.outcome == null) {
      await tester.pump();
    }
    expect(run.outcome, Outcome.escaped);
    final result = (run.step, run.remaining, run.velocity);
    final start = (steam.y, slag.y);
    while (flight.value < .35) {
      await tester.pump();
    }
    expect(find.text('Level complete!'), findsNothing);
    expect(steam.y, lessThan(start.$1));
    expect(slag.y, greaterThan(start.$2));
    final midway = steam.y;
    while (flight.isAnimating) {
      await tester.pump();
    }
    expect(steam.y, lessThan(midway));
    expect(slag.settledAt, greaterThan(run.step));
    expect((run.step, run.remaining, run.velocity), result);
    final end = (run.sceneStep, steam.y, slag.y);
    await tester.pumpAndSettle();
    expect(find.text('Level complete!'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect((run.sceneStep, steam.y, slag.y), end);
  });
}
