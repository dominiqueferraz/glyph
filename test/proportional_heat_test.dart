import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/phase_painter.dart';
import 'package:glyph/shaft.dart';

import 'engine_test.dart' show beat, fixture;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('falling water evaporates in proportion to exposure before landing', () {
    final pool = Body(0, 3, width: 3, property: Property.liquid, heatLimit: 48);
    final run = fixture([pool], [])..wallHeat = 2 * quanta;
    final near = Condensate(pool, 1.5, 1.08, -1, quanta, 0)
      ..phase = Phase.falling
      ..vy = 0;
    final far = Condensate(pool, .28, 1.08, -1, quanta, 0)
      ..phase = Phase.falling
      ..vy = 0;
    run.mist.addAll([near, far]);
    beat(run);
    expect(near.phase, Phase.vapour);
    expect(far.phase, Phase.falling);
    expect(far.latent, inExclusiveRange(0, quanta));
    final gas = run.mist.where((p) => p.phase == Phase.vapour);
    final latent = gas.fold<int>(0, (n, p) => n + p.latent);
    expect(latent + far.latent, 2 * quanta);
    expect(run.wallHeat + latent, 2 * quanta + run.evaporationHeat);
    expect(run.impacts, isEmpty);
    expect(gas.every((p) => p.condensedAt == null), isTrue);
  });

  test('a rock film dries near Pip and reforms when the heat leaves', () {
    final pool = Body(1, 3, property: Property.liquid, heatLimit: 16);
    final run = fixture([pool], []);
    run.walls[0][1] = true;
    final p = Condensate(pool, 1.5, 1.08, -1, quanta, 200);
    run.mist.add(p);
    run.advance();
    expect(p.phase, Phase.bead);
    beat(run);
    expect(p.phase, Phase.vapour);
    final paid = run.evaporationHeat;
    run.y = 3;
    beat(run);
    expect(p.phase, Phase.bead);
    expect(run.evaporationHeat, paid);
    expect(run.wallHeat, quanta + paid);
  });

  test('a passing pulse shows the same early melt at equal heat', () async {
    final run = Attempt(Level.siphon, [
      Inscription.assembled((
        action: HeatAction.transfer,
        source: Property.hot,
        target: Property.liquid,
        reach: Spell.ahead,
      )),
      Inscription.assembled((
        action: HeatAction.give,
        source: null,
        target: Property.meltable,
        reach: Spell.ahead,
      )),
    ]);
    final edge = run.panes.first;
    var pulses = 0;
    while (run.outcome == null && run.step < HeatEngine.hz * 32) {
      run.advance();
      if (run.step % HeatEngine.beat != 0 || !run.transfers.containsKey(edge)) {
        continue;
      }
      expect(run.panes.last.solid, isFalse);
      expect(run.y.floor(), edge.row);
      expect(run.x.floor(), run.panes.last.column);
      expect(run.transfers[edge], inExclusiveRange(0, 2 * quanta));
      expect(edge.receivedAt(1) - edge.receivedAt(0), run.transfers[edge]);
      expect(edge.solid, isTrue);
      pulses++;
    }
    expect(run.outcome, Outcome.escaped);
    expect(pulses, greaterThan(0));
    expect(edge.softnessAt(1), inExclusiveRange(0, .25));

    // Isolate the pane from the runoff and sample the shader at the same
    // instant. The previous direction of heating must not affect its shape.
    final shaders = await MaterialShaders.load();
    addTearDown(shaders.dispose);
    Future<List<int>> render(Body pane) async {
      final scene = fixture([pane], [])..step = run.step;
      final recorder = ui.PictureRecorder();
      FlowPainter(scene, 6, 1, 1, shaders).paint(
        ui.Canvas(recorder),
        const ui.Size(470, 770),
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(470, 220);
      picture.dispose();
      final pixels = (await image.toByteData())!.buffer.asUint8List();
      image.dispose();
      return pixels;
    }

    final ordinary = Attempt(Level.siphon).panes.first..received = edge.received;
    final partial = await render(edge);
    expect(partial.any((v) => v != 0), isTrue);
    expect(partial, await render(ordinary));
  });

  test(
    'the same vapour mass produces the same strokes regardless of source',
    () async {
      final shaders = await MaterialShaders.load();
      addTearDown(shaders.dispose);
      final pool = Body(1, 3, property: Property.liquid, heatLimit: 16);
      final run = fixture([pool], []);
      const size = ui.Size(470, 770);
      final view = ChamberView(size, 3);
      final cave = Cavern(Level.siphon.grid, Level.siphon.seed);
      Future<List<int>> render(int count, int units, bool released) async {
        run.mist.clear();
        for (int i = 0; i < count; i++) {
          final p = Condensate(pool, 1.5, 1.3, -1, units ~/ count, 200);
          if (released) p.evaporation = (step: 0, y: 2.08);
          run.mist.add(p);
        }
        final recorder = ui.PictureRecorder();
        drawMist(ui.Canvas(recorder), view, cave, run, 1, 1, shaders);
        final picture = recorder.endRecording();
        final image = await picture.toImage(470, 770);
        picture.dispose();
        final bytes = (await image.toByteData())!;
        image.dispose();
        return [
          for (int i = 3; i < bytes.lengthInBytes; i += 4) bytes.getUint8(i),
        ];
      }

      final steam = await render(1, 4 * quanta, false);
      final mist = await render(8, 4 * quanta, true);
      final lighter = await render(1, 2 * quanta, false);
      expect(steam, mist);
      final total = steam.reduce((a, b) => a + b);
      expect(total, greaterThan(0));
      expect(lighter.reduce((a, b) => a + b), closeTo(total / 2, total * .02));
    },
  );
}
