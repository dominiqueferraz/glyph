import 'inspection.dart' show amount;
import 'shaft.dart';

typedef Prompt = ({String title, String detail});

extension Lesson on Level {
  bool get guided => example(null) != null;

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
      _ => throw StateError('No introduction for $title'),
    };
    return (
      title: switch (this) {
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
      _ => throw StateError('Invalid heat target'),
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
    if (marks.any((m) => !m.isEmpty && m.parts == null)) {
      return (
        title: 'Check the drawing',
        detail: 'Use one action, a target and a reach.',
      );
    }
    if (program.length > 1) {
      return (
        title: 'Pip tries glyphs from left to right',
        detail: 'Each glyph sees earlier changes.',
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
        title: 'Pip keeps checking from left to right',
        detail: 'If a glyph can’t act, Pip skips it for free.',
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
    if (level == Level.siphon && flows.any((f) => f.toWater > 0)) {
      return (
        title: 'Hot slag warms the water',
        detail: 'As the glass cools, water can turn to steam.',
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
        detail: 'The falling glass stays hot enough to melt ice.',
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
    if (casts.length > 2) {
      String row(Iterable<GlyphCast> group) => group
          .map((cast) {
            final slot = instructions.indexOf(cast.rule) + 1;
            return 'Glyph $slot · ${amount(cast.amount / quanta)} heat';
          })
          .join('   ');
      return (title: row(casts.take(2)), detail: row(casts.skip(2)));
    }
    if (casts.length == 2) {
      return (title: _summary(casts.first), detail: _summary(casts.last));
    }
    final cast = casts.single;
    final rule = cast.rule;
    final first = cast.transfers.keys.first;
    final split = cast.transfers.length > 1;
    final title = _summary(cast);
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
    return (title: title, detail: detail);
  }

  String _summary(GlyphCast cast) {
    final rule = cast.rule;
    final transfers = cast.transfers;
    final slot = instructions.indexOf(rule) + 1;
    final prefix = program.length > 1 ? 'Glyph $slot · ' : '';
    final first = transfers.keys.first;
    final split = transfers.length > 1;
    final cells = split
        ? '${transfers.length} cells'
        : first is Body &&
              first.meltsToWater &&
              rule.target == Property.meltable
        ? 'ice'
        : material(first);
    final heat = amount(cast.amount / quanta);
    final title = switch (rule.action) {
      HeatAction.give => 'Pip → $cells · $heat heat',
      HeatAction.take => '$cells → Pip · $heat heat',
      HeatAction.transfer => '${material(cast.donor!)} → $cells · $heat heat',
    };
    return '$prefix$title';
  }
}
