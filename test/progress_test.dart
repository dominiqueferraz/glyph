import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/progress.dart';

class _Collision {
  @override
  bool operator ==(Object other) => identical(this, other);

  @override
  int get hashCode => 1;
}

void main() {
  test('colliding states still require exact equality', () {
    final monitor = ProgressMonitor();
    final first = _Collision();
    expect(monitor.observe(phase: 0, state: [first], step: 1), isNull);
    expect(monitor.observe(phase: 0, state: [_Collision()], step: 2), isNull);
    expect(
      monitor.observe(phase: 0, state: [first], step: 3),
      ProgressFailure.loop,
    );
    expect(monitor.repeatedStep, 1);
  });

  test('any earlier beat requires the complete state and matching phase', () {
    final monitor = ProgressMonitor();
    for (var i = 1; i <= 2300; i++) {
      expect(monitor.observe(step: i, phase: 0, state: [i, 1]), isNull);
    }
    expect(monitor.observe(phase: 1, state: [37, 1]), isNull);
    expect(monitor.observe(phase: 0, state: [37, 2]), isNull);
    expect(monitor.observe(phase: 0, state: [37, 1]), ProgressFailure.loop);
    expect(monitor.repeatedStep, 37);
    monitor.clear();
    expect(monitor.observe(phase: 0, state: [37, 1]), isNull);
  });

  test('phase evidence must exceed 120 simulated seconds without a change', () {
    final watch = PhaseWatch(120);
    bool beat(int index, int mass, {bool canConfirm = true}) {
      final direction = index.isEven ? 1.0 : -1.0;
      watch.move(2 + direction / 10, 1, direction, 0);
      watch.hit(0, 'wall', 2, 1, .5, 0, -1, 0);
      return watch.observe(index * 24, [mass], canConfirm: canConfirm);
    }

    for (var i = 0; i <= 600; i++) {
      expect(beat(i, 1), isFalse);
    }
    expect(beat(601, 1), isTrue);
    watch.clear();
    for (var i = 0; i <= 800; i++) {
      expect(beat(i, 1, canConfirm: i > 601), isFalse);
    }
    expect(beat(801, 1), isTrue);
    expect(watch.start, 40 * 120);
    watch.clear();
    for (var i = 0; i <= 1100; i++) {
      expect(beat(i, i < 550 ? 1 : 2), isFalse);
    }
  });

  test('recoil tolerates tiny returning ripples but not drifting water', () {
    bool confirms(
      double Function(int) height, {
      bool leak = false,
      bool anchored = false,
    }) {
      final watch = PhaseWatch(120);
      for (var i = 0; i <= 601; i++) {
        final sign = i.isEven ? 1.0 : -1.0;
        watch.move(1, 2 + sign / 10, 0, sign);
        watch.hit(0, 'stone', 1, 2, 0, .5, 0, -1);
        if (watch.observe(
          i * 24,
          [leak ? i ~/ 40 : 0],
          ripples: [height(i)],
          allowAnchoredWaves: anchored,
        )) {
          return true;
        }
      }
      return false;
    }

    double bob(int i) => i.isEven ? .501 : .499;
    expect(confirms(bob), isTrue);
    expect(confirms(bob, leak: true), isFalse);
    expect(confirms((i) => bob(i) + i * .000001), isFalse);
    expect(confirms((i) => i * .000001), isFalse);
    expect(confirms((i) => bob(i) * 10), isFalse);
    double wave(int i) => i.isEven ? .5 : .6;
    expect(confirms(wave, anchored: true), isTrue);
    expect(confirms(wave, anchored: true, leak: true), isFalse);
    expect(confirms((i) => wave(i) + i * .000001, anchored: true), isFalse);
    expect(confirms((i) => wave(i) * 2, anchored: true), isFalse);
    expect(confirms((i) => i < 400 ? bob(i) : .51), isFalse);
  });

  test('different slots cannot supply each other’s missing reactions', () {
    final watch = PhaseWatch(120);
    for (var i = 0; i < 1000; i++) {
      watch.move(1, 1, i.isEven ? 1 : -1, 0);
      watch.hit(i ~/ 200, 'wall', 1, 1, .5, 0, -1, 0);
      expect(watch.observe(i * 24, const [0]), isFalse);
    }
  });

  test('a recurring sequence may reverse entirely between casts', () {
    final watch = WobbleWatch();
    const beats = 3 * WobbleWatch.beats;
    for (var i = 0; i <= beats; i++) {
      watch.move(1.05, 2, .05, 0);
      watch.move(1, 2, -.05, 0);
      expect(
        watch.observe(const ['gate'], [i % 2], const [], const []),
        i == beats,
      );
    }
  });

  test(
    'drift, moving pieces, new targets and changing resources stay live',
    () {
      for (final change in ['drift', 'piece', 'target', 'water', 'drop']) {
        final watch = WobbleWatch();
        for (var i = 0; i <= 6 * WobbleWatch.beats; i++) {
          final shift = change == 'drift' ? i * .00001 : 0.0;
          watch.move(1.05 + shift, 2, .05, 0);
          watch.move(1 + shift, 2, -.05, 0);
          expect(
            watch.observe(
              [change == 'water' ? i ~/ 60 : 0],
              [change == 'target' ? i ~/ WobbleWatch.beats : 0],
              [change == 'drop' ? i ~/ WobbleWatch.beats : 0],
              [(change == 'piece' ? i * .00001 : 0.0, 1.0)],
            ),
            isFalse,
            reason: change,
          );
        }
      }
    },
  );

  test('bounded motion must reverse and repeatedly hit the same target', () {
    final watch = RecoilWatch();
    for (var i = 0; i < 120; i++) {
      final v = i.isEven ? .1 : -.1;
      expect(watch.observe(1 + v, 2, v, 0, ['wall', i % 2]), isFalse);
    }
    watch.clear();
    for (var i = 0; i < 120; i++) {
      expect(
        watch.observe(1 + i / 1000, 2, .001, 0, const ['wall', 'stone']),
        isFalse,
      );
    }
    for (var i = 0; i < RecoilWatch.window; i++) {
      final v = i.isEven ? 0.1 : -.1;
      expect(
        watch.observe(1 + v, 2, v, 0, const ['wall', 'stone']),
        i == RecoilWatch.window - 1,
      );
    }
  });

  test('a slow world change resets the stable window even during recoil', () {
    final monitor = ProgressMonitor();
    for (var i = 0; i < 100; i++) {
      monitor.observe(
        phase: i % 16,
        state: [i / 100, i ~/ 30],
        trackWorld: true,
      );
      expect(monitor.unchangedBeats, i % 30);
    }
    monitor.clear();
    expect(monitor.unchangedBeats, 0);
  });

  test('a long cycle is detected after a non-repeating prefix', () {
    final monitor = ProgressMonitor();
    ProgressFailure? failure;
    for (var i = 0; i < 700 && failure == null; i++) {
      failure = monitor.observe(
        phase: i % 2,
        state: [i < 87 ? -i - 1 : i % 128],
      );
      if (i < 215) expect(failure, isNull);
    }
    expect(failure, ProgressFailure.loop);
    monitor.clear();
    expect(monitor.observe(phase: 0, state: [0]), isNull);
  });

  test('a loop can start after arbitrary earlier progress, at any phase', () {
    final monitor = ProgressMonitor();
    for (var step = 0; step < 57; step++) {
      expect(monitor.observe(phase: step % 4, state: [step]), isNull);
    }
    // The cycle starts between tick boundaries. Visiting the same place
    // with a different velocity or a pending action is not a repeat.
    for (var i = 0; i < 8; i++) {
      expect(
        monitor.observe(
          phase: (57 + i) % 4,
          state: [(2, i < 4 ? 1 : -1), i % 2],
        ),
        isNull,
      );
    }
    expect(monitor.observe(phase: 1, state: [(2, 1), 0]), ProgressFailure.loop);
  });

  test('a hold must last through all outstanding clocks', () {
    final monitor = ProgressMonitor();
    for (var i = 0; i < 12; i++) {
      expect(monitor.observe(phase: (i % 3, i % 4), state: [7]), isNull);
    }
    expect(monitor.observe(phase: (0, 0), state: [7]), ProgressFailure.stalled);
  });

  test('tiny changes prevent a stall and old snapshots stay immutable', () {
    final monitor = ProgressMonitor();
    final state = <Object>[0.0];
    for (var i = 0; i < 250; i++) {
      state[0] = i / 10000;
      expect(monitor.observe(phase: 0, state: state), isNull);
    }
    state[0] = 0.0;
    expect(monitor.observe(phase: 0, state: state), ProgressFailure.loop);
  });
}
