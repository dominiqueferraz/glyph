part of 'engine.dart';

/// A fixed contact stores water in the same units as a carried scoop.
/// Feed tanks have insulated cases. Only exposed fibres bridge.
class ReefPad with Solution {
  ReefPad(this.material) {
    waterUnits = switch (material) {
      SparkMaterial.shoal => 4 * drip,
      SparkMaterial.rinse ||
      SparkMaterial.feed ||
      SparkMaterial.drain => Body.waterLatent,
      SparkMaterial.stop => drip,
      SparkMaterial.blend ||
      SparkMaterial.braid ||
      SparkMaterial.fresh => minimum,
      _ => 0,
    };
    if (material == SparkMaterial.stop) {
      soluteUnits = waterUnits;
      stopUnits = 3 * drip;
    } else if (material != SparkMaterial.fresh &&
        material != SparkMaterial.blend &&
        material != SparkMaterial.rinse) {
      soluteUnits = waterUnits ~/ 2;
    }
  }
  static const minimum = Body.waterLatent ~/ 4;
  static const drip = minimum ~/ 2;
  final SparkMaterial material;
  @override
  int waterUnits = 0;
  int stopUnits = 0;
  bool get cylinder =>
      material == SparkMaterial.sealed ||
      material == SparkMaterial.flooded ||
      material == SparkMaterial.stop;
  // The float displaces a full cell and weighs half a cell dry. In the
  // vented version the incoming water fills the shell instead of lifting it.
  bool get raised => switch (material) {
    SparkMaterial.sealed => waterUnits > Body.waterLatent ~/ 2,
    SparkMaterial.flooded => waterUnits < Body.waterLatent ~/ 2,
    SparkMaterial.stop => stopUnits > 0,
    _ => false,
  };
  bool get exposed => switch (material) {
    SparkMaterial.sealed ||
    SparkMaterial.flooded ||
    SparkMaterial.stop ||
    SparkMaterial.rinse => false,
    SparkMaterial.feed || SparkMaterial.grate => false,
    _ => true,
  };
  bool get conducts => cylinder
      ? !raised
      : exposed && waterUnits >= minimum && soluteUnits * 4 >= waterUnits;
  bool get wick => material == SparkMaterial.wick;
  int get retained => material == SparkMaterial.through || wick ? minimum : 0;

  int draw(int units) {
    final salt = _withdraw(units);
    waterUnits -= units;
    return salt;
  }

  void send(ReefPad target) {
    final units = math.min(
      drip,
      math.min(
        waterUnits - retained,
        Body.waterLatent -
            target.waterUnits -
            (target.material == SparkMaterial.blend ? minimum : 0),
      ),
    );
    if (units <= 0) return;
    target.soluteUnits += draw(units);
    target.waterUnits += units;
    final dissolved = math.min(target.stopUnits, target.solventUnits);
    target.stopUnits -= dissolved;
    target.soluteUnits += dissolved;
  }
}

extension ReefFlow on Circuit {
  // Visit outlets before their supplies. Newly arrived water travels at
  // most one absorbent cell per beat. Open grates store nothing.
  void flow() {
    if (pads.isEmpty) return;
    for (final entry in pads.entries) {
      final (x, y) = entry.key;
      if (!entry.value.wick) continue;
      final lower = pads[(x, y + 1)];
      if (lower != null &&
          (lower.wick || lower.material == SparkMaterial.feed)) {
        lower.send(entry.value);
      }
    }
    for (final cell in pads.keys.toList().reversed) {
      final source = pads[cell]!;
      if (source.material != SparkMaterial.feed &&
          source.material != SparkMaterial.rinse &&
          source.material != SparkMaterial.drain &&
          source.material != SparkMaterial.shoal &&
          source.material != SparkMaterial.through) {
        continue;
      }
      var y = cell.$2 + 1;
      while (fixed[(cell.$1, y)] == SparkMaterial.high ||
          pads[(cell.$1, y)]?.material == SparkMaterial.grate) {
        y++;
      }
      final lower = pads[(cell.$1, y)];
      if (lower != null && !lower.wick) source.send(lower);
    }
  }
}
