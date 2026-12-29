import 'recognizer.dart';
import 'shaft.dart';

typedef Prompt = ({String title, String detail});

// Repeated beats describe one event. Keep a short pair of distinct casts
// together when the second arrives before the first could be read.
class PlaybackLesson {
  static const readingTime = Duration(seconds: 3);
  Duration _sinceCast = Duration.zero;
  Duration _sinceChange = Duration.zero;
  Prompt? _latest;
  Prompt? _shown;

  void elapse(Duration elapsed) {
    _sinceCast += elapsed;
    _sinceChange += elapsed;
  }

  void cast(Attempt run) {
    final next = run.pulseLesson;
    final previous = _sinceCast < readingTime ? _latest : null;
    // Another beat extends the hold, but does not make an old tip new.
    _sinceCast = Duration.zero;
    // A simultaneous cast already occupies both lines.
    if (run.casts.length != 1) {
      _latest = null;
      _shown = next;
      return;
    }
    if (previous?.title == next.title) return;
    if (previous != null && _sinceChange < readingTime) {
      if (_shown?.title == next.title) return;
      _shown = (title: previous.title, detail: next.title);
    } else {
      _shown = next;
    }
    _latest = next;
    _sinceChange = Duration.zero;
  }

  Prompt guidance(Attempt run) {
    if (_shown != null && (_sinceCast < readingTime || run.casts.isNotEmpty)) {
      return _shown!;
    }
    if (run.casts.isNotEmpty) return run.pulseLesson;
    return run.reaction ?? run.waiting;
  }
}

extension Lesson on Level {
  // Introduce each interaction once. Form powers and materials have their
  // own reference pages, and optional star hints belong to Tip mode.
  Prompt? get mechanicLesson => switch (this) {
    Level.corkLift => (
      title: 'Push',
      detail: 'Pushing a wall sends Nib in the opposite direction.',
    ),
    Level.drawbridge => (
      title: 'Pull',
      detail: PhysicalAction.pull.explanation,
    ),
    Level.lastGrain => (
      title: 'Pick up',
      detail: 'A heavier load makes it harder for Nib to climb.',
    ),
    Level.spillway => (
      title: 'Drop',
      detail: 'Released cargo keeps Nib’s speed and direction.',
    ),
    Level.undercroft => (
      title: 'Bind',
      detail:
          'Join touching solids. Each bond uses a carry slot until it breaks.',
    ),
    Level.leak => (
      title: 'Combine properties',
      detail: 'Join two signs to target only objects that match both.',
    ),
    Level.priority => (
      title: 'Pulse routes',
      detail:
          'A pulse takes the shortest path at launch, even to an open coil.',
    ),
    Level.handoff => (
      title: 'Moving contacts',
      detail: 'A contact can open safely once the pulse has passed.',
    ),
    Level.graft => (
      title: 'Induction',
      detail: 'A magnet rising through the ring slows down and powers the matching arrow.',
    ),
    _ => null,
  };

  // These mechanics open alternate routes. The goal is the evidence that
  // the player has already discovered the interaction.
  ({RoomStar goal, Prompt prompt})? get routeLesson => switch (this) {
    Level.interval => (
      goal: RoomStar.discovery,
      prompt: (
        title: 'Wait',
        detail:
            'Nib keeps moving while casting pauses. Each dot marks one beat.',
      ),
    ),
    Level.siphon => (
      goal: RoomStar.discovery,
      prompt: (
        title: 'Reach',
        detail: 'Ahead follows Nib’s path. Nearby also reaches to either side.',
      ),
    ),
    Level.kickoff => (
      goal: RoomStar.discovery,
      prompt: (
        title: 'Double casts',
        detail: 'Put the same glyph in two slots to cast it twice in one beat.',
      ),
    ),
    Level.undercroft => (
      goal: RoomStar.ingenuity,
      prompt: (
        title: 'Return paths',
        detail: 'When the room changes, Nib can take a different turn at the same junction.',
      ),
    ),
    Level.falseTwin => (
      goal: RoomStar.discovery,
      prompt: (
        title: 'Narrow the target',
        detail: 'Join Loose to the bolt to move only conductors that are free.',
      ),
    ),
    _ => null,
  };

