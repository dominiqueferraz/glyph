import 'dart:ui';

import 'engine.dart';
import 'recognizer.dart';

typedef Composition = ({
  GlyphAction? action,
  Property? source,
  Property? target,
  Spell? reach,
});
const Composition emptySlot = (
  action: null,
  source: null,
  target: null,
  reach: null,
);

extension Reading on Composition {
  Spell? get program {
    if (this == emptySlot) return Spell.empty;
    if (action case PhysicalAction op) {
      if (source != null) return null;
      if (!op.needsReach) {
        return reach == null && target == null ? Spell.empty : null;
      }
      if (op == PhysicalAction.pickUp
          ? target != null
          : target != null && target != Property.heavy) {
        return null;
      }
      return reach == Spell.empty ? null : reach;
    }
    if (action == HeatAction.give &&
        target == Property.chargeable &&
        source == null) {
      return reach;
    }
    if (action == null || !Property.heatTargets.contains(target)) return null;
    if (action == HeatAction.transfer) {
      if (!Property.heatTargets.contains(source)) return null;
    } else if (source != null) {
      return null;
    }
    return reach;
  }
}

extension ActionStroke on GlyphAction {
  GlyphStroke get stroke => switch (this) {
    PhysicalAction.push => GlyphStroke.push,
    PhysicalAction.pull => GlyphStroke.pull,
    PhysicalAction.pickUp => GlyphStroke.pickUp,
    PhysicalAction.drop => GlyphStroke.drop,
    PhysicalAction.wait1 => GlyphStroke.wait1,
    PhysicalAction.wait2 => GlyphStroke.wait2,
    PhysicalAction.wait3 => GlyphStroke.wait3,
    HeatAction.give => GlyphStroke.give,
    HeatAction.take => GlyphStroke.take,
    HeatAction.transfer => GlyphStroke.transfer,
  };
}

extension ReachStroke on Spell {
  GlyphStroke get stroke => switch (this) {
    Spell.ahead => GlyphStroke.ahead,
    Spell.nearby => GlyphStroke.nearby,
    Spell.up => GlyphStroke.up,
    Spell.upRight => GlyphStroke.upRight,
    Spell.upLeft => GlyphStroke.upLeft,
    Spell.downRight => GlyphStroke.downRight,
    Spell.downLeft => GlyphStroke.downLeft,
    Spell.down => GlyphStroke.down,
    Spell.left => GlyphStroke.left,
    Spell.right => GlyphStroke.right,
    Spell.empty => throw StateError('No sign for an empty slot'),
  };
}

extension GlyphProperty on Property {
  GlyphStroke get stroke => switch (this) {
    Property.heavy => GlyphStroke.heavy,
    Property.flammable => GlyphStroke.flammable,
    Property.liquid => GlyphStroke.liquid,
    Property.meltable => GlyphStroke.meltable,
    Property.hot => GlyphStroke.hot,
    _ => throw StateError('No heat sign for $name'),
  };
}

/// Read the roles in any order, with material signs sorted left to right. An unknown or
/// conflicting symbol invalidates the whole mark, never just that symbol.
Composition? parseGlyph(
  Iterable<GlyphStroke?> symbols, {
  PipForm form = PipForm.flame,
}) {
  GlyphAction? action;
  Property? source, target;
  Spell? reach;
  var rings = 0;
  for (final symbol in symbols) {
    switch (symbol) {
      case null:
        return null;
      case GlyphStroke.heavy:
        if (target != null) return null;
        target = Property.heavy;
      case GlyphStroke.push ||
          GlyphStroke.pull ||
          GlyphStroke.pickUp ||
          GlyphStroke.drop ||
          GlyphStroke.wait1 ||
          GlyphStroke.wait2 ||
          GlyphStroke.wait3:
        if (action != null) return null;
        action = PhysicalAction.values.singleWhere((a) => a.stroke == symbol);
      case GlyphStroke.give || GlyphStroke.take || GlyphStroke.transfer:
        if (action != null) return null;
        action = HeatAction.values.singleWhere((a) => a.stroke == symbol);
      case GlyphStroke.flammable ||
          GlyphStroke.liquid ||
          GlyphStroke.meltable ||
          GlyphStroke.hot:
        if (source != null) return null;
        source = target;
        target = Property.heatTargets.singleWhere((p) => p.stroke == symbol);
      case GlyphStroke.nearby:
        // Accept older drawings that traced the ring twice.
        if (rings == 0 && reach != null) return null;
        if (++rings > 2) return null;
        reach = Spell.nearby;
      case GlyphStroke.upLeft ||
          GlyphStroke.upRight ||
          GlyphStroke.downLeft ||
          GlyphStroke.downRight ||
          GlyphStroke.up ||
          GlyphStroke.down ||
          GlyphStroke.left ||
          GlyphStroke.right ||
          GlyphStroke.ahead ||
          GlyphStroke.bracket:
        if (reach != null) return null;
        reach = symbol == GlyphStroke.bracket
            ? Spell.nearby
            : Spell.reaches.singleWhere((r) => r.stroke == symbol);
    }
  }
  if (action == null) return null;
  // An empty capacitor is the only recipient of Give in a circuit.
  if (action is HeatAction && !form.actions.contains(action)) return null;
  if (action == HeatAction.give && form.implicitGiveTarget != null) {
    if (target != null) return null;
    target = form.implicitGiveTarget;
  }
  final Composition result = (
    action: action,
    source: source,
    target: target,
    reach: reach,
  );
  return result.program == null ? null : result;
}

