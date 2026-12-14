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

  testWidgets('Four Siphon escapes and First Light split', (tester) async {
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
    expect(run().waters.map((b) => b.gap), everyElement(closeTo(.602, .001)));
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
    await until(3001);
    expect(neighbour.received, greaterThan(initial));
    expect(neighbour.softnessAt(1), inExclusiveRange(0, .25));
    expect(neighbour.solid, isTrue);
    await capture('passing');
    await finish(Outcome.escaped);
    expect(run().heat.round(), 16);
    await capture('win');
    await tap(find.text('Retry'));
    await tap(find.text('1×'));
    await tap(find.text('2×'));
    expect(find.text('4×'), findsOneWidget);
    await compose('Meltable', 'Nearby', 'Ahead');
    await tester.tap(find.byTooltip('Release Pip'));
    await finish(Outcome.escaped);
    expect(run().heat.round(), 10);
    await tap(find.text('Retry'));
    settings.setLines(true);
    await compose('Liquid', 'Nearby', 'Ahead');
    await tester.tap(find.byTooltip('Release Pip'));
    await until(1290);
    await capture('wide-bend');
    await finish(Outcome.escaped);
    // An odd reserve leaves one indivisible quantum on one side.
    final reserves = run().sources.map((s) => s.remaining);
    expect((reserves.first - reserves.last).abs(), lessThanOrEqualTo(1));
    expect(
      reserves.first +
          reserves.last +
          run().sources.fold<int>(0, (sum, s) => sum + s.supplied),
      60 * quanta,
    );
    expect(run().sources.first.remaining, lessThan(quanta));
    expect(run().panes.every((b) => b.full), isTrue);
    await tap(find.text('Retry'));
    await compose('Meltable', 'Ahead', 'Nearby');
    await tester.tap(find.byTooltip('Release Pip'));
    await until(630);
    await tester.tap(find.text('4×'));
    await tester.pump();
    await until(798);
    expect(run().donor, run().sources.last);
    expect(run().transfers.keys, run().waters.take(2));
    await capture('nearby-split');
    await until(918);
    expect(run().sources.first.conducted, lessThan(0));
    expect(run().sources.last.conducted, -run().sources.first.conducted);
    await capture('nearby-exchange');
    for (final speed in ['¼×', '½×', '1×', '2×']) {
      await tester.tap(find.text(speed));
      await tester.pump();
    }
    await finish(Outcome.escaped);
    expect(run().heat.round(), 16);
    await tap(find.text('Levels'));
    await tap(find.text(Level.firstLight.title));
    await tap(find.bySemanticsLabel(RegExp('Edit glyph')));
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
    expect(run().transfers.keys, run().fuel);
    await capture('nearby');
    await finish(Outcome.extinguished);
  });
}