  PhysicalAction? get newAction => switch (this) {
    Level.corkLift => PhysicalAction.push,
    Level.interval => PhysicalAction.wait1,
    Level.drawbridge => PhysicalAction.pull,
    Level.lastGrain => PhysicalAction.pickUp,
    Level.spillway => PhysicalAction.drop,
    Level.undercroft => PhysicalAction.bind,
    _ => null,
  };

  bool get guided =>
      this == Level.kindling ||
      this == Level.thinGlass ||
      this == Level.firstLight ||
      this == Level.siphon;

  bool reached(Level lesson) => number >= lesson.number;
  bool get hasPhysicalGlyphs => index >= Level.corkLift.index;

  bool introducesAction(GlyphAction action) => reached(switch (action) {
    HeatAction.give => Level.kindling,
    HeatAction.take || HeatAction.transfer => Level.firstLight,
    PhysicalAction.push => Level.corkLift,
    PhysicalAction.wait1 ||
    PhysicalAction.wait2 ||
    PhysicalAction.wait3 => Level.interval,
    PhysicalAction.pull => Level.drawbridge,
    PhysicalAction.pickUp => Level.lastGrain,
    PhysicalAction.drop => Level.spillway,
    PhysicalAction.bind => Level.undercroft,
  });

  bool introducesTarget(Property target) => reached(switch (target) {
    Property.flammable => Level.kindling,
    Property.meltable => Level.thinGlass,
    Property.liquid || Property.hot => Level.firstLight,
    Property.wet || Property.wetFlammable => Level.leak,
    Property.loose || Property.heavy || Property.looseOrHeavy => Level.corkLift,
    Property.charged || Property.chargeable => Level.openCircuit,
    Property.pressurized || Property.refillable => Level.firstBreath,
    Property.looseWet => Level.crossCurrent,
    Property.electrical || Property.looseElectrical => Level.falseTwin,
    _ => throw ArgumentError.value(target),
  });

  Prompt get introduction => switch (this) {
    Level.kindling => (
      title: 'Build a glyph',
      detail: 'Combine an action, a target and a reach in one slot.',
    ),
    Level.thinGlass => (
      title: 'Target a property',
      detail: 'Hold an object to see which signs match it.',
    ),
    Level.firstLight => (
      title: 'Transfer heat',
      detail: 'Move heat between two objects without spending Nib’s reserve.',
    ),
    Level.siphon => (
      title: 'Chain glyphs',
      detail: 'Nib tries each slot from left to right and skips glyphs that can’t act.',
    ),
    _ => throw StateError('No introduction for $title'),
  };
}

enum DrawingStep {
  action,
  endpoints,
  target,
  reach,
  unknown,
  conflict,
  overlap,
  join,
  complete,
}

