import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/engine.dart';
import 'package:glyph/phase_painter.dart';

import 'engine_test.dart' show beat, fixture;

Body pane(int column, {int heat = 2, double mass = 3}) =>
    Body(column, 0, property: Property.meltable, heatLimit: heat, mass: mass);

const flowSize = ui.Size(470, 770);

Future<int Function(double, double)> sampleFlow(FlowPainter painter) async {
  const size = flowSize;
  final recorder = ui.PictureRecorder();
  painter.paint(ui.Canvas(recorder), size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  picture.dispose();
  final bytes = (await image.toByteData())!;
  image.dispose();

  return (x, y) {
    final point = painter.view.position(x, y);
    return bytes.getUint8(
      4 * (point.dy.floor() * size.width.toInt() + point.dx.floor()) + 3,
    );
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('meltwater fills a dry bed without draining existing water', () {
    const target = 1 / 3;
    expect(IcePainter.waterDepth(.05, 0, target), 0);
    expect(IcePainter.waterDepth(.05, 1, target), 1);
    var depth = 0.0;
    for (var frame = 1; frame <= 21; frame++) {
      final age = (3 + frame) / 60;
      final next = IcePainter.waterDepth(age, 0, target);
      expect(next, greaterThan(depth));
      expect(IcePainter.waterDepth(age, 1, 1), 1);
      depth = next;
    }
    expect(depth, target);
  });

  test('ice recedes continuously and clears within two beats', () async {
    final outline = Cavern(['I'], 17).iceOutline(0, 0);
    Future<int> coverage(double age) async {
      final recorder = ui.PictureRecorder();
      IcePainter(
        .5,
        age: age,
        outline: outline,
      ).paint(ui.Canvas(recorder), const ui.Size.square(96));
      final picture = recorder.endRecording();
      final image = await picture.toImage(96, 96);
      picture.dispose();
      final pixels = (await image.toByteData())!;
      image.dispose();
      var alpha = 0;
      for (var i = 3; i < pixels.lengthInBytes; i += 4) {
        alpha += pixels.getUint8(i);
      }
      return alpha;
    }

    expect(IcePainter.duration, .4);
    var previous = await coverage(.05);
    for (var frame = 1; frame <= 21; frame++) {
      final current = await coverage((3 + frame) / 60);
      expect(current, lessThan(previous), reason: 'frame $frame');
      previous = current;
    }
    expect(previous, 0);
  });

  test('both panes render at their own positions between steps', () async {
    final shaders = await MaterialShaders.load();
    addTearDown(shaders.dispose);
    final run = fixture(
      [pane(0), pane(1, heat: 6)],
      [const Rule(Property.meltable, Spell.nearby)],
    );
    beat(run);
    beat(run);
    final left = run.flows.first, right = run.flows.last;
    while (!right.caught && run.step < 180) {
      run.advance();
    }
    beat(run);
    expect(right.coating, isTrue);
    expect(left.caught || left.settled, isFalse);
    final view = ChamberView(flowSize, List.filled(8, '...'));
    final alpha = await sampleFlow(FlowPainter(run, view, .5, 1, shaders));

    expect(alpha(left.x, (left.previousY + left.y) / 2), greaterThan(200));
    expect(alpha(right.x, (run.y + run.previousY) / 2 - .39), greaterThan(200));
    expect(alpha(left.x, .5), 0);
    expect(alpha(right.x, .5), 0);
    expect(motionStep(run, .5), run.step - .5);
  });

  test('only the film follows Nib when the flame moves and tucks', () async {
    final shaders = await MaterialShaders.load();
    addTearDown(shaders.dispose);
    final run = fixture(
      [pane(1)],
      [const Rule(Property.meltable, Spell.nearby)],
    );
    beat(run);
    final flow = run.flows.single;
    while (flow.drain < .36 && run.step < 200 && run.outcome == null) {
      run.advance();
    }
    final bead = flow.rivulets.single;
    final view = ChamberView(flowSize, List.filled(8, '...'));
    final x = flow.x + .49, y = run.y + .06;
    const scale = .8;
    final alpha = await sampleFlow(
      FlowPainter(
        run,
        view,
        1,
        1,
        shaders,
        flameCentre: view.position(x, y),
        flameScale: scale,
      ),
    );

    // The right cheek has travelled past the original pane's bounds.
    expect(alpha(x + .31 * scale, y + .10 * scale), greaterThan(200));
    expect(alpha(x, y + .16 * scale), 0);
    expect(alpha(bead.x, bead.y), greaterThan(200));
  });

  test('one pulse can dry two films and release two panes together', () {
    final panes = [pane(0), pane(1)];
    final pool = Body(0, 3, width: 2, property: Property.liquid, heatLimit: 16);
    final run = fixture(
      [...panes, pool],
      [const Rule(Property.meltable, Spell.nearby)],
    );
    for (final b in panes) {
      run.mist.add(Condensate(pool, b.column + .5, 1.08, -1, quanta, 200));
    }
    beat(run);
    expect(run.mist.map((p) => p.condensedAt), [1, 1]);
    expect(run.mist.map((p) => p.evaporation?.step), [run.step, run.step]);
    expect(run.flows.map((f) => f.releasedAt), [run.step, run.step]);
    expect(run.flows.every((f) => !f.caught && f.drain == 0), isTrue);
    expect(run.evaporationHeat, quanta ~/ 4);
    expect(run.coreCost, 4 * quanta);
    expect(run.tickCost, run.coreCost + run.evaporationHeat);
    beat(run);
    expect(run.mist.every((p) => p.y < 1), isTrue);
    expect(run.flows.every((f) => f.y > .5), isTrue);
  });

  test('a transfer and simultaneous heat exchange share their start pose', () {
    final cold = pane(0, heat: 32);
    final hot = pane(1, heat: 32)..received = 8 * quanta;
    final run = fixture(
      [cold, hot],
      [const Rule(Property.meltable, Spell.ahead)],
    );
    beat(run);
    expect(run.casts.single.transfers.keys, [hot]);
    expect(cold.received, greaterThan(0));
    expect(hot.receivedAt(0), 8 * quanta);
    expect(cold.receivedAt(0), 0);
    expect(hot.receivedAt(.5) + cold.receivedAt(.5), 10 * quanta);
    expect(hot.receivedAt(1) + cold.receivedAt(1), 12 * quanta);
  });

  test('overlapping melts keep their own impact and runoff times', () {
    final run = fixture(
      [pane(0), pane(1, heat: 6)],
      [const Rule(Property.meltable, Spell.nearby)],
    );
    beat(run);
    final falling = run.flows.single;
    beat(run);
    final hit = run.flows.last;
    expect(falling.releasedAt, HeatEngine.beat);
    expect(hit.releasedAt, 2 * HeatEngine.beat);
    expect(falling.y, greaterThan(hit.y));
    while (hit.caughtAt == null && run.step < 180) {
      run.advance();
      expect(hit.rivulets, isEmpty);
    }
    expect(hit.caughtAt, greaterThan(hit.releasedAt));
    expect(falling.caughtAt, isNull);
    expect(hit.drain, 0);
    while (run.step < 300 && run.outcome == null) {
      run.advance();
      expect((hit.y - hit.previousY).abs(), lessThan(.05));
    }
    expect(hit.rivulets, hasLength(4));
    final events = [hit.caughtAt!, for (final d in hit.rivulets) d.releasedAt];
    expect(events, orderedEquals(events.toSet().toList()..sort()));
    expect(falling.settledAt, greaterThan(hit.caughtAt!));
    expect(falling.rivulets, isEmpty);
  });

  test('simultaneous impacts use the combined incoming momentum', () {
    for (final reverse in [false, true]) {
      final run = fixture([], [])..x = 1;
      final left = Flow(pane(0, mass: 2)..received = 2 * quanta)
        ..y = 1.23
        ..speed = 1;
      final right = Flow(pane(1)..received = 2 * quanta)
        ..y = 1.23
        ..speed = 2;
      run.flows.addAll(reverse ? [right, left] : [left, right]);
      run.advance();
      expect([left.caughtAt, right.caughtAt], [1, 1]);
      final incoming = (run.y - run.previousY) * HeatEngine.hz;
      expect(
        run.velocity,
        closeTo((incoming + 2 * left.speed + 3 * right.speed) / 6, 1e-9),
      );
      expect(run.carriedMass, 5);
    }
  });

  test('a returning drop cannot lift the surface into another mid-step', () {
    for (final reverse in [false, true]) {
      final pool = Body(1, 3, property: Property.liquid, heatLimit: 8)
        ..received = 4 * quanta;
      final run = fixture([pool], []);
      final first = Condensate(pool, 1.4, 3.5, 0, quanta, 0)
        ..phase = Phase.falling;
      final second = Condensate(pool, 1.6, 3.46, 0, quanta, 0)
        ..phase = Phase.falling;
      run.mist.addAll(reverse ? [second, first] : [first, second]);
      run.advance();
      expect(run.mist, [second]);
      expect(pool.returned, quanta);
      run.advance();
      expect(run.impacts.map((hit) => hit.step), [1, 2]);
      expect(pool.returned, 2 * quanta);
    }
  });
}
