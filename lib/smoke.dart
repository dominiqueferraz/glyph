part of 'engine.dart';

// Parcels move after all the solids, so the same faces apply to every
// particle in one step. Keep fractional positions and waterlines exact.
class _ParcelFaces {
  _ParcelFaces(HeatEngine engine)
    : walls = engine.walls,
      width = engine.walls.first.length,
      banks = engine._bankFaces {
    // Puffs test these faces many times per step. Read walls, outlets and
    // partially filled cells once.
    fixed = List<bool>.filled(width * walls.length, false);
    for (var row = 0; row < walls.length; row++) {
      for (var col = 0; col < width; col++) {
        fixed[row * width + col] = engine._fixedWall(col, row);
      }
    }
    outlet = [for (var col = 0; col < width; col++) engine.isOutlet(col)];
    for (final cell in engine._cells) {
      if (cell is Body && !cell.solid && cell.property != Property.liquid) {
        continue;
      }
      if (cell.top != cell.row ||
          cell is Body && cell.property == Property.liquid ||
          cell.row < 0 ||
          cell.row >= walls.length ||
          cell.column < 0 ||
          cell.column + cell.width > width) {
        partial.add(cell);
        final liquid = cell is Body && cell.property == Property.liquid;
        final gap = liquid ? cell.gap : 0.0;
        partialFaces.addAll([
          cell.column.toDouble(),
          (cell.column + cell.width).toDouble(),
          cell.top,
          cell.bottom,
          // Solid cells always block. Liquid blocks below its waterline.
          cell is! Body || cell.solid
              ? double.negativeInfinity
              : liquid && gap < 1
              ? cell.top + gap
              : double.infinity,
        ]);
        continue;
      }
      final catches = engine.hasProperty(cell, Property.supportsDeposits);
      for (var x = cell.column; x < cell.column + cell.width; x++) {
        final index = cell.row * width + x;
        blocked[index] = true;
        if (catches) ledge[index] = true;
      }
    }
  }

  final List<List<bool>> walls;
  final int width;
  final List<double> banks;
  late final List<bool> fixed, outlet;
  final partialFaces = <double>[];
  late final blocked = List<bool>.filled(width * walls.length, false);
  late final ledge = List<bool>.filled(width * walls.length, false);
  final partial = <ThermalCell>[];
  final sealed = <Body>{};

  bool supported(int x, int y) =>
      y >= walls.length || y >= 0 && (walls[y][x] || ledge[y * width + x]);

  // The same test as HeatEngine._smokeFits, read from this step's faces.
  bool fits(double x, double y) {
    const r = Parcel.smokeRadius - 1e-9;
    final left = (x - r).floor(), right = (x + r).floor();
    if (left < 0 || right >= width || y + r >= walls.length) return false;
    final bottom = (y + r).floor();
    for (var row = (y - r).floor(); row <= bottom; row++) {
      for (var col = left; col <= right; col++) {
        if (row < 0) {
          if (!outlet[col]) return false;
          continue;
        }
        final i = row * width + col;
        if (fixed[i] || row < y + r && blocked[i]) return false;
      }
      if (left != right && row >= 0) {
        final bank = banks[row * (width + 1) + right];
        if (!bank.isNaN && y + r > row + 1 - bank) return false;
      }
    }
    final faces = partialFaces;
    for (var i = 0; i < faces.length; i += 5) {
      if (faces[i] > right ||
          faces[i + 1] <= left ||
          faces[i + 3] <= y - r ||
          faces[i + 2] >= y + r) {
        continue;
      }
      if (faces[i + 4] < y + r) return false;
    }
    return true;
  }
}

extension _Smoke on HeatEngine {
  // Test the whole puff, including both sides of a corner. Use actual faces
  // for falling bodies and the current waterline for partially filled cells.
  bool _smokeFits(double x, double y, _ParcelFaces? faces) {
    if (faces != null) return faces.fits(x, y);
    const r = Parcel.smokeRadius - 1e-9;
    final left = (x - r).floor(), right = (x + r).floor();
    if (left < 0 || right >= walls.first.length || y + r >= walls.length) {
      return false;
    }
    for (var row = (y - r).floor(); row <= (y + r).floor(); row++) {
      for (var col = left; col <= right; col++) {
        if (row < 0 ? !isOutlet(col) : _fixedWall(col, row)) return false;
        if (faces != null &&
            row >= 0 &&
            row < y + r &&
            faces.blocked[row * faces.width + col]) {
          return false;
        }
      }
      if (left != right) {
        final bank = banks[(right, row)];
        if (bank != null && y + r > row + 1 - bank) return false;
      }
    }
    for (final cell in faces?.partial ?? _cells) {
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
      if (!_smokeFits(x, y, null)) continue;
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
  double _alongLedge(Parcel p, double nextY, _ParcelFaces faces) {
    var left = true, right = true;
    for (var d = .5; left || right; d += .5) {
      left = left && _smokeFits(p.x - d, p.y, faces);
      right = right && _smokeFits(p.x + d, p.y, faces);
      final upLeft = left && _smokeFits(p.x - d, nextY, faces);
      final upRight = right && _smokeFits(p.x + d, nextY, faces);
      if (upLeft && (!upRight || p.drift < 0)) return -.8;
      if (upRight) return .8;
    }
    return 0;
  }

  void _moveSmoke(Parcel p, _ParcelFaces faces) {
    if (p._emitter case final body?) {
      // A cell's trapped puffs test the same four faces. Matter cannot
      // move between parcels, so retry a closed emitter once per step.
      if (faces.sealed.contains(body)) {
        p.previousY = p.y = body.top + Parcel.smokeRadius;
        return;
      }
      _releaseSmoke(body, p);
      if (p.confined) faces.sealed.add(body);
      return;
    }
    final nextY = p.y + p.rise / HeatEngine.hz;
    if (_smokeFits(p.x, nextY, faces)) {
      p.y = nextY;
      p.vy = p.rise;
      p.vx = p.drift;
    } else {
      p.vy = 0;
      p.vx = _alongLedge(p, nextY, faces);
    }
    final nextX = p.x + p.vx / HeatEngine.hz;
    if (p.vx != 0 && _smokeFits(nextX, p.y, faces)) {
      p.x = nextX;
    } else {
      p.vx = 0;
    }
  }
}
