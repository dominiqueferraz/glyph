import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/chamber.dart';
import 'package:glyph/glyph.dart';
import 'package:glyph/main.dart';
import 'package:glyph/settings.dart';
import 'package:glyph/shaft.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Siphon local transfers and First Light split', (tester) async {
    final settings = GameSettings(lines: false);
    await tester.pumpWidget(GlyphApp(settings: settings));
    await tester.pumpAndSettle();

    Chamber chamber() => tester.widget<Chamber>(find.byType(Chamber));
    Attempt run() => chamber().attempt;
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      if (!const bool.fromEnvironment('GLYPH_CAPTURE')) return;
      final bytes = await binding.takeScreenshot(name);
      await File('${Directory.systemTemp.path}/glyph-siphon-$name.png')
          .writeAsBytes(bytes);
    }

    Future<void> until(int step) async {
      for (
        var i = 0;
        i < 4800 && run().step < step && run().outcome == null;
        i++
      ) {
        // Let the live binding present every frame during a recording.
        await tester.pump();
      }
      expect(run().step >= step || run().outcome != null, isTrue);
    }

    Future<void> compose(String label, String reach, [String? previous]) async {
      await tap(
        find.bySemanticsLabel(
          RegExp('Edit glyph ${label == "Liquid" ? 1 : 2}'),
        ),
      );
      if (previous == null) {
        await tap(find.text('Assemble'));
        await tap(find.text('Action'));
        await tap(find.text(label == 'Liquid' ? 'Transfer heat' : 'Give heat'));
        if (label == 'Liquid') {
          await tap(find.text('Source'));
          await tap(find.text('Hot'));
        }
        await tap(find.text('Target'));
        await tap(
          find.descendant(of: find.byType(Editor), matching: find.text(label)),
        );
      }
      await tap(find.text(previous ?? 'Reach'));
      if (reach == 'Nearby' && label == 'Liquid') await capture('nearby-menu');
      await tap(find.text(reach));
      if (previous == null) await capture(label.toLowerCase());
      await tap(find.byTooltip('Confirm spell'));
    }

    Future<void> finish(Outcome expected) async {
      await until(30 * HeatEngine.hz);
      // Keep presenting every display frame during the flight to the sun.
      while (chamber().ending.isAnimating) {
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(run().outcome, expected);
    }

    await capture('levels');
    await tap(find.text(Level.siphon.title));
    await capture('ready');
    await compose('Liquid', 'Ahead');
    await compose('Meltable', 'Ahead');
    await tester.tap(find.byTooltip('Release Pip'));
    await until(145);
    await capture('climb');
    await until(900);
    expect(chamber().showLines, isFalse);
    expect(chamber().showTargets, isFalse);
    await capture('boil');
    expect(run().waters.last.received, greaterThan(0));
    expect(run().waters.last.received, run().waters.last.conducted);
    expect(run().waters.map((b) => b.gap), everyElement(closeTo(.594, .001)));
    await until(1170);
    await capture('bend');
    await until(1600);
    expect(run().waters.first.gap, lessThan(.6));
    expect(run().waters.last.gap, run().waters.first.gap);
    await capture('rain');
    await until(1944);
    expect(run().mist.any((p) => p.evaporation != null), isTrue);
    await capture('evaporation');
    await until(2030);
    expect(chamber().showTargets, isFalse);
    final steam = run().mist.firstWhere((p) => p.evaporation != null);
    expect(run().panes.last.solid, isTrue);
    expect(steam.y, steam.evaporation!.y);
    expect(
      run().mist.where(
        (p) => p.phase == Phase.bead && p.x.floor() == run().panes.last.column,
      ),
      isEmpty,
    );
    await capture('glass');
    await until(2238);
    expect(run().panes.last.solid, isFalse);
    expect(steam.y, lessThan(run().panes.last.bottom));
    await capture('vent');
    await until(2290);
    await capture('coating');
    await until(2450);
    await capture('runoff');
    final neighbour = run().panes.first;
    final initial = neighbour.received;
    expect(initial, lessThan(neighbour.warmup));
    await until(2630);
    expect(run().flows.single.toWater, greaterThan(0));
    expect(
      run().mist.any(
        (p) => p.parent == run().waters.last && p.phase == Phase.vapour,
      ),
      isTrue,
    );
    await capture('slag-steam');
    await until(3001);
    expect(neighbour.received, initial);
    expect(neighbour.softnessAt(1), 0);
    expect(neighbour.solid, isTrue);
    await capture('passing');
    await finish(Outcome.escaped);
    expect(run().heat.round(), 23);
    await capture('win');
    await tap(find.text('Retry'));
    await tap(find.text('1×'));
    await tap(find.text('2×'));
    expect(find.text('4×'), findsOneWidget);
    await compose('Meltable', 'Nearby', 'Ahead');
    await tester.tap(find.byTooltip('Release Pip'));
    await finish(Outcome.escaped);
    expect(run().heat, closeTo(9.47, .01));
    await tap(find.text('Retry'));
    settings.setLines(true);
    await compose('Liquid', 'Nearby', 'Ahead');
    await tester.tap(find.byTooltip('Release Pip'));
    await finish(Outcome.escaped);
    expect(run().sources.first.supplied, 0);
    expect(run().sources.last.supplied / quanta, closeTo(43, .01));
    expect(run().panes.every((pane) => pane.full), isTrue);
    await tap(find.text('Levels'));
    await tap(find.text(Level.firstLight.title));
    await tap(find.bySemanticsLabel(RegExp('Edit glyph 1')));
    for (final label in [
      'Assemble',
      'Action',
      'Give heat',
      'Target',
      'Flammable',
      'Reach',
      'Nearby',
    ]) {
      await tap(
        find.descendant(of: find.byType(Editor), matching: find.text(label)),
      );
    }
    await tap(find.byTooltip('Confirm spell'));
    await tester.tap(find.byTooltip('Release Pip'));
    await until(725);
    expect(run().casts.single.transfers.keys, run().fuel);
    await capture('nearby');
    await finish(Outcome.extinguished);
  });
}
