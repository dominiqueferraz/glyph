import 'inspection.dart' show amount;
import 'recognizer.dart';
import 'shaft.dart';

typedef Prompt = ({String title, String detail});

const _pushRight = (
  action: PhysicalAction.push,
  reach: Spell.right,
  target: null,
  source: null,
);
const _twoBeats = (
  action: PhysicalAction.wait2,
  reach: null,
  target: null,
  source: null,
);

extension Lesson on Level {
  // Hints only. Every level starts with an empty program and any escape counts.
  List<Composition> get physicalExamples => switch (this) {
    Level.corkLift => const [_pushRight],
    Level.interval => const [
      (
        action: PhysicalAction.push,
        reach: Spell.left,
        target: null,
        source: null,
      ),
      _twoBeats,
    ],
    Level.drawbridge => const [
      (
        action: PhysicalAction.pull,
        reach: Spell.downRight,
        target: null,
        source: null,
      ),
    ],
    Level.lastGrain => const [
      (
        action: PhysicalAction.pickUp,
        reach: Spell.left,
        target: null,
        source: null,
      ),
    ],
    Level.spillway => const [
      (
        action: PhysicalAction.pickUp,
        reach: Spell.downLeft,
        target: null,
        source: null,
      ),
      _twoBeats,
      (action: PhysicalAction.drop, reach: null, target: null, source: null),
    ],
    _ => const [],
  };

  Prompt? get materialLesson => switch (this) {
    Level.openCircuit => (
      title: 'Jumper',
      detail: 'Push to line up its top and bottom contacts.',
    ),
    Level.shortBranch => (
      title: 'Capacitor',
      detail: 'Wait for the pulse. Give + Nearby refills the capacitor.',
    ),
    Level.passingContact => (
      title: 'Heavy jumper',
      detail: 'Two pushes can carry it farther.',
    ),
    Level.steelReturn => (
      title: 'Steel',
      detail: 'Steel conducts across shared edges. Purple mica insulates.',
    ),
    Level.breakBeforeMake => (
      title: 'Two coils',
      detail: 'An open coil still draws the shortest pulse.',
    ),

    Level.drawIn => (
      title: 'Pull',
      detail: 'Pull the jumper into the space Nib leaves behind.',
    ),
    Level.inSeries => (
      title: 'Two gaps',
      detail: 'Trace the route down to the floor and back up.',
    ),
    Level.priority => (
      title: 'Changing routes',
      detail: 'A pulse keeps the route it started on.',
    ),
    Level.followThrough => (
      title: 'Stacked contacts',
      detail: 'The pads of two jumpers can touch.',
    ),

    Level.firstDrops => (
      title: 'Dripstone',
      detail: 'Freeze the water below the stone to stop the drip.',
    ),
    Level.rainShadow => (
      title: 'Wet rush',
      detail:
          'The rush folds as its pores fill. Leave a path through the water.',
    ),
    Level.iceRaft => (
      title: 'Hanging ice',
      detail: 'Melt the middle to free the block below.',
    ),
    Level.bankedFire => (
      title: 'Charcoal',
      detail: 'One pulse lights charcoal. It burns longer than resin.',
    ),
    Level.saltLine => (
      title: 'Brine',
      detail: 'Fresh water and brine are Liquid. Salt limits how much freezes.',
    ),
    Level.firstWash => (
      title: 'Salt mortar',
      detail: 'Fresh water dissolves the joint faster than brine.',
    ),
    Level.whiteMortar => (
      title: 'Saturation',
      detail: 'Five crystals mean saturated brine. Fresh water dissolves more.',
    ),
    Level.brineLock => (
      title: 'Meltwater',
      detail: 'Water can dissolve a salt joint from the side.',
    ),
    Level.buoyancy => (
      title: 'Sponge',
      detail: 'Water fills the sponge. Watch it sink as it gets heavier.',
    ),
    Level.ballast => (
      title: 'Heavy',
      detail: 'A wet sponge can be Heavy while it still floats.',
    ),
    Level.competingSupply => (
      title: 'Shared water',
      detail: 'Scoop water as you swim. Watch which joints come loose.',
    ),
    Level.firstRime => (
      title: 'Frost Nib',
      detail: 'Give Liquid ↑ to freeze. Take Meltable Ahead to thaw.',
    ),
    Level.coldSpark => (
      title: 'Connected water',
      detail: 'Heat thaws ice before warming water. Loose ice rises.',
    ),
    Level.twoWells => (
      title: 'Sinking granite',
      detail: 'Sinking granite pushes water up. Give cold to both wells.',
    ),
    Level.foothold => (
      title: 'Split hull',
      detail: 'Burn through the timber or swim over it.',
    ),
    Level.fourthBeat => (
      title: 'Thin margin',
      detail: 'Transfer from the iron. Push off before the ice closes.',
    ),
    Level.tradingPlaces => (
      title: 'Open water',
      detail: 'Freeze one path. Take Meltable Ahead opens the other.',
    ),
    Level.shortPool => (
      title: 'Hot channel',
      detail: 'Cut through the ice or follow the warm water below.',
    ),
    Level.firstDraw => (
      title: 'Flax thread',
      detail: 'Flax draws water and its heat. Dry flax burns quickly.',
    ),
    Level.returnFlame => (
      title: 'Resin knot',
      detail: 'Burning resin keeps heating the fuel it touches.',
    ),
    Level.plug => (
      title: 'Cork braid',
      detail: 'Pick up water to open a gap. It stays open as Nib passes.',
    ),
    Level.overTheCrest => (
      title: 'Lamp wick',
      detail: 'Fibres draw from pools and pass water uphill.',
    ),
    Level.narrowLanding => (
      title: 'Falling wick',
      detail: 'Let the wick land before the water reaches it.',
    ),
    _ => null,
  };

