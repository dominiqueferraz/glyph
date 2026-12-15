import 'inspection.dart' show amount;
import 'shaft.dart';

typedef Prompt = ({String title, String detail});

extension Lesson on Level {
  // Suggestions only. No part of the example goes into either editor.
  Rule? example(Property? otherTarget) => switch (this) {
    Level.kindling => const Rule(Property.flammable, Spell.ahead),
    Level.thinGlass => const Rule(Property.meltable, Spell.ahead),
    Level.firstLight => const Rule(
      Property.flammable,
      Spell.ahead,
      action: HeatAction.transfer,
      source: Property.hot,
    ),
    Level.siphon when otherTarget == Property.liquid => const Rule(
      Property.meltable,
      Spell.ahead,
    ),
    Level.siphon => const Rule(
      Property.liquid,
      Spell.ahead,
      action: HeatAction.transfer,
      source: Property.hot,
    ),
    _ => null,
  };

  Prompt get introduction {
    final detail = switch (this) {
      Level.kindling => 'Light the timber to open Pip’s exit.',
      Level.thinGlass => 'Melt the glass to clear Pip’s path.',
      Level.firstLight => 'Pip has 10 heat. Timber needs 12.',
      Level.siphon => 'Lower the water, then melt the glass.',
      Level.frozenSill => 'Switch from Meltable to Liquid.',
      Level.otherDiamond => 'Change reach to choose a path.',
      Level.foundry => 'Use Hot to draw from nearby iron.',
      Level.coldShoulder => 'Touching cells share their heat.',
      Level.longFuse => 'Heat the rope to light the timber.',
      Level.cistern => 'Burning its support can flood the path.',
      Level.thirstyBanks => 'As moss fills, the water level falls.',
      Level.firebreak => 'Heat dries the moss before it lights.',
      Level.heatThief => 'Drawing heat from iron slows the thaw.',
      Level.threeChimneys => 'Reach decides which cells get heat.',
    };
    return (
      title:
          hint ??
          switch (this) {
            Level.firstLight => 'Use the heat in lava',
            Level.siphon => 'Combine two glyphs',
            _ => 'Add a glyph',
          },
      detail: detail,
    );
  }
}

extension GlyphLesson on Rule {
  Prompt get meaning {
    final material = switch (target) {
      Property.flammable => 'flammable material',
      Property.liquid => 'liquid',
      Property.meltable => 'meltable material',
      Property.hot => 'hot material',
      Property.wet => throw StateError('Wet is not a target'),
    };
    final title = switch (action) {
      HeatAction.give => 'Pip gives heat to $material',
      HeatAction.take => 'Pip takes heat from $material',
      HeatAction.transfer =>
        'Move heat from ${source!.label} to ${target.label}',
    };
    return (
      title: title,
      detail: reach == Spell.ahead
          ? 'Ahead checks the next barrier.'
          : 'Nearby shares a pulse across matches.',
    );
  }
}

extension RunLesson on Attempt {
  Prompt get ready {
    if (marks.every((m) => m.isEmpty)) return level.introduction;
    if (marks.any((m) => m.parts == null)) {
      return (
        title: 'Check the drawing',
        detail: 'Use one action, a target and a reach.',
      );
    }
    if (program.length > 1) {
      return (
        title: 'One glyph acts per beat',
        detail: 'The next beat starts with the other glyph.',
      );
    }
    if (level == Level.siphon) {
      return (
        title: 'Add a second glyph',
        detail: program.single.target == Property.liquid
            ? 'The glass needs a Meltable target.'
            : 'Use Liquid to lower the water.',
      );
    }
    final rule = program.single;
    return (
      title: rule.meaning.title,
      detail: 'Press play. The glyph repeats while it can.',
    );
  }

