import 'dart:collection';

enum ProgressFailure { stalled, loop }

/// One monitor per deterministic attempt. Observe after every simulation step.
/// Supply all future-affecting values as immutable scalars or records. Include
/// pending delays and program state, but omit elapsed time and presentation.
class ProgressMonitor {
  final _history = <Object, HashMap<List<Object>, int>>{};
  List<Object>? _previous;
  int _revision = 0;

  static bool _same(List<Object> a, List<Object> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  ProgressFailure? observe({
    required Object phase,
    required Iterable<Object> state,
  }) {
    final sample = List<Object>.unmodifiable(state);
    // A temporary hold is safe until every scheduled action has had a turn.
    final seen = _history.putIfAbsent(
      phase,
      () => HashMap(equals: _same, hashCode: Object.hashAll),
    );
    if (_previous == null || !_same(_previous!, sample)) _revision++;
    _previous = sample;
    final prior = seen[sample];
    if (prior == null) {
      seen[sample] = _revision;
      return null;
    }
    return prior == _revision ? ProgressFailure.stalled : ProgressFailure.loop;
  }
}
