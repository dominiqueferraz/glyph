part of 'engine.dart';

/// Derive each property from the current state. A thaw or loss of support
/// must be visible to the next query without updating a second set of flags.
extension MaterialProperties on HeatEngine {
  bool hasProperty(Object item, Property property) => switch (property) {
    Property.heavy => switch (item) {
      (int col, int row) =>
        row >= 0 &&
            row < walls.length &&
            col >= 0 &&
            col < walls[row].length &&
            _fixedWall(col, row),
      HeatSource source => !source.isLava,
      Body b =>
        b.solid && (attached(b) || b.movingMass > HeatEngine.payloadLimit),
      Load l => l.mass > HeatEngine.payloadLimit,
      _ => false,
    },
    Property.wet => moistureOf(item) > 0,
    Property.hot => switch (item) {
      ThermalCell cell => cell.inPlace && cell.heat > 0,
      Flow flow => flow.heat > 0,
      Runoff drop => flows.any((f) => f.rivulets.contains(drop) && f.heat > 0),
      _ => false,
    },
    Property.needsAttachment =>
      item is Body &&
              item.solid &&
              !item.free &&
              !item.divisible &&
              (item.hangs ||
                  sockets.contains((item.initialColumn, item.initialRow))) ||
          item is HeatSource &&
              !item.isLava &&
              sockets.contains((item.column, item.initialRow)),
    Property.needsCeiling => item is Body && item.solid && item.hangs,
    Property.retainsLiquid => switch (item) {
      HeatSource source => !source.isLava,
      Body b => b.solid && !b.hangs && b.poreCapacity == 0,
      _ => false,
    },
    Property.supportsDeposits =>
      item is HeatSource || item is Body && item.solid && item.supportsDeposits,
    Property.spillable => switch (item) {
      HeatSource source => source.isLava,
      Body b => b.property == Property.liquid && b.inPlace,
      Flow f => !f.settled && (!f.caught || f.coating),
      Runoff drop =>
        drop.landedAt == null && !_immersed(drop.x, drop.y, drop.radius),
      Condensate bead => bead.phase != Phase.vapour,
      _ => false,
    },
    _ => item is Body && item.inPlace && item.property == property,
  };
}
