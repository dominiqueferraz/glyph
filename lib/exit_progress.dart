// A warning alone cannot rule out a later escape.
import 'dart:math' as math;

import 'engine.dart';

typedef _Cell = (int, int);

/// Shortest distance across fixed terrain to any exit, in grid cells.
/// Ignore movable barriers so changing the planned route cannot by itself
/// produce a shorter distance. Start each exit cell one step from escape.
class ExitProgress {
  static const window = 10 * HeatEngine.hz;
  static const fraction = .10;
  final _distance = <_Cell, int>{};
  final _best = <double>[];

  ExitProgress(HeatEngine run) {
    final width = run.walls.first.length;
    for (final port in run.outlets) {
      if (!run.aimsAt(port)) continue;
      _distance[(port.x, port.y)] = 1;
    }
    if (run.outlets.isEmpty) {
      for (var x = 0; x < width; x++) {
        if (run.isOutlet(x)) _distance[(x, 0)] = 1;
      }
    }
    final queue = _distance.keys.toList();
    for (var i = 0; i < queue.length; i++) {
      final (x, y) = queue[i];
      for (final next in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]) {
        final (u, v) = next;
        if (u < 0 ||
            v < 0 ||
            u >= width ||
            v >= run.walls.length ||
            run.walls[v][u] ||
            _distance.containsKey(next)) {
          continue;
        }
        if (y == v) {
          final bank = run.banks[(math.max(x, u), y)] ?? 0;
          if (1 - bank < HeatEngine.minimumGap) continue;
        }
        _distance[next] = _distance[queue[i]]! + 1;
        queue.add(next);
      }
    }
    sample(run);
  }

  // Keep the closest approach. Returning to an old position after recoil
  // does not earn progress. Sample at beat boundaries, including release.
  void sample(HeatEngine run) {
    final x = run.x.floor(), y = run.y.floor();
    var best = _best.lastOrNull ?? double.infinity;
    for (final cell in [
      (x, y),
      (x + 1, y),
      (x - 1, y),
      (x, y + 1),
      (x, y - 1),
    ]) {
      final distance = _distance[cell];
      if (distance == null) continue;
      final dx = (run.x - cell.$1 - .5).abs();
      final dy = (run.y - cell.$2 - .5).abs();
      best = math.min(best, distance + dx + dy);
    }
    _best.add(best);
  }

  int? get firstWarningStep {
    const beats = window ~/ HeatEngine.beat;
    for (var i = beats; i < _best.length; i++) {
      final start = _best[i - beats];
      if (start.isFinite && _best[i] > (1 - fraction) * start) {
        return i * HeatEngine.beat;
      }
    }
    return null;
  }
}
