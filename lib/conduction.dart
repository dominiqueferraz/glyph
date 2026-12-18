part of 'engine.dart';

/// One unit of sensible heat per square raises temperature by one unit.
/// Keep passive exchange separate from the cost of a glyph.
sealed class ThermalCell {
  ThermalCell({this.conductivity = 1}) : assert(conductivity > 0);
  final int conductivity;
  bool get conductive => inPlace && conductivity > 0;
  int get column;
  int get initialRow;
  double _drop = 0, _fallSpeed = 0;
  bool get falling => _fallSpeed > 0;
  int get row => top.round();
  double get top => initialRow + _drop;
  double get bottom => top + 1;

  // Use the same pair of confirmed poses as Nib and the particles.
  double? _previousTop;
  double topAt(double blend) =>
      top + ((_previousTop ?? top) - top) * (1 - blend);
  double leftAt(double blend) => column.toDouble();
  bool spans(double x) =>
      column < x + HeatEngine.radius && column + width > x - HeatEngine.radius;
  int get width;
  int get heat;
  // Signed energy in quanta. Ordinary stores start at zero when empty.
  int get thermalEnergy => heat;
  int get headroom;
  bool get inPlace;
  int conducted = 0;
}

typedef _Contact = (ThermalCell, ThermalCell);

List<_Contact> _thermalContacts(List<ThermalCell> cells) {
  // Keep the original contact graph for conservative stall checks.
  // A falling cell takes precedence over a spent body at its landing.
  // Moving blocks rebuild this graph on every step, so index a flat grid
  // in row-major order instead of hashing and sorting grid positions.
  final contacts = <_Contact>[];
  if (cells.isEmpty) return contacts;
  var minX = cells.first.column, maxX = minX;
  var minY = cells.first.row, maxY = minY;
  for (final cell in cells) {
    minX = math.min(minX, cell.column);
    maxX = math.max(maxX, cell.column + cell.width - 1);
    minY = math.min(minY, cell.row);
    maxY = math.max(maxY, cell.row);
  }
  final columns = maxX - minX + 1;
  final grid = List<ThermalCell?>.filled(columns * (maxY - minY + 1), null);
  for (final cell in cells) {
    for (var i = 0; i < cell.width; i++) {
      final key = (cell.row - minY) * columns + cell.column + i - minX;
      final present = grid[key];
      if (cell is Body &&
          cell.property == Property.liquid &&
          present is Body &&
          present.solid) {
        continue;
      }
      if (cell is Body && !cell.solid && cell.property != Property.liquid) {
        grid[key] ??= cell;
      } else {
        grid[key] = cell;
      }
    }
  }
  for (var key = 0; key < grid.length; key++) {
    final a = grid[key];
    if (a == null) continue;
    final x = key % columns;
    // Right neighbour, then the one below. Faces still need to touch:
    // rounded grid neighbours can have air between them.
    final right = x + 1 < columns ? grid[key + 1] : null;
    if (right != null && right != a) {
      final left = a is Body ? a.left : a.column.toDouble();
      final start = right is Body ? right.left : right.column.toDouble();
      if (start - (left + a.width) <= 1e-9) contacts.add((a, right));
    }
    final below = key + columns < grid.length ? grid[key + columns] : null;
    if (below != null && below != a && below.top - a.bottom <= 1e-9) {
      contacts.add((a, below));
    }
  }
  return contacts;
}

extension _Conduction on HeatEngine {
  int _share(int difference, {int rate = 1, int width = 1}) =>
      math.max(1, (difference * rate) ~/ (8 * width));

  // The pane's original cell stays empty. Only the displaced glass at
  // its actual landing site exchanges heat with ice or liquid.
  Iterable<(Flow, Body)> get _slagContacts sync* {
    for (final flow in flows) {
      if (!hasProperty(flow, Property.hot)) continue;
      for (final body in bodies) {
        if (body.headroom <= 0 ||
            flow.heat * body.width - body.heat <= body.width) {
          continue;
        }
        final contact = body.property == Property.liquid
            ? flow.touchesWater(body)
            : body.meltsToWater &&
                  hasProperty(body, Property.supportsDeposits) &&
                  flow.restsOn(body);
        if (contact) yield (flow, body);
      }
    }
  }