extension DrawingLesson on InkLines {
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
        materials.length >
            (actions.isEmpty || transfer || wetFuelSigns ? 2 : 1) ||
        (reaches > 1 &&
            !(reaches == 2 &&
                symbols.where((s) => s == GlyphStroke.nearby).length == 2))) {
      return DrawingStep.conflict;
    }
    if (materials.length == 2) {
      final joinedFuel = wetFuelSigns && joinSegment != null;
      if (transfer || (actions.isEmpty && !joinedFuel)) {
        if (transferSigns == null) return DrawingStep.overlap;
      } else if (!joinedFuel) {
        return DrawingStep.join;
      }
    }
    if (actions.isEmpty) return DrawingStep.action;
    // Either endpoint can be drawn first. Its property does not decide its side.
    if (transfer && materials.length < 2) return DrawingStep.endpoints;
    if (materials.isEmpty) return DrawingStep.target;
    if (reaches == 0) return DrawingStep.reach;
    return Inscription.fromStrokes(this).compile() == null
        ? DrawingStep.overlap
        : DrawingStep.complete;
  }

  String correction({Level? level}) => switch (nextStep) {
    DrawingStep.reach when level != null && !level.reached(Level.firstLight) =>
      'Add an arch for Ahead.',
    DrawingStep.join
        when level != null && !level.introducesTarget(Property.wetFlammable) =>
      'Keep just one target.',
    DrawingStep.unknown => 'Redraw the plain line.',
    DrawingStep.conflict
        when any((line) => line.symbol == GlyphStroke.ahead) &&
            any(
              (line) => Spell.directions.any((d) => d.stroke == line.symbol),
            ) =>
      'Keep either the arch or the arrow.',
    DrawingStep.conflict => 'Use one stroke per sign in this slot.',
    DrawingStep.join => 'Touch Wet to the peaks for wet fuel.',
    DrawingStep.overlap => 'Separate the left and right signs.',
    DrawingStep.action => 'An action tells Nib what to do.',
    DrawingStep.endpoints =>
      'Transfer reads the source on the left and the target on the right.',
    DrawingStep.target => 'Add a target sign.',
    DrawingStep.reach => 'Add an arch, circle or arrow.',
    DrawingStep.complete => throw StateError('Complete drawing'),
  };
}

String _resource(NibForm form) =>
    form == NibForm.lodestone ? 'a pulse' : form.resource.toLowerCase();

extension GlyphLesson on Rule {
  Prompt meaning(NibForm form) {
    if (action case PhysicalAction op) {
      if (target == Property.looseWet) {
        return (
          title: '${op.label} a loose wet piece',
          detail: 'Skip fixed walls and dry pieces.',
        );
      }
      if (target == Property.looseElectrical) {
        return (
          title: '${op.label} a loose conductor',
          detail: 'Skip fixed metal and mica.',
        );
      }
      return (
        title: op.beats > 0 ? 'Wait' : op.label,
        detail: op.explanationFor(form),
      );
    }
    final material = switch (target) {
      Property.flammable => 'flammable material',
      Property.wetFlammable => 'wet fuel',
      Property.liquid => 'liquid',
      Property.wet => 'wet material',
      Property.meltable => 'meltable material',
      Property.hot => 'hot material',
      Property.refillable =>
        form == NibForm.lodestone ? 'a winding' : 'a tank with space',
      Property.pressurized =>
        form == NibForm.lodestone
            ? 'a powered winding or pulse bank'
            : 'a tank with air',
      Property.chargeable => 'an empty capacitor',
      Property.charged => 'a charged capacitor',
      _ => throw StateError('Invalid heat target'),
    };
    final resource = _resource(form);
    final title = switch (action) {
      PhysicalAction() => action.label,
      HeatAction.give => 'Nib gives $resource to $material',
      HeatAction.take => 'Nib takes $resource from $material',
      HeatAction.transfer when form == NibForm.lodestone =>
        'Move a pulse to a winding',
      HeatAction.transfer when form == NibForm.gale =>
        'Move air directly between tanks',
      HeatAction.transfer =>
        'Move heat from ${source!.label} to ${target!.label}',
    };
    return (
      title: title,
      detail: switch (reach) {
        Spell.nearby when form == NibForm.spark || form.usesStores =>
          'Nearby selects the closest match.',
        Spell.nearby => 'Nearby shares a pulse across matches.',
        Spell.ahead when action != HeatAction.transfer =>
          'Ahead checks the adjacent barrier.',
        Spell.ahead => transferAheadHint,
        _ when action == HeatAction.transfer =>
          '${reach.reachLabel} points from source to target ahead of Nib or across Nib.',
        _ => '${reach.reachLabel} checks the adjacent cell.',
      },
    );
  }
}

extension RunLesson on Attempt {
  int get unreadable {
    for (final (index, mark) in marks.indexed) {
      if (!mark.isEmpty && instructions[index] == null) return index;
    }
    return -1;
  }

