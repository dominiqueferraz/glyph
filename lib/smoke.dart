part of 'engine.dart';

extension _Smoke on HeatEngine {
  // Test the whole puff, including both sides of a corner. Use actual faces
  // for falling bodies and the current waterline for partially filled cells.
  bool _smokeFits(double x, double y) {
    const r = Parcel.smokeRadius - 1e-9;
    final left = (x - r).floor(), right = (x + r).floor();
    if (left < 0 || right >= walls.first.length || y + r > walls.length) {
      return false;
    }
    for (var row = (y - r).floor(); row <= (y + r).floor(); row++) {
      for (var col = left; col <= right; col++) {
        if (row < 0 ? !isOutlet(col) : _fixedWall(col, row)) return false;
      }
      if (left != right) {
        final bank = banks[(right, row)];
        if (bank != null && y + r > row + 1 - bank) return false;
      }
    }
    for (final cell in _cells) {
      if (cell.column > right ||
          cell.column + cell.width <= left ||
          cell.bottom <= y - r ||
          cell.top >= y + r) {
        continue;
      }
      if (cell is! Body || cell.solid) return false;
      if (cell.property == Property.liquid &&
          cell.gap < 1 &&
          cell.top + cell.gap < y + r) {
        return false;
      }
    }
    return true;
  }

  // A ceiling or another fuel cell may touch the top of the emitter.
  // Start on an exposed face instead of injecting smoke into its neighbour.
  void _emitSmoke(Body body, Parcel p) {
    particles.add(p);
    _releaseSmoke(body, p);
  }

  void _releaseSmoke(Body body, Parcel p) {
    const r = Parcel.smokeRadius;
    final left = body.column - r, right = body.column + body.width + r;
    for (final (x, y) in [
      (p.x, body.top - r),
      if (!body.solid) (p.x, body.top + r),
      (p.drift < 0 ? left : right, body.top + .25),
      (p.drift < 0 ? right : left, body.top + .25),
      (p.x, body.bottom + r),
    ]) {
      if (x == left || x == right) {
        final edge = x == left ? body.column : body.column + body.width;
        final bank = banks[(edge, y.floor())];
        if (bank != null && y + r > y.floor() + 1 - bank) continue;
      }
      if (!_smokeFits(x, y)) continue;
      p._emitter = null;
      p.previousX = p.x = x;
      p.previousY = p.y = y;
      p.vx = p.drift;
      p.vy = p.rise;
      return;
    }
    // Fully enclosed fuel retains the parcel, even while falling. Retry
    // when a neighbour burns away or the emitter itself opens.
    p._emitter = body;
    p.previousY = p.y = body.top + r;
    p.vx = p.vy = 0;
  }

  // Look along the underside of the ledge, stopping at the first wall
  // on each side. A sealed pocket retains its mass until a face opens.
  double _alongLedge(Parcel p, double nextY) {
    var left = true, right = true;
    for (var d = .5; left || right; d += .5) {
      left = left && _smokeFits(p.x - d, p.y);
      right = right && _smokeFits(p.x + d, p.y);
      final upLeft = left && _smokeFits(p.x - d, nextY);
      final upRight = right && _smokeFits(p.x + d, nextY);
      if (upLeft && (!upRight || p.drift < 0)) return -.8;
      if (upRight) return .8;
    }
    return 0;
  }

  void _moveSmoke(Parcel p, Set<Body> sealed) {
    if (p._emitter case final body?) {
      // A cell's trapped puffs test the same four faces. Matter cannot
      // move between parcels, so retry a closed emitter once per step.
      if (sealed.contains(body)) {
        p.previousY = p.y = body.top + Parcel.smokeRadius;
        return;
      }
      _releaseSmoke(body, p);
      if (p.confined) sealed.add(body);
      return;
    }
    final nextY = p.y + p.rise / HeatEngine.hz;
    if (_smokeFits(p.x, nextY)) {
      p.y = nextY;
      p.vy = p.rise;
      p.vx = p.drift;
    } else {
      p.vy = 0;
      p.vx = _alongLedge(p, nextY);
    }
    final nextX = p.x + p.vx / HeatEngine.hz;
    if (p.vx != 0 && _smokeFits(nextX, p.y)) {
      p.x = nextX;
    } else {
      p.vx = 0;
    }
  }
}
