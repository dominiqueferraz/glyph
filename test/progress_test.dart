import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/progress.dart';

void main() {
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
