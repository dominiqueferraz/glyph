import 'dart:collection';

enum ProgressFailure { stalled, loop }

typedef _Sample = ({Object phase, List<Object> state, int revision});

/// Keep exact recent matches for short loops. Brent's doubling checkpoint
/// also catches cycles longer than the window without retaining every step.
class ProgressMonitor {
  final _recent = Queue<_Sample>();
  _Sample? _first, _checkpoint;
  int _span = 1, _age = 0;

  void clear() {
    _recent.clear();
    _first = _checkpoint = null;
    _span = 1;
    _age = 0;
  }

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
    bool changed = false,
  }) {
    final values = List<Object>.unmodifiable(state);
    final last = _recent.lastOrNull;
    final revision =
        (last?.revision ?? 0) +
        (changed || last == null || !_same(last.state, values) ? 1 : 0);
    final sample = (phase: phase, state: values, revision: revision);
    bool matches(_Sample old) => old.phase == phase && _same(old.state, values);
    final first = _first ??= sample;
    if (last != null && matches(first)) {
      return first.revision == revision
          ? ProgressFailure.stalled
          : ProgressFailure.loop;
    }
    final anchor = _checkpoint;
    if (anchor != null && matches(anchor)) {
      return anchor.revision == revision
          ? ProgressFailure.stalled
          : ProgressFailure.loop;
    }
    for (final old in _recent) {
      if (matches(old)) {
        return old.revision == revision
            ? ProgressFailure.stalled
            : ProgressFailure.loop;
      }
    }
    if (anchor == null || ++_age >= _span) {
      _checkpoint = sample;
      if (anchor != null) _span *= 2;
      _age = 0;
    }
    if (_recent.length == 32) _recent.removeFirst();
    _recent.add(sample);
    return null;
  }
}