  Prompt get waiting {
    if (sources.any((cell) => cell.isLava && cell.falling)) {
      return (
        title: 'Lava flows down',
        detail: 'It needs support directly below.',
      );
    }
    if (program.length > 1) {
      return (
        title: 'Pip checks each glyph in turn',
        detail: 'The first match acts. Skips cost no heat.',
      );
    }
    final rule = program.firstOrNull;
    if (rule?.action == HeatAction.transfer) {
      return (
        title: 'Waiting for a source and target',
        detail: 'The source must be visible in Pip’s 3×3.',
      );
    }
    if (rule?.reach == Spell.nearby) {
      return (
        title: 'Nearby checks Pip’s 3×3',
        detail: 'Only visible matches share a pulse.',
      );
    }
    return (
      title: 'Ahead checks the next barrier',
      detail: 'The glyph waits until it’s in reach.',
    );
  }

  // The first two rooms have just one barrier. Its state survives a pause
  // or a trip to Home even after the last glow has faded.
  Prompt? get reaction {
    if (carriedMass > 0) {
      return (
        title: 'Melted glass weighs Pip down',
        detail: 'Pip rises again as the glass drains.',
      );
    }
    if (level == Level.kindling && fuel.single.lit) {
      return (
        title: 'Three pulses lit the timber',
        detail: 'Pip gave 4 heat each time, 12 in all.',
      );
    }
    if (level == Level.thinGlass && panes.single.full) {
      return (
        title: 'The glass falls at 32 heat',
        detail: 'Pip stops giving heat as the path opens.',
      );
    }
    if (level == Level.firstLight && fuel.any((b) => b.lit)) {
      return (
        title: 'The timber caught fire',
        detail: 'Lava supplied the heat. Pip kept the flame.',
      );
    }
    return null;
  }

  String material(ThermalCell cell) => switch (cell) {
    HeatSource() => isIron(cell) ? 'iron' : 'lava',
    Body() => appearance(cell).name,
  };

  // Capture the event on the beat, before the next scan clears transfers.
  // Keep the explanation readable through the reaction and the climb.
  Prompt get pulseLesson {
    final rule = active!;
    final slot = instructions.indexOf(rule) + 1;
    final prefix = marks.length > 1 ? 'Glyph $slot · ' : '';
    final first = transfers.keys.first;
    final split = transfers.length > 1;
    final cells = split
        ? '${transfers.length} cells'
        : first is Body &&
              first.meltsToWater &&
              rule.target == Property.meltable
        ? 'ice'
        : material(first);
    final heat = amount(pulseCost / quanta);
    final title = switch (rule.action) {
      HeatAction.give => 'Pip → $cells · $heat heat',
      HeatAction.take => '$cells → Pip · $heat heat',
      HeatAction.transfer => '${material(donor!)} → $cells · $heat heat',
    };
    final detail = switch (first) {
      _ when rule.action == HeatAction.take =>
        'Pip refills by cooling the target.',
      _ when split => 'Nearby splits one pulse among them.',
      HeatSource() => 'Stored heat makes this cell Hot.',
      Body()
          when first.meltsToWater &&
              first.property == Property.liquid &&
              rule.target == Property.meltable =>
        'The ice melted. Liquid now matches.',
      Body() when first.property == Property.liquid =>
        first.passable
            ? 'The water is low enough to pass.'
            : first.evaporating
            ? 'Water turns to steam. The pool falls.'
            : 'The water warms before it boils.',
      Body() when level == Level.firstLight && !first.lit =>
        'Heat spreads into the adjoining timber.',
      Body() when first.lit =>
        'The ${material(first)} caught fire at ${first.heatLimit ~/ quanta} heat.',
      Body() when first.boundWater > 0 =>
        'Heat dries the moss before it burns.',
      Body() when first.full => 'The glass melts and falls onto the path.',
      Body() when first.warmup > 0 && first.received >= first.warmup =>
        'The glass softens, then falls at ${first.heatLimit ~/ quanta} heat.',
      Body() =>
        '${amount(first.received / quanta)} of ${first.heatLimit ~/ quanta} heat to ${first.property == Property.flammable ? "ignite" : "melt"}.',
    };
    return (title: '$prefix$title', detail: detail);
  }
}
