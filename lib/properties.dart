part of 'engine.dart';

/// Derive each property from the current state. A thaw or loss of support
/// must be visible to the next query without updating a second set of flags.
extension MaterialProperties on HeatEngine {
  // Swimming changes clearance for Nib only. Buoyancy, scoops and heat
  // still use the actual liquid surface.
  bool canPass(Body b) => frost && b.property == Property.liquid
      ? 1 - b.iceDepth >= HeatEngine.minimumGap
      : b.passable;

  bool hasProperty(Object item, Property property) => switch (property) {
    Property.wetFlammable =>
      hasProperty(item, Property.flammable) && hasProperty(item, Property.wet),
    Property.looseWet =>
      hasProperty(item, Property.loose) && hasProperty(item, Property.wet),
    Property.looseElectrical =>
      hasProperty(item, Property.loose) &&
          hasProperty(item, Property.electrical),
    Property.heavy => switch (item) {
      (int col, int row) =>
        row >= 0 &&
            row < walls.length &&
            col >= 0 &&
            col < walls[row].length &&
            _fixedWall(col, row),
      HeatSource source => !source.molten,
      Body b =>
        b.solid && (attached(b) || b.movingMass > HeatEngine.payloadLimit),
      Load l => l.mass > HeatEngine.payloadLimit,
      _ => false,
    },
    Property.loose => item is Body && item.solid && !attached(item),
    Property.porous =>
      item is Body ? item.porous : circuit?.pads[item]?.exposed ?? false,
    Property.absorbent =>
      item is Body ? item.absorbent : circuit?.pads[item]?.exposed ?? false,
    Property.capillary =>
      item is Body ? item.capillary : circuit?.pads[item]?.wick ?? false,
    Property.soluble =>
      item is Body ? item.soluble : (circuit?.pads[item]?.stopUnits ?? 0) > 0,
    Property.solutionSaturated => item is Solution && item.solutionSaturated,
    Property.saturated => item is Body && item.saturated,
    Property.pressurized => (stores?.tanks[item]?.units ?? 0) > 0,
    Property.refillable => (stores?.tanks[item]?.units ?? quanta) < quanta,
    Property.charged => circuit?.charged.contains(item) ?? false,
    Property.chargeable =>
      circuit?.stores.contains(item) == true &&
          !circuit!.charged.contains(item),
    Property.electrical => switch (item) {
      HeatSource s => !s.isLava,
      Body b when b.conductingCarbon && b.solid => true,
      Solution s when s.waterUnits > 0 && s.soluteUnits > 0 => true,
      _ => circuit?.conducts(item) ?? false,
    },
    // A fully folded rush still holds water for a scoop, but its dry
    // fibres have no exposed face for a flame glyph.
    Property.flammable when item is Body =>
      item.inPlace &&
          (item.property == Property.flammable ||
              item.combustible && item.property == Property.meltable) &&
          (item.contraction == 0 || item.faceBottom > item.faceTop),
    Property.liquid when item is HeatSource => item.molten,
    Property.liquid when item is Flow || item is Runoff || item is Condensate =>
      hasProperty(item, Property.spillable),
    Property.conductive => item is ThermalCell && item.conductive,
    Property.liquid when item is Load =>
      item.property == Property.liquid && item.volume > 0,
    Property.wet =>
      (circuit?.pads[item]?.waterUnits ?? 0) > 0 || moistureOf(item) > 0,
    Property.hot => switch (item) {
      ThermalCell cell => cell.inPlace && cell.thermalEnergy > 0,
      Load load => load.volume > 0 && load.heat > 0,
      Flow flow => flow.heat > 0,
      Runoff drop => flows.any((f) => f.rivulets.contains(drop) && f.heat > 0),
      _ => false,
    },
    Property.needsAttachment =>
      item is Body &&
              item.solid &&
              !item.free &&
              !item.divisible &&
              (item.frozenBed ||
                  item.hangs ||
                  sockets.contains((item.initialColumn, item.initialRow))) ||
          item is HeatSource &&
              !item.isLava &&
              sockets.contains((item.column, item.initialRow)),
    Property.needsCeiling => item is Body && item.solid && item.hangs,
    Property.retainsLiquid => switch (item) {
      HeatSource source => !source.molten,
      Body b => b.solid && !b.hangs && !b.porous,
      _ => false,
    },
    Property.supportsDeposits =>
      item is HeatSource ||
          item is Body &&
              item.solid &&
              (item.supportsDeposits || item.frozenBed),
    Property.spillable => switch (item) {
      HeatSource source => source.molten,
      Body b => b.property == Property.liquid && b.inPlace,
      Flow f => f.mobile && (!f.caught || f.coating),
      Runoff drop =>
        drop.landedAt == null &&
            !_immersed(drop.x, drop.y, drop.radius) &&
            !flows.any((f) => !f.mobile && f.rivulets.contains(drop)),
      Condensate bead => bead.phase != Phase.vapour,
      _ => false,
    },
    _ => item is Body && item.inPlace && item.property == property,
  };
}