  String correctionFor(int index) {
    final ink = marks[index].ink;
    if (ink == null) return 'Choose a target that matches the action.';
    for (final op in PhysicalAction.values) {
      if (!ink.any((line) => line.symbol == op.stroke)) continue;
      if (op.beats > 0) return 'Wait uses its own slot.';
      if (!op.needsReach) return 'Drop uses its own slot.';
      return 'Add a target property and a reach to ${op.label}.';
    }
    if (form.usesStores) {
      return 'Use a store property and a reach. Transfer needs both ends.';
    }
    if (form == NibForm.spark) {
      return 'Add the capacitor property and a reach.';
    }
    return ink.correction(level: level);
  }

  int get repairSlot {
    if (unreadable >= 0) return unreadable;
    if (level.guided && program.length == 1) {
      return instructions.indexOf(program.single);
    }
    final blank = instructions.indexOf(null);
    return blank < 0 ? 0 : blank;
  }

  Prompt get ready {
    if (marks.every((m) => m.isEmpty)) return level.introduction;
    final invalid = unreadable;
    if (invalid >= 0) {
      return (title: 'Check the drawing', detail: correctionFor(invalid));
    }
    if (program.length > 1) {
      return (
        title: 'Nib tries glyphs from left to right',
        detail: 'Drag a glyph to change the order.',
      );
    }
    final rule = program.single;
    return (
      title: rule.meaning(form).title,
      detail: level == Level.kindling
          ? 'Nib repeats the glyph while the target is in reach.'
          : rule.meaning(form).detail,
    );
  }

  Prompt get waiting {
    if (program.length > 1) {
      return (
        title: 'Glyphs run in order',
        detail: 'Nib skips any glyph that can’t act.',
      );
    }
    final rule = program.firstOrNull;
    if (rule != null && rule.aimedTransfer) {
      return (
        title: 'Line up with Nib',
        detail: rule.reach == Spell.ahead
            ? transferAheadHint
            : transferArrowHint,
      );
    }
    if (rule?.action == HeatAction.transfer) {
      return (
        title: 'Waiting for a source and target',
        detail: 'Both must be in Nib’s cell or its neighbours.',
      );
    }
    if (rule?.reach == Spell.nearby) {
      return (
        title: 'Nearby includes diagonal neighbours',
        detail: 'Nib reaches through walls and across closed corners.',
      );
    }
    if (rule != null && rule.reach.direction != null) return rule.meaning(form);
    return (
      title: 'Ahead checks the next barrier',
      detail: 'The glyph waits until it’s adjacent.',
    );
  }

  Prompt? get reaction {
    if (carriedMass > 0) {
      return (
        title: 'Extra weight',
        detail: 'Nib can rise again as the load drains away.',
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
      return (
        title: 'Glyphs act in order',
        detail: 'Each cast can change what the next glyph reaches.',
      );
    }
    if (casts.length == 2) {
      final first = _summary(casts.first);
      final last = _summary(casts.last);
      return (
        title: first,
        detail: first == last ? 'Both glyphs fired on the same beat.' : last,
      );
    }
    final cast = casts.single;
    final rule = cast.rule;
    final split = cast.transfers.length > 1;
    final title = _summary(cast);
    final detail = switch (rule.action) {
      HeatAction.take => 'Take restores Nib’s reserve.',
      _ when split => 'Nearby shares the pulse across matches.',
      HeatAction.transfer => 'The source supplies the heat instead of Nib.',
      _ => 'Each cast spends some of Nib’s reserve.',
    };
    return (title: title, detail: detail);
  }

  String _summary(GlyphCast cast) {
    final first = cast.transfers.keys.first;
    final target = cast.transfers.length > 1
        ? 'nearby matches'
        : first is Body &&
              first.meltsToWater &&
              cast.rule.target == Property.meltable
        ? 'ice'
        : material(first);
    final resource = _resource(form);
    return switch (cast.rule.action) {
      PhysicalAction() => cast.rule.action.label,
      HeatAction.give => 'Nib gives $resource to $target',
      HeatAction.take => 'Nib takes $resource from $target',
      HeatAction.transfer =>
        '${material(cast.donor!)} supplies heat to $target',
    };
  }
}