  bool get guided => examples.isNotEmpty;
  bool get hasPhysicalGlyphs => index >= Level.corkLift.index;

  // Suggestions only. No part of an example goes into either editor.
  List<Rule> get examples => switch (this) {
    Level.kindling => const [Rule(Property.flammable, Spell.ahead)],
    Level.thinGlass => const [Rule(Property.meltable, Spell.ahead)],
    Level.firstLight => const [
      Rule(
        Property.flammable,
        Spell.ahead,
        action: HeatAction.transfer,
        source: Property.hot,
      ),
    ],
    Level.siphon => const [
      Rule(
        Property.liquid,
        Spell.ahead,
        action: HeatAction.transfer,
        source: Property.hot,
      ),
      Rule(Property.meltable, Spell.ahead),
    ],
    _ => const [],
  };

  Prompt get introduction {
    final detail = switch (this) {
      Level.kindling => 'Light the timber to open Nib’s exit.',
      Level.thinGlass => 'Melt the glass to clear Nib’s path.',
      Level.firstLight =>
        'Timber needs 12 heat. Fire spreads to touching wood.',
      Level.siphon => 'Lava shares heat. Lower the pool, then melt the glass.',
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

// Keep the editor, saved drawing and blocked explanation in sync.
// The lesson only suggests missing signs. It never supplies them to the parser.
enum DrawingStep {
  action,
  source,
  target,
  reach,
  unknown,
  conflict,
  overlap,
  complete,
}

// Either Siphon glyph can come first, even when the player draws the
// material before the wave. The action takes priority when present.
extension LessonChoice on List<Rule> {
  Rule? forDraft(InkLines? ink, Composition draft) {
    if (length < 2) return firstOrNull;
    for (final rule in this) {
      if (ink?.any((line) => line.symbol == rule.action.stroke) ??
          (draft.action == rule.action)) {
        return rule;
      }
    }
    for (final rule in this) {
      if (ink?.any((line) => line.symbol == rule.target.stroke) ??
          (draft.target == rule.target)) {
        return rule;
      }
    }
    return first;
  }
}

extension DrawingLesson on InkLines {
  // Two endpoints require Transfer even in a room that teaches Give.
  GlyphAction missingAction(GlyphAction suggested) =>
      materialSigns.length == 2 ? HeatAction.transfer : suggested;

  DrawingStep get nextStep {
    final symbols = map((line) => line.symbol).toList();
    if (symbols.contains(null)) return DrawingStep.unknown;
    final actions = symbols.where(
      (s) => HeatAction.values.any((a) => a.stroke == s),
    );
    final materials = materialSigns.map((line) => line.symbol).toList();
    final reaches = symbols.length - actions.length - materials.length;
    final transfer = actions.firstOrNull == GlyphStroke.transfer;
    if (actions.length > 1 ||
        materials.length > (actions.isEmpty || transfer ? 2 : 1) ||
        (reaches > 1 &&
            !(reaches == 2 &&
                symbols.where((s) => s == GlyphStroke.nearby).length == 2))) {
      return DrawingStep.conflict;
    }
    if (actions.isEmpty) return DrawingStep.action;
    if (transfer &&
        !materials.contains(GlyphStroke.hot) &&
        materials.length < 2) {
      return DrawingStep.source;
    }
    if (materials.length < (transfer ? 2 : 1)) return DrawingStep.target;
    if (reaches == 0) return DrawingStep.reach;
    return Inscription.fromStrokes(this).compile() == null
        ? DrawingStep.overlap
        : DrawingStep.complete;
  }

  String correction(GlyphAction suggested) => switch (nextStep) {
    DrawingStep.unknown =>
      'Redraw the plain line (stroke ${indexWhere((line) => line.symbol == null) + 1}).',
    DrawingStep.conflict => 'Use one stroke per sign in this slot.',
    DrawingStep.overlap => 'Separate the left and right signs.',
    DrawingStep.action =>
      missingAction(suggested) == HeatAction.transfer
          ? 'Add a horizontal wave for Transfer.'
          : 'Add a vertical wave for Give.',
    DrawingStep.source => 'Add a triangle on the left for Hot.',
    DrawingStep.target =>
      any((line) => line.symbol == GlyphStroke.transfer)
          ? 'Add the target on the right.'
          : 'Add a target sign.',
    DrawingStep.reach => 'Add an arch, circle or arrow.',
    DrawingStep.complete => throw StateError('Complete drawing'),
  };
}

extension GlyphLesson on Rule {
  bool matchesExample(Rule example) =>
      action == example.action &&
      source == example.source &&
      target == example.target;

  bool reversedBy(Rule? rule) =>
      action == HeatAction.transfer &&
      rule?.action == HeatAction.transfer &&
      rule?.source == target &&
      rule?.target == source;

  String get backwards => '${target.label} → ${source!.label}';

  String get targetSign => target == Property.liquid ? 'drop' : 'peaks';

  String repairDirection(bool drawing) => drawing
      ? 'Redraw the triangle left of the $targetSign.'
      : 'Set From to Hot and To to ${target.label}.';

  String get suggestion => switch (action) {
    HeatAction.transfer =>
      '${action.label} · ${source!.label} → ${target.label}',
    _ => '${action.label} · ${target.label}',
  };

  Prompt meaning(PipForm form) {
    if (action case PhysicalAction op) {
      return (title: op.label, detail: op.explanation);
    }
    final material = switch (target) {
      Property.flammable => 'flammable material',
      Property.liquid => 'liquid',
      Property.meltable => 'meltable material',
      Property.hot => 'hot material',
      Property.chargeable => 'an empty capacitor',
      _ => throw StateError('Invalid heat target'),
    };
    final resource = form.resource.toLowerCase();
    final title = switch (action) {
      PhysicalAction() => action.label,
      HeatAction.give => 'Nib gives $resource to $material',
      HeatAction.take => 'Nib takes $resource from $material',
      HeatAction.transfer =>
        'Move heat from ${source!.label} to ${target.label}',
    };
    return (
      title: title,
      detail: switch (reach) {
        Spell.nearby => 'Nearby shares a pulse across matches.',
        Spell.ahead when action != HeatAction.transfer =>
          'Ahead checks the adjacent barrier.',
        Spell.ahead => 'Ahead · Both ends within $transferDistance of Nib.',
        _ when action == HeatAction.transfer =>
          'From Nib · ${reach.reachLabel} · Source then target · $transferDistance.',
        _ => '${reach.reachLabel} checks the adjacent cell.',
      },
    );
  }
}

extension RunLesson on Attempt {
  int get unreadable => marks.indexWhere((m) => !m.isEmpty && m.parts == null);

  // Reach is independent of the suggested action. A Take from water or a
  // transfer from cold glass does not cover the lava-to-water lesson.
  Iterable<Rule> missingExamples([int? editing]) sync* {
    Rule? deferred;
    for (final example in level.examples) {
      final others = instructions.indexed
          .where((entry) => entry.$1 != editing)
          .map((entry) => entry.$2)
          .whereType<Rule>();
      if (others.any(example.matchesExample)) continue;
      // Suggest the other Siphon glyph in a fresh slot, but still follow
      // a horizontal wave if the player chooses to draw it here instead.
      if (editing != null &&
          marks[editing].isEmpty &&
          others.any(example.reversedBy)) {
        deferred = example;
      } else {
        yield example;
      }
    }
    if (deferred != null) yield deferred;
  }

  String correctionFor(int index) {
    final ink = marks[index].ink!;
    for (final op in PhysicalAction.values) {
      if (!ink.any((line) => line.symbol == op.stroke)) continue;
      if (!op.needsReach) return 'Draw ${op.label} alone.';
      if (op == PhysicalAction.pickUp) return 'Add only a reach to Pick up.';
      return 'Use ${op.label} with a reach. Heavy is optional.';
    }
    final lesson = missingExamples(index).toList().forDraft(ink, emptySlot);
    return ink.correction(lesson?.action ?? HeatAction.give);
  }

  // A reversed transfer is readable. Keep its actual meaning and point
  // back to that slot only while the suggested transfer is still missing.
  ({int index, Rule lesson})? get reversedTransfer {
    for (final lesson in missingExamples()) {
      final index = instructions.indexWhere(lesson.reversedBy);
      if (index >= 0) return (index: index, lesson: lesson);
    }
    return null;
  }

  int get repairSlot {
    if (unreadable >= 0) return unreadable;
    if (reversedTransfer case final repair?) return repair.index;
    for (final (index, example) in level.physicalExamples.indexed) {
      if (marks[index].parts != example) return index;
    }
    if (level.guided) {
      final wrong = instructions.indexWhere(
        (rule) => rule != null && !level.examples.any(rule.matchesExample),
      );
      if (wrong >= 0) return wrong;
    }
    final blank = instructions.indexOf(null);
    return blank < 0 ? 0 : blank;
  }

  Prompt get ready {
    if (marks.every((m) => m.isEmpty)) return level.introduction;
    final invalid = unreadable;
    if (invalid >= 0) {
      return (
        title: 'Check glyph ${invalid + 1}',
        detail: correctionFor(invalid),
      );
    }
    if (reversedTransfer case final repair?) {
      return (
        title: 'Glyph ${repair.index + 1} · ${repair.lesson.backwards}',
        detail: repair.lesson.repairDirection(marks[repair.index].ink != null),
      );
    }
    if (missingExamples().firstOrNull case final next?) {
      final second =
          level == Level.siphon &&
          program.length == 1 &&
          level.examples.any(program.single.matchesExample);
      return (
        title: second ? 'Add a second glyph' : 'Try ${next.suggestion}',
        detail: second
            ? next.suggestion
            : switch (next.action) {
                HeatAction.transfer =>
                  'Triangle left, ${next.targetSign} right.',
                _ => 'Draw a vertical wave for Give.',
              },
      );
    }
    if (program.length > 1) {
      return (
        title: 'Nib tries glyphs from left to right',
        detail: 'Nib checks each slot once per beat.',
      );
    }
    final rule = program.single;
    return (
      title: rule.meaning(form).title,
      detail: level == Level.kindling
          ? 'Press play. Hold a cell to inspect it.'
          : 'Press play. The glyph repeats while it can.',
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
        title: 'Nib keeps checking from left to right',
        detail: 'If a glyph can’t act, Nib skips it for free.',
      );
    }
    final rule = program.firstOrNull;
    if (rule != null && rule.aimedTransfer) {
      return (
        title: 'Aim from Nib',
        detail: 'Source then target in the next $transferDistance.',
      );
    }
    if (rule?.action == HeatAction.transfer) {
      return (
        title: 'Waiting for a source and target',
        detail: rule?.reach == Spell.nearby
            ? 'Both must be in Nib’s 3×3.'
            : 'Within $transferDistance, even through walls.',
      );
    }
    if (rule?.reach == Spell.nearby) {
      return (
        title: 'Nearby checks Nib’s 3×3',
        detail: 'Nib senses matches through walls.',
      );
    }
    if (rule != null && rule.reach.direction != null) return rule.meaning(form);
    return (
      title: 'Ahead checks the next barrier',
      detail: 'The glyph waits until it’s adjacent.',
    );
  }

  // The first two rooms have just one barrier. Its state survives a pause
  // or a trip to Home even after the last glow has faded.
  Prompt? get reaction {
    if (carriedMass > 0) {
      return (
        title: 'Melted glass weighs Nib down',
        detail: 'Nib rises again as the glass drains.',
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
        detail: 'Nib gave 4 heat each time, 12 in all.',
      );
    }
    if (level == Level.thinGlass && panes.single.full) {
      return (
        title: 'The glass falls at 32 heat',
        detail: 'Hot glass and warm water can melt touching ice.',
      );
    }
    if (level == Level.firstLight && fuel.any((b) => b.lit)) {
      return (
        title: 'The timber caught fire',
        detail: 'Lava supplied the heat. Nib kept the flame.',
      );
    }
    return null;
  }

  String material(ThermalCell cell) => switch (cell) {
    HeatSource() when isCopper(cell) => 'copper',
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
            return 'Glyph $slot · ${_pulseAmount(cast)}';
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
      _ when frost && rule.action == HeatAction.give =>
        'Giving cold cools the target.',
      _ when frost && rule.action == HeatAction.take =>
        'Taking cold warms the target.',
      _ when rule.action == HeatAction.take =>
        'Nib refills by cooling the target.',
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
        'Heat dries the ${material(first)} before it burns.',
      Body() when first.full => 'The glass melts and falls onto the path.',
      Body() when first.warmup > 0 && first.received >= first.warmup =>
        'Glass holds ash until the pane falls at ${first.heatLimit ~/ quanta} heat.',
      Body() =>
        '${amount(first.received / quanta)} of ${first.heatLimit ~/ quanta} heat to ${first.property == Property.flammable ? "ignite" : "melt"}.',
    };
    return (title: title, detail: detail);
  }

  String _pulseAmount(GlyphCast cast) {
    final unit = cast.donor == null ? form.resource.toLowerCase() : 'heat';
    return '${amount(cast.amount / quanta)} $unit';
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
    final quantity = _pulseAmount(cast);
    final title = switch (rule.action) {
      PhysicalAction() => rule.action.label,
      HeatAction.give => 'Nib → $cells · $quantity',
      HeatAction.take => '$cells → Nib · $quantity',
      HeatAction.transfer => '${material(cast.donor!)} → $cells · $quantity',
    };
    return '$prefix$title';
  }
}
