import 'dart:collection';

enum ProgressFailure { stalled, loop }

typedef _Sample = ({
  Object phase,
  List<Object> state,
  int hash,
  int revision,
  int step,
});

/// Retain the first visit to every exact state for this run. A hash only
/// selects candidates. Phase and every state field must compare equal.
class ProgressMonitor {
  final _history = HashSet<_Sample>(
    hashCode: (s) => Object.hash(s.phase, s.hash),
    equals: (a, b) => a.phase == b.phase && _same(a.state, b.state),
  );
  _Sample? _last;
  int? repeatedStep;

  // Element zero can be a separate pose when the caller also wants to
  // distinguish motion of the core from changes in its environment.
  int _unchanged = 0;
  int get unchangedBeats => _unchanged;

  void clear() {
    _unchanged = 0;
    repeatedStep = null;
    _history.clear();
    _last = null;
  }

  static bool _same(List<Object> a, List<Object> b, [int start = 0]) {
    if (a.length != b.length) return false;
    for (var i = start; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  ProgressFailure? observe({
    required Object phase,
    required Iterable<Object> state,
    int step = 0,
    bool changed = false,
    bool trackWorld = false,
  }) {
    final last = _last;
    final values = List<Object>.of(state, growable: false);
    // Most cell records are unchanged between beats. Reuse those immutable
    // values while keeping the list itself private to this snapshot.
    if (last != null) {
      for (var i = 0; i < values.length && i < last.state.length; i++) {
        if (values[i] == last.state[i]) values[i] = last.state[i];
      }
    }
    final hash = Object.hashAll(values);
    bool sameState(_Sample old) => old.hash == hash && _same(old.state, values);
    if (trackWorld) {
      _unchanged = last != null && _same(last.state, values, 1)
          ? _unchanged + 1
          : 0;
    }
    final revision =
        (last?.revision ?? 0) +
        (changed || last == null || !sameState(last) ? 1 : 0);
    final sample = (
      phase: phase,
      state: values,
      hash: hash,
      revision: revision,
      step: step,
    );
    _last = sample;
    if (!_history.add(sample)) {
      final old = _history.lookup(sample)!;
      repeatedStep = old.step;
      return old.revision == revision
          ? ProgressFailure.stalled
          : ProgressFailure.loop;
    }
    return null;
  }
}

/// A bounded reversal is only a reason to check for a permanent obstruction.
/// Neither the size of the excursion nor its duration proves a loop.
class RecoilWatch {
  double? _x, _y;
  static const window = 60;
  int _beats = 0, _turns = 0;
  List<Object> _contacts = const [];
  int _hits = 0;
  int _firstHit = 0;
  int beatsSinceFirstHit = 0;
  double _dx = 0, _dy = 0;

  void clear() {
    _x = _y = null;
    _beats = _turns = _hits = 0;
    _contacts = const [];
    _dx = _dy = 0;
  }

  bool observe(
    double x,
    double y,
    double vx,
    double vy,
    List<Object> contacts,
  ) {
    if (_x == null ||
        contacts.isNotEmpty &&
            _contacts.isNotEmpty &&
            !ProgressMonitor._same(contacts, _contacts) ||
        (x - _x!).abs() >= 1 ||
        (y - _y!).abs() >= 1) {
      clear();
      _x = x;
      _y = y;
    }
    if (contacts.isNotEmpty) {
      if (_contacts.isEmpty) _contacts = List.unmodifiable(contacts);
      if (_hits == 0) _firstHit = _beats;
      _hits++;
    }
    if (vx * _dx < 0 || vy * _dy < 0) _turns++;
    if (vx != 0) _dx = vx;
    if (vy != 0) _dy = vy;
    if (++_beats < window) return false;
    final check = _turns >= 6 && _hits >= 6;
    if (check) beatsSinceFirstHit = window - 1 - _firstHit;
    clear();
    return check;
  }
}

/// Compare three complete motion windows. Sampling only after a cast can
/// hide every reversal when the impulse always has the same sign.
class WobbleWatch {
  // In a still room, a contact that changes nothing shows up only as motion.
  // Compare bounds alone, allow a wider bounce and a contact-free chatter.
  // Nothing else can progress and no wind period needs covering, so half
  // the window length is enough.
  WobbleWatch({this.still = false}) : _window = still ? stillBeats : beats;
  final bool still;
  int beatsSinceFirstHit = 0;
  static const beats = 32; // two full wind periods
  static const stillBeats = 16;
  final int _window;
  final _history = Queue<_Excursion>();
  var _current = _Excursion();
  _Excursion? _onset;
  List<Object>? _world;
  double _dx = 0, _dy = 0;

  void clear() {
    _history.clear();
    _onset = null;
    _current = _Excursion();
    _world = null;
    _dx = _dy = 0;
  }

  void move(double x, double y, double dx, double dy) {
    if (_world == null) return;
    final e = _current;
    if (dx * _dx < 0 || dy * _dy < 0) e.turns++;
    if (dx != 0) _dx = dx;
    if (dy != 0) _dy = dy;
    e.include(x, y);
  }

  bool observe(
    List<Object> world,
    List<Object> hits,
    Iterable<Object> drops,
    Iterable<(double, double)> positions, {
    bool tidal = false,
    bool loaded = false,
    bool blocked = false,
  }) {
    if (tidal) {
      // Waves may alternate between a small number of fluid states.
      // Require the same complete set in three successive windows.
      _world = world;
      if (!_current.states.any((w) => ProgressMonitor._same(w, world))) {
        _current.states.add(world);
      }
    } else if (_world == null || !ProgressMonitor._same(_world!, world)) {
      if (_world != null) clear();
      _world = world;
      return false;
    }
    final e = _current;
    e.drops.addAll(drops);
    if (still && !blocked && hits.isNotEmpty) e.freeRecoil = true;
    var i = 0;
    for (final (x, y) in positions) {
      if (i == e.pieces.length) e.pieces.add(_Bounds());
      e.pieces[i++].include(x, y);
    }
    for (final hit in hits) {
      if (e.hits == 0) e.firstHit = e.age;
      e.hits++;
      e.targets.add(hit);
      if (e.last != null) e.transitions.add((e.last!, hit));
      e.last = hit;
    }
    if (++e.age < _window) return false;
    _current = _Excursion();
    final quiet = (tidal || still) && e.hits == 0;
    final span = still ? 3.0 : 1.25;
    if (e.turns < 3 ||
        still && e.canBreakAway(loaded) ||
        (e.hits < 3 && !quiet) ||
        e.right - e.left > span ||
        e.bottom - e.top > span) {
      _history.clear();
      _onset = null;
      return false;
    }
    // The same local wobble can begin long before the contact pattern
    // matches. Backdate the preview only, never the decision to stop.
    final onset = _onset;
    if (onset == null ||
        !onset.sameArea(e, loose: still) ||
        !still &&
            !(quiet && onset.hits == 0) &&
            !onset.targets.any(e.targets.contains)) {
      _onset = e;
      e.previewAge = _window - 1 - e.firstHit;
    } else {
      e.previewAge = _history.last.previewAge + _window;
    }
    _history.add(e);
    if (_history.length < 3) return false;
    final first = _history.removeFirst();
    final middle = _history.first;
    if (still &&
            loaded &&
            (first.targets.firstOrNull != e.targets.firstOrNull ||
                middle.targets.firstOrNull != e.targets.firstOrNull) ||
        !first.matches(e, loose: still) ||
        !middle.matches(e, loose: still) ||
        // A still room has no other progress to watch. Allow jitter of a
        // twentieth of a cell per window before calling it a slide.
        middle.drifting(first, e, by: still ? .05 : 0) ||
        still && middle.piecesDrifting(first, e)) {
      return false;
    }
    beatsSinceFirstHit = 2 * _window + first.previewAge;
    return true;
  }
}

class _Bounds {
  double left = double.infinity, top = double.infinity;
  double right = double.negativeInfinity, bottom = double.negativeInfinity;
  void include(double x, double y) {
    if (x < left) left = x;
    if (x > right) right = x;
    if (y < top) top = y;
    if (y > bottom) bottom = y;
  }

  bool close(_Bounds other, double tolerance) =>
      (left - other.left).abs() <= tolerance &&
      (right - other.right).abs() <= tolerance &&
      (top - other.top).abs() <= tolerance &&
      (bottom - other.bottom).abs() <= tolerance;

  // Overlapping excursions can still slide steadily towards an exit.
  // Check both edges so expansion around a fixed point is not drift.
  bool drifting(_Bounds a, _Bounds b, {double by = 0}) {
    bool advances(
      double lo,
      double hi,
      double startLo,
      double startHi,
      double endLo,
      double endHi,
    ) =>
        lo > startLo + by &&
            hi > startHi + by &&
            endLo > lo + by &&
            endHi > hi + by ||
        lo < startLo - by &&
            hi < startHi - by &&
            endLo < lo - by &&
            endHi < hi - by;
    return advances(left, right, a.left, a.right, b.left, b.right) ||
        advances(top, bottom, a.top, a.bottom, b.top, b.bottom);
  }

  // A loose piece can bob against a ledge. Require the same exact
  // turning limit on both axes to distinguish that from sliding.
  bool anchored(_Bounds b) =>
      right - left < .25 &&
      bottom - top < .25 &&
      (left == b.left || right == b.right) &&
      (top == b.top || bottom == b.bottom);
}

class _Excursion extends _Bounds {
  final pieces = <_Bounds>[];
  final targets = <Object>{};
  int age = 0, turns = 0, hits = 0, firstHit = 0;
  int previewAge = 0;
  Object? last;
  final transitions = <(Object, Object)>{};
  final drops = <Object>{};

  bool freeRecoil = false;

  bool canBreakAway(bool loaded) {
    if (hits == 0) return false;
    // A free bounce can still turn into an outlet (Low Tide). With cargo,
    // crossing a cell boundary can change which cast fires (Twin Lift).
    if (!loaded) return freeRecoil && top != bottom;
    return targets.length != 1 ||
        left.floor() != right.floor() ||
        top.floor() != bottom.floor();
  }

  final states = <List<Object>>[];
  bool stablePieces(_Excursion e) => pieces.indexed.every((p) {
    final b = p.$2, c = e.pieces[p.$1];
    if (states.isEmpty) return b.anchored(c) && c.anchored(b);
    return b.right - b.left < 1 &&
        b.bottom - b.top < 1 &&
        (b.left - c.left).abs() < .04 &&
        (b.top - c.top).abs() < .04 &&
        (b.right - c.right).abs() < .04 &&
        (b.bottom - c.bottom).abs() < .04;
  });
  bool matches(_Excursion e, {bool loose = false}) =>
      states.length == e.states.length &&
      states.every((w) => e.states.any((v) => ProgressMonitor._same(w, v))) &&
      (loose ||
          targets.length == e.targets.length &&
              targets.containsAll(e.targets) &&
              transitions.where(e.transitions.contains).length * 2 >=
                  (transitions.length > e.transitions.length
                      ? transitions.length
                      : e.transitions.length)) &&
      sameArea(e, loose: loose) &&
      (left - e.left).abs() < .25 &&
      (right - e.right).abs() < .25 &&
      (top - e.top).abs() < .25 &&
      (bottom - e.bottom).abs() < .25;

  bool piecesDrifting(_Excursion a, _Excursion b) =>
      pieces.indexed.any((p) => p.$2.drifting(a.pieces[p.$1], b.pieces[p.$1]));

  bool sameArea(_Excursion e, {bool loose = false}) =>
      pieces.length == e.pieces.length &&
      (loose
          ? pieces.indexed.every((p) => p.$2.close(e.pieces[p.$1], .25))
          : stablePieces(e)) &&
      drops.length == e.drops.length &&
      drops.containsAll(e.drops) &&
      left <= e.right &&
      right >= e.left &&
      top <= e.bottom &&
      bottom >= e.top;
}

/// Compare a slot with itself. Successive pushes in the same beat see
/// different incoming velocities even though Nib hasn't moved yet.
class PhaseWatch {
  PhaseWatch(this.hz);
  static const windowSeconds = 40;
  final int hz;
  final _windows = Queue<_PhaseWindow>();
  _PhaseWindow _now = _PhaseWindow();
  int _rippleCount = 0;
  List<Object>? _world;
  int? _start;
  double _dx = 0, _dy = 0;
  int? get start => _start;
  bool get recurring =>
      _windows.isNotEmpty ||
      _now.turns >= 6 && _now.phases.values.any((sample) => sample.count >= 6);

  void clear() {
    if (_start == null && _now.phases.isEmpty) return;
    _world = null;
    _start = null;
    _windows.clear();
    _now = _PhaseWindow();
    _dx = _dy = 0;
  }

  void move(double x, double y, double dx, double dy) {
    if (_start == null) return;
    _now.include(x, y);
    if (_dx * dx < 0 || _dy * dy < 0) _now.turns++;
    if (dx != 0) _dx = dx;
    if (dy != 0) _dy = dy;
  }

  void hit(
    Object slot,
    Object target,
    double x,
    double y,
    double vx,
    double vy,
    double ix,
    double iy,
  ) {
    final sample = _now.phases.putIfAbsent((slot, target), _Phase.new);
    sample.include(x, y);
    sample.speed.include(vx, vy);
    sample.kick.include(ix, iy);
    sample.count++;
  }

  bool observe(
    int step,
    List<Object> world, {
    Object? immersion,
    List<double> ripples = const [],
    bool canConfirm = true,
    bool allowAnchoredWaves = false,
  }) {
    if (_world != null &&
        (_rippleCount != ripples.length ||
            !ProgressMonitor._same(_world!, world))) {
      clear();
      return false;
    }
    if (_start == null) {
      if (_now.phases.isEmpty) return false;
      _start = step;
      _world = world;
      _rippleCount = ripples.length;
    }
    for (final (i, level) in ripples.indexed) {
      if (i == _now.ripples.length) _now.ripples.add(_Ripple());
      _now.ripples[i].sample(level);
    }
    if (immersion != null) _now.immersion.add(immersion);
    // Three complete windows, followed by at least one more physics tick.
    if (step - _start! <= (_windows.length + 1) * windowSeconds * hz) {
      return false;
    }
    final window = _now;
    if (window.turns < 6 ||
        window.phases.isEmpty ||
        window.right - window.left > 2.5 ||
        window.bottom - window.top > 1) {
      clear();
      return false;
    }
    _windows.add(window);
    _now = _PhaseWindow();
    if (_windows.length < 3) return false;
    final a = _windows.removeFirst(), b = _windows.first;
    if (canConfirm &&
        b.ripples.indexed.every(
          (p) => p.$2.recurs(
            a.ripples[p.$1],
            window.ripples[p.$1],
            allowAnchoredWaves,
          ),
        ) &&
        a.matches(b) &&
        a.matches(window) &&
        b.matches(window) &&
        (!b.drifting(a, window) || a.close(window, .01))) {
      return true;
    }
    _start = _start! + windowSeconds * hz;
    return false;
  }
}

class _Phase extends _Bounds {
  final speed = _Bounds(), kick = _Bounds();
  int count = 0;

  bool matches(_Phase other) =>
      count >= 3 &&
      other.count >= 3 &&
      (count - other.count).abs() <= 2 + count * .25 &&
      close(other, .1) &&
      speed.close(other.speed, .125) &&
      kick.close(other.kick, .04);
}

// A slow leak, one-way drift or a single settling movement is not a wave.
class _Ripple {
  double low = double.infinity, high = double.negativeInfinity;
  double? last;
  double direction = 0;
  int turns = 0;

  void sample(double level) {
    if (level < low) low = level;
    if (level > high) high = level;
    final delta = level - (last ?? level);
    if (delta * direction < 0) turns++;
    if (delta != 0) direction = delta;
    last = level;
  }

  bool recurs(_Ripple a, _Ripple c, bool allowAnchoredWaves) {
    final windows = [a, this, c];
    if (windows.every((w) => w.low == low && w.high == low)) return true;
    // A bobbing solid can displace more water, but it must return to
    // exactly the same limit in each of the three windows.
    final anchored =
        allowAnchoredWaves &&
        (windows.every((w) => w.low == low) ||
            windows.every((w) => w.high == high));
    if (windows.any(
      (w) => w.turns < 6 || w.high - w.low > (anchored ? 1 / 8 : 1 / 128),
    )) {
      return false;
    }
    if (windows.any((w) => windows.any((other) => w.low > other.high))) {
      return false;
    }
    return !((low > a.low && high > a.high && c.low > low && c.high > high) ||
        (low < a.low && high < a.high && c.low < low && c.high < high));
  }
}

class _PhaseWindow extends _Bounds {
  final ripples = <_Ripple>[];
  final immersion = <Object>{};
  final phases = <(Object, Object), _Phase>{};
  int turns = 0;
  bool matches(_PhaseWindow other) {
    if (phases.length != other.phases.length ||
        immersion.length != other.immersion.length ||
        !immersion.containsAll(other.immersion)) {
      return false;
    }
    if (close(other, .1) &&
        phases.entries.every((e) {
          final sample = other.phases[e.key];
          return sample != null && e.value.matches(sample);
        })) {
      return true;
    }
    // Contact may alternate between faces. Compare each slot's total
    // cadence as well as the range of reactions on every face.
    if (!close(other, .25) ||
        phases.keys.map((k) => k.$1).toSet().length >= phases.length ||
        phases.keys.map((k) => k.$2).toSet().length < 2) {
      return false;
    }
    final counts = <Object, int>{}, previous = <Object, int>{};
    for (final e in phases.entries) {
      final sample = other.phases[e.key];
      if (sample == null ||
          !e.value.close(sample, .25) ||
          !e.value.kick.close(sample.kick, .18) ||
          !e.value.speed.close(sample.speed, .8)) {
        return false;
      }
      final slot = e.key.$1;
      counts[slot] = (counts[slot] ?? 0) + e.value.count;
      previous[slot] = (previous[slot] ?? 0) + sample.count;
    }
    return counts.entries.every(
      (e) =>
          e.value >= 6 && (previous[e.key]! - e.value).abs() <= e.value * .15,
    );
  }
}
