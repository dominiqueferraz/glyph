import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/shaft.dart';

import '../test/campaign_test.dart' show programs;

// Time the live engine in batches equivalent to 4× playback at 60 Hz.
// Keep the timings out of CI assertions. Host load and JIT warmup vary.
void main() {
  test('campaign playback cost', () {
    const steps = HeatEngine.hz * 4 ~/ 60;
    const repeats = 3;
    final timer = Stopwatch();
    final times = <Level, List<int>>{};
    final finishes = <(Level, int), int>{};
    for (var pass = 0; pass <= repeats; pass++) {
      for (final entry in programs.entries) {
        final samples = times.putIfAbsent(entry.key, () => []);
        for (final (index, program) in entry.value.indexed) {
          final run = Attempt(entry.key, program);
          while (run.outcome == null && run.step < forecastSteps) {
            timer
              ..reset()
              ..start();
            for (var i = 0; i < steps && run.outcome == null; i++) {
              run.advance();
            }
            timer.stop();
            if (pass > 0) samples.add(timer.elapsedMicroseconds);
          }
          expect(run.outcome, Outcome.escaped, reason: entry.key.title);
          final key = (entry.key, index);
          expect(run.step, finishes.putIfAbsent(key, () => run.step));
        }
      }
    }
    int p99(List<int> sorted) => sorted[(sorted.length - 1) * 99 ~/ 100];
    void report(String label, Iterable<List<int>> group) {
      final all = group.expand((s) => s).toList()..sort();
      final mean = all.reduce((a, b) => a + b) / all.length;
      debugPrint(
        'BENCH $label: ${all.length} batches of $steps steps, μs mean ${mean.toStringAsFixed(1)} '
        'p99 ${p99(all)} max ${all.last}',
      );
    }

    report('${finishes.length} routes', times.values);
    report(
      'Saltworks',
      times.entries.where((e) => e.key.salt).map((e) => e.value),
    );
    final rooms = times.entries.toList();
    for (final room in rooms) {
      room.value.sort();
    }
    rooms.sort((a, b) => p99(b.value).compareTo(p99(a.value)));
    for (final room in rooms.take(5)) {
      report(room.key.title, [room.value]);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