  void _conductSlag() {
    if (flows.isEmpty) return;
    final changes = <Body, int>{};
    for (final (flow, body) in _slagContacts) {
      final pending = changes[body] ?? 0;
      final difference = flow.heat * body.width - body.heat - pending;
      final balance = difference ~/ (body.width + 1);
      final share = math.min(
        body.headroom - pending,
        math.min(balance, _share(difference, width: body.width)),
      );
      if (share <= 0) continue;
      if (body.property == Property.liquid) {
        flow.toWater += share;
      } else {
        flow.toIce += share;
      }
      body.conducted += share;
      changes[body] = pending + share;
    }
    if (changes.isNotEmpty) _applyHeat(changes);
  }

  // Melting ice has no sensible heat to pass on.
  int _sensible(ThermalCell cell, [int? pending]) =>
      cell is Body && cell.atMeltingPoint ? 0 : cell.heat + (pending ?? 0);

  void _conduct() {
    final changes = <ThermalCell, int>{};
    // Account for simultaneous heat leaving a nearly full cell before
    // capping incoming heat. Keep the original order at equal temperature.
    // Read each edge's starting heat once; the comparator runs many times.
    final keys = [
      for (final (a, b) in _contacts) math.max(_sensible(a), _sensible(b)),
    ];
    final order = List<int>.generate(_contacts.length, (i) => i)
      ..sort((i, j) {
        final diff = keys[i].compareTo(keys[j]);
        return diff == 0 ? i.compareTo(j) : diff;
      });
    for (final index in order) {
      final (a, b) = _contacts[index];
      if (!a.conductive || !b.conductive) continue;
      // At a water–ice interface the ice stays at its melting point.
      // Heat already absorbed towards fusion cannot flow back into the pool.
      if (a is Body && b is Body) {
        final (water, ice) = a.property == Property.liquid ? (a, b) : (b, a);
        if (water.property == Property.liquid &&
            ice.meltsToWater &&
            ice.solid) {
          if (water.heat <= 0 || water.row > ice.row && water.gap > 0) continue;
          final contact = water.row == ice.row ? 1 - water.gap : 1.0;
          final available = water.heat + (changes[water] ?? 0);
          final room = ice.headroom - (changes[ice] ?? 0);
          final amount = math.min(
            _share((water.heat * contact).round(), width: water.width),
            math.min(available, room),
          );
          if (amount > 0) {
            changes[water] = (changes[water] ?? 0) - amount;
            changes[ice] = (changes[ice] ?? 0) + amount;
          }
          continue;
        }
      }
      // Use the same starting temperatures for every edge, so identical
      // neighbours warm equally. Ordinary edges take 1/8 of the difference.
      final diff = _sensible(a) * b.width - _sensible(b) * a.width;
      if (diff == 0) continue;
      final (hot, cold) = diff > 0 ? (a, b) : (b, a);
      if (hot is Body && hot.atMeltingPoint) continue;
      final rate = math.max(a.conductivity, b.conductivity);
      final share = _share(diff.abs(), rate: rate, width: a.width * b.width);
      // Include other pending transfers in the cap. Never cross the
      // balance point, even when rounding down to the last heat quantum.
      final outgoing = _sensible(hot, changes[hot]);
      final incoming = _sensible(cold, changes[cold]);
      final balance =
          (outgoing * cold.width - incoming * hot.width) ~/
          (hot.width + cold.width);
      final room = cold.headroom - (changes[cold] ?? 0);
      final amount = math.min(share, math.min(balance, room));
      if (amount <= 0) continue;
      changes[hot] = (changes[hot] ?? 0) - amount;
      changes[cold] = (changes[cold] ?? 0) + amount;
    }
    if (changes.isEmpty) return;
    final bodyHeat = <Body, int>{};
    changes.forEach((cell, delta) {
      cell.conducted += delta;
      if (cell is Body) bodyHeat[cell] = delta;
    });
    _applyHeat(bodyHeat);
  }
}