/// Original ink survives even when the parser cannot produce an instruction.
/// Coordinates use the same reference square on every screen.
class InkStroke {
  factory InkStroke(List<Offset> points) {
    final frozen = List<Offset>.unmodifiable(points);
    return InkStroke._(frozen, recognizeStroke(frozen));
  }
  const InkStroke._(this.points, this.symbol);

  final List<Offset> points;
  final GlyphStroke? symbol;
}

typedef InkLines = List<InkStroke>;

extension TransferPlacement on InkLines {
  Iterable<InkStroke> get materialSigns =>
      where((line) => Property.heatTargets.any((p) => p.stroke == line.symbol));

  // The editor can read the direction before the reach is drawn.
  InkLines? get transferSigns {
    final materials = materialSigns.toList();
    if (materials.length != 2) return null;
    Rect bounds(InkStroke line) =>
        (Path()..addPolygon(line.points, false)).getBounds();
    final a = bounds(materials.first), b = bounds(materials.last);
    if ((a.center.dx - b.center.dx).abs() < (a.width + b.width) / 4) {
      return null;
    }
    return a.center.dx < b.center.dx ? materials : materials.reversed.toList();
  }
}

class Inscription {
  const Inscription.empty() : parts = emptySlot, ink = null;
  const Inscription.assembled(Composition composition)
    : parts = composition,
      ink = null;
  factory Inscription.drawn(
    List<List<Offset>> lines, {
    PipForm form = PipForm.flame,
  }) => Inscription.fromStrokes(lines.map(InkStroke.new).toList(), form: form);

  factory Inscription.fromStrokes(
    InkLines lines, {
    PipForm form = PipForm.flame,
  }) {
    if (lines.isEmpty) return const Inscription.empty();
    final ink = InkLines.unmodifiable(lines);
    // Preserve original ink order for undo and rendering. Only Transfer
    // assigns roles by position, independent of which stroke came first.
    if (!ink.any((line) => line.symbol == GlyphStroke.transfer)) {
      return Inscription._(
        parseGlyph(ink.map((line) => line.symbol), form: form),
        ink,
      );
    }
    final materials = ink.transferSigns;
    if (materials == null) return Inscription._(null, ink);
    return Inscription._(
      parseGlyph([
        for (final line in ink)
          if (!materials.contains(line)) line.symbol,
        for (final line in materials) line.symbol,
      ], form: form),
      ink,
    );
  }
  const Inscription._(this.parts, this.ink);

  final Composition? parts;
  final InkLines? ink;
  bool get isEmpty => parts == emptySlot;
  Spell get reach => parts?.program ?? Spell.empty;

  Rule? compile() {
    if (parts?.action case PhysicalAction op) {
      if (parts!.program == null) return null;
      return Rule(parts!.target ?? Property.loose, reach, action: op);
    }
    final target = parts?.target;
    if (target == null || reach == Spell.empty) return null;
    return Rule(target, reach, action: parts!.action!, source: parts!.source);
  }
}
