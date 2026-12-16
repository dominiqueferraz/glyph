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

  // Use the same pair of confirmed poses as Pip and the particles.
  double? _previousTop;
  double topAt(double blend) =>
      top + ((_previousTop ?? top) - top) * (1 - blend);
  double leftAt(double blend) => column.toDouble();
  bool spans(double x) =>
      column < x + HeatEngine.radius && column + width > x - HeatEngine.radius;
  int get width;
  int get heat;
  int get headroom;
  bool get inPlace;
  int conducted = 0;
}

typedef _Contact = (ThermalCell, ThermalCell);

List<_Contact> _thermalContacts(List<ThermalCell> cells) {
  // Keep the original contact graph for conservative stall checks.
  // A falling cell takes precedence over a spent body at its landing.
  final grid = <_Cell, ThermalCell>{};
  for (final cell in cells) {
    for (var i = 0; i < cell.width; i++) {
      final key = (cell.column + i, cell.row);
      final present = grid[key];
      if (cell is Body &&
          cell.property == Property.liquid &&
          present is Body &&
          present.solid) {
        continue;
      }
      if (cell is Body && !cell.solid && cell.property != Property.liquid) {
        grid.putIfAbsent(key, () => cell);
      } else {
        grid[key] = cell;
      }
    }
  }
  final contacts = <_Contact>[];
  final positions = grid.keys.toList()
    ..sort(
      (a, b) => a.$2 == b.$2 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2),
    );
  for (final (x, y) in positions) {
    final a = grid[(x, y)]!;
    for (final neighbour in [(x + 1, y), (x, y + 1)]) {
      final b = grid[neighbour];
      if (b == null || a == b) continue;
      // Rounded grid neighbours can still have air between their faces.
      if (neighbour.$1 == x && b.top - a.bottom > 1e-9) continue;
      if (neighbour.$2 == y) {
        final left = a is Body ? a.left : a.column.toDouble();
        final right = b is Body ? b.left : b.column.toDouble();
        if (right - (left + a.width) > 1e-9) continue;
      }
      contacts.add((a, b));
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

  void _conduct() {
    final changes = <ThermalCell, int>{};
    // Account for simultaneous heat leaving a nearly full cell before
    // capping incoming heat. Keep the original order at equal temperature.
    final edges = _contacts.indexed.toList();
    int sourceHeat(_Contact pair) => math.max(pair.$1.heat, pair.$2.heat);
    edges.sort((a, b) {
      final diff = sourceHeat(a.$2).compareTo(sourceHeat(b.$2));
      return diff == 0 ? a.$1.compareTo(b.$1) : diff;
    });
    for (final (_, (a, b)) in edges) {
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
      final diff = a.heat * b.width - b.heat * a.width;
      if (diff == 0) continue;
      final (hot, cold) = diff > 0 ? (a, b) : (b, a);
      final rate = math.max(a.conductivity, b.conductivity);
      final share = _share(diff.abs(), rate: rate, width: a.width * b.width);
      // Include other pending transfers in the cap. Never cross the
      // balance point, even when rounding down to the last heat quantum.
      final outgoing = hot.heat + (changes[hot] ?? 0);
      final incoming = cold.heat + (changes[cold] ?? 0);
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
