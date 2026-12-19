import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'drawing_pad.dart';
import 'recognizer.dart';
import 'shaft.dart';
import 'tutorial.dart';
import 'tutorial_bubble.dart';
import 'typography.dart';

const rust = Color(0xffbf440b);

class Mark extends StatelessWidget {
  const Mark(
    this.spell, {
    super.key,
    this.size = 40,
    this.slot = Property.flammable,
    this.ink,
    this.layer,
    this.parts,
  });
  final Property slot;
  final Spell spell;
  final double size;
  final Color? ink;
  final int? layer;
  final Composition? parts;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child:
        (spell == Spell.empty && parts?.action is! PhysicalAction) ||
            parts == emptySlot
        ? Icon(Icons.add_rounded, color: ink ?? basalt, size: size * .75)
        : CustomPaint(painter: _Strokes(spell, ink, layer, parts, slot)),
  );
}

// Show the new sign without specifying a solution or filling an editor slot.
extension LessonIllustration on Level {
  Widget? get lessonExample {
    Mark action(GlyphAction op) => Mark(
      Spell.ahead,
      layer: 0,
      parts: (action: op, target: null, source: null, reach: null),
      size: 34,
      ink: amber,
    );
    Mark target(Property property) =>
        Mark(Spell.ahead, layer: 1, slot: property, size: 38, ink: amber);
    Mark reach(Spell spell) => Mark(spell, layer: 2, size: 32, ink: amber);
    return switch (this) {
      Level.firstLight => Row(
        mainAxisSize: MainAxisSize.min,
        children: [action(HeatAction.take), reach(Spell.nearby)],
      ),
      Level.corkLift || Level.drawbridge => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          action(physicalExamples.first.action!),
          reach(physicalExamples.first.reach!),
        ],
      ),
      Level.interval => action(PhysicalAction.wait2),
      Level.kickoff => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 2; i++)
            const Mark(
              Spell.right,
              parts: (
                action: HeatAction.give,
                source: null,
                target: Property.flammable,
                reach: Spell.right,
              ),
              ink: amber,
              size: 34,
            ),
        ],
      ),
      Level.elbow => reach(Spell.nearby),
      Level.lastGrain => action(PhysicalAction.pickUp),
      Level.rainRoom || Level.spillway => action(PhysicalAction.drop),
      Level.cistern => target(Property.liquid),
      Level.leak || Level.wetFuse => target(Property.wetFlammable),
      Level.borrowedFire => Row(
        mainAxisSize: MainAxisSize.min,
        children: [action(HeatAction.give), action(HeatAction.take)],
      ),
      Level.foothold || Level.ballast => target(Property.heavy),
      Level.crossCurrent => target(Property.looseWet),
      Level.openCircuit => action(PhysicalAction.push),
      Level.falseTwin => target(Property.looseElectrical),
      Level.roundAgain => action(HeatAction.give),
      Level.drawIn || Level.shortBranch => action(HeatAction.take),
      _ => null,
    };
  }
}

class _Strokes extends CustomPainter {
  const _Strokes(this.spell, this.ink, this.layer, this.parts, this.slot);
  final Property slot;
  final Spell spell;
  final Color? ink;
  final int? layer;
  final Composition? parts;
  @override
  void paint(Canvas canvas, Size size) {
    // Compose in a shared square. Set weight in output units so nesting a
    // wave inside a triangle doesn't also shrink the pen.
    final side = size.shortestSide;
    final signs =
        <
          ({Path path, Color color, Offset offset, double scale, double width})
        >[];
    Rect? union;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final weight = side > 72 ? 2.8 : 3.6;
    void sign(
      GlyphStroke symbol,
      Color color,
      double x,
      double y,
      double extent, {
      double? width,
    }) {
      final path = strokePath(symbol);
      final bounds = path.getBounds();
      final scale = extent / bounds.longestSide;
      final line = width ?? weight;
      final centre = Offset(x, y);
      final rect = Rect.fromCenter(
        center: centre,
        width: bounds.width * scale,
        height: bounds.height * scale,
      ).inflate(line / 2);
      union = union?.expandToInclude(rect) ?? rect;
      signs.add((
        path: path,
        offset: centre - bounds.center * scale,
        color: ink ?? color,
        scale: scale,
        width: line,
      ));
    }

    _compose(sign, weight);
    final bounds = union;
    if (bounds == null) return;
    // Centre the whole mark, including its reach and both transfer ends.
    // Use a shared scale so the stroke weight is independent of the recipe.
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(side / math.max(68, bounds.longestSide + 2));
    canvas.translate(-bounds.center.dx, -bounds.center.dy);
    for (final s in signs) {
      pen
        ..color = s.color
        ..strokeWidth = s.width / s.scale;
      canvas.save();
      canvas.translate(s.offset.dx, s.offset.dy);
      canvas.scale(s.scale);
      canvas.drawPath(s.path, pen);
      canvas.restore();
    }
    canvas.restore();
  }

  void _compose(
    void Function(GlyphStroke, Color, double, double, double, {double? width})
    sign,
    double weight,
  ) {
    Color materialInk(Property property) =>
        property == Property.flammable ? flammableInk : teal;
    final action = parts?.action ?? HeatAction.give;
    final direction = spell.direction;
    final arrow = direction != null;
    // A diagonal shaft has a shorter bounding box than an upright one.
    final diagonal =
        direction != null && direction.$1 != 0 && direction.$2 != 0;
    // One sign at a time in the chooser and tutorial.
    switch (layer) {
      case 0:
        sign(action.stroke, heatInk, 32, 32, 49, width: 5.8);
        return;
      case 1:
        if (slot == Property.wetFlammable) {
          sign(GlyphStroke.liquid, teal, 32, 22, 36, width: 4);
          sign(GlyphStroke.flammable, flammableInk, 32, 47, 52, width: 4);
          return;
        }
        sign(slot.stroke, materialInk(slot), 32, 32, 53, width: 5);
        return;
      case 2:
        sign(
          spell.stroke,
          basalt,
          32,
          32,
          !arrow
              ? 58
              : diagonal
              ? 34
              : 46,
          width: 4.8,
        );
        return;
    }

    if (action is PhysicalAction) {
      if (!action.needsReach) {
        sign(action.stroke, heatInk, 32, 32, 46);
        return;
      }
      if (parts?.reach != null) sign(spell.stroke, basalt, 32, 10, 18);
      sign(
        action.stroke,
        heatInk,
        parts?.target == null ? 32 : 17,
        40,
        parts?.target == null ? 35 : 24,
      );
      if (parts?.target case final property?) {
        sign(property.stroke, teal, 47, 40, 22);
      }
      return;
    }
    final ring = spell == Spell.nearby;
    final transfer = parts?.action == HeatAction.transfer;
    final target = parts == null ? slot : parts!.target;
    final showAction = parts == null || parts!.action != null;

    if (parts == null || parts!.reach != null) {
      if (arrow) {
        sign(
          spell.stroke,
          basalt,
          32,
          target == Property.wetFlammable ? 5 : 10,
          diagonal ? 14 : 18,
          width: weight * 1.08,
        );
      } else {
        sign(spell.stroke, basalt, 32, ring ? 32 : 19, 60);
      }
    }

    if (transfer && target != Property.refillable) {
      // One centred wave bridges the two endpoints. A ring leaves a
      // narrower chord at the bottom than an open arch.
      sign(action.stroke, heatInk, 32, arrow ? 31 : 21, arrow ? 24 : 25);
      final (spread, y, extent) = switch (spell) {
        Spell.nearby => (12.5, 39.0, 16.0),
        Spell.ahead => (16.0, 43.0, 20.0),
        _ => (16.0, 52.0, 20.0),
      };
      void endpoint(Property? property, double x) {
        if (property == null) return;
        sign(
          property.stroke,
          materialInk(property),
          x,
          y,
          property == Property.liquid ? extent + 1 : extent,
          width: weight * (property == Property.flammable ? .78 : .92),
        );
      }

      endpoint(parts!.source, 32 - spread);
      endpoint(target, 32 + spread);
      return;
    }

    if (target == Property.wetFlammable) {
      // Leave a pen-width gap on either side of the action, even in
      // thumbnails. Only the base of the drop meets the middle peak.
      final y = arrow
          ? 50.0
          : ring
          ? 36.0
          : 43.0;
      final drop = ring ? 16.0 : 18.0;
      final peaks = ring ? 24.0 : 30.0;
      if (showAction) {
        sign(action.stroke, heatInk, 32, y - (ring ? 21 : 23), ring ? 12 : 14);
      }
      sign(GlyphStroke.liquid, teal, 32, y, drop);
      sign(
        GlyphStroke.flammable,
        flammableInk,
        32,
        y + drop / 2 + peaks * (9 / 33) / 2,
        peaks,
      );
      return;
    }
    if (target == Property.pressurized ||
        target == Property.refillable ||
        target == Property.chargeable ||
        target == Property.charged) {
      sign(
        action.stroke,
        heatInk,
        32,
        ring || parts?.reach == null ? 32 : 41,
        30,
      );
      return;
    }
    if (target == null || target == Property.flammable) {
      if (showAction) {
        sign(action.stroke, heatInk, 32, arrow ? 36 : 24, arrow ? 17 : 20);
      }
      if (target != null) {
        sign(
          target.stroke,
          flammableInk,
          32,
          arrow
              ? 56
              : ring
              ? 43
              : 46,
          ring ? 31 : 35,
        );
      }
      return;
    }

    // Optical centres differ from bounding-box centres for the drop
    // and triangle. Leave a clear margin around each inner sign.
    final triangle = target == Property.hot;
    final drop = target == Property.liquid;
    final y = arrow
        ? 44.0
        : ring
        ? 32.0
        : 36.0;
    final extent = arrow || (ring && triangle) ? 36.0 : 40.0;
    sign(
      target.stroke,
      materialInk(target),
      32,
      y - (triangle ? 2 : 0),
      extent,
    );
    if (showAction) {
      final take = action == HeatAction.take;
      final inset = triangle ? (take ? 9.0 : 12.0) : (take ? 11.0 : 18.0);
      sign(
        action.stroke,
        heatInk,
        32,
        y +
            (triangle
                ? (take ? 5 : 2)
                : drop
                ? 3.5
                : 0),
        inset * extent / 40,
        width: weight * .84,
      );
    }
  }

  @override
  bool shouldRepaint(_Strokes old) =>
      slot != old.slot ||
      spell != old.spell ||
      ink != old.ink ||
      layer != old.layer ||
      parts != old.parts;
}

/// Shared by the editor tools and the actions on the result sheet.
ButtonStyle paperButtonStyle({required bool primary, bool compact = false}) =>
    TextButton.styleFrom(
      backgroundColor: primary ? amber : const Color(0xffffe4b8),
      foregroundColor: basalt,
      minimumSize: Size(compact ? 0 : 106, 46),
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 14),
      textStyle: GameText.action,
    );

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label,
    this.icon,
    this.onTap, {
    super.key,
    this.primary = false,
    this.onLongPress,
    this.compact = false,
    this.onPaper = false,
    this.padding,
  });
  final EdgeInsetsGeometry? padding;
  final String label;
  final IconData icon;
  final VoidCallback? onTap, onLongPress;
  final bool primary, compact, onPaper;
  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    onLongPress: onLongPress,
    tooltip: label,
    style: IconButton.styleFrom(
      padding: padding,
      foregroundColor: primary || onPaper ? basalt : paper,
      disabledForegroundColor: onPaper ? basalt.withValues(alpha: .36) : null,
      minimumSize: Size.square(compact ? 42 : 48),
      tapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: primary ? amber : null,
    ),
    icon: Icon(icon, size: primary && !compact ? 27 : 24),
  );
}

/// Drawn and assembled glyphs keep the same ink throughout a pulse.
class GlyphPulse extends StatelessWidget {
  const GlyphPulse({
    super.key,
    required this.mark,
    required this.strength,
    this.assembleDrawings = false,
  });

  final bool assembleDrawings;

  final Inscription mark;
  final double strength;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [
        if (strength > 0)
          BoxShadow(
            color: const Color(0xffffbf35).withValues(alpha: .46 * strength),
            spreadRadius: 2,
            blurRadius: 12,
          ),
      ],
    ),
    child: thumbnail(mark, assembleDrawings: assembleDrawings),
  );
}

Widget thumbnail(
  Inscription mark, {
  required bool assembleDrawings,
  Color ink = paper,
}) => mark.ink == null || (assembleDrawings && mark.parts != null)
    ? Mark(
        mark.reach,
        parts: mark.parts,
        slot: mark.parts?.target ?? Property.flammable,
        ink: ink,
      )
    : SizedBox.square(
        dimension: 40,
        child: CustomPaint(painter: Handwriting.slot(mark.ink!)),
      );

class Editor extends StatefulWidget {
  const Editor({
    super.key,
    this.assembleDrawings = false,
    required this.palette,
    this.sidePanel = false,
    this.form = NibForm.flame,
    this.example,
    required this.marks,
    required this.lessons,
    required this.index,
    required this.restarting,
    required this.close,
  });
  final Level palette;
  final bool sidePanel, assembleDrawings;
  final NibForm form;
  final Composition? example;
  final List<Inscription> marks;
  Inscription get original => marks[index];
  int get count => marks.length;
  final List<Rule> lessons;
  final int index;
  final bool restarting;
  final ValueChanged<Inscription?> close;

  @override
  State<Editor> createState() => _EditorState();
}

enum _Menu { preview, actions, sources, targets, reaches }

enum _Cue { action, source, target, reach, undo, save, back }

String _strokeLabel(GlyphStroke symbol) {
  for (final action in <GlyphAction>[
    ...HeatAction.values,
    ...PhysicalAction.values,
  ]) {
    if (action.stroke == symbol) return action.label;
  }
  for (final property in Property.heatTargets) {
    if (property.stroke == symbol) return property.label;
  }
  return switch (symbol) {
    GlyphStroke.heavy => Property.heavy.label,
    GlyphStroke.bolt => Property.looseElectrical.label,
    GlyphStroke.bracket => Spell.nearby.reachLabel,
    _ =>
      Spell.reaches.singleWhere((reach) => reach.stroke == symbol).reachLabel,
  };
}

class _EditorState extends State<Editor> with SingleTickerProviderStateMixin {
  late final recognition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void dispose() {
    recognition.dispose();
    super.dispose();
  }

  void finishStroke(InkStroke stroke) {
    changeInk([...lines, stroke]);
    if (stroke.symbol != null) recognition.forward(from: 0);
  }

  double get emphasis {
    if (!recognition.isAnimating) return 0;
    if (MediaQuery.disableAnimationsOf(context)) return 1;
    final t = recognition.value;
    return const Interval(0, .12).transform(t) *
        (1 - const Interval(.66, 1).transform(t));
  }

  Inscription get original => widget.original;
  Inscription get drawingMark =>
      Inscription.fromStrokes(lines, form: widget.form);
  late bool drawing = original.ink != null || original.isEmpty;
  // Switching tools never translates the ink into answers in the palette.
  late InkLines lines = original.ink ?? const [];
  late Composition draft = original.ink == null ? original.parts! : emptySlot;
  final history = <Composition>[];
  final inkHistory = <InkLines>[];
  late _Menu menu = nextPart;

  // Recompute after every pick so editing out of order never overwrites a
  // choice. Transfer alone adds a required source.
  _Menu get nextPart {
    if (draft.action == null) return _Menu.actions;
    if (draft.action == HeatAction.transfer && draft.source == null) {
      return _Menu.sources;
    }
    if (draft.action case PhysicalAction op) {
      return op.needsReach && draft.reach == null
          ? _Menu.reaches
          : _Menu.preview;
    }
    if (draft.target == null) return _Menu.targets;
    if (draft.reach == null) return _Menu.reaches;
    return _Menu.preview;
  }

  bool get unchanged => drawing
      ? listEquals(lines, original.ink ?? const <InkStroke>[])
      : draft == (original.ink == null ? original.parts : emptySlot);

  void confirm() {
    if (unchanged) return widget.close(original);
    widget.close(drawing ? drawingMark : Inscription.assembled(draft));
  }

  void change(Composition value) => setState(() {
    history.add(draft);
    draft = value;
    menu = nextPart;
  });

  void changeInk(InkLines next) => setState(() {
    recognition.reset();
    inkHistory.add(lines);
    lines = next;
  });

  void undo() => setState(() {
    recognition.reset();
    if (drawing) {
      lines = inkHistory.isEmpty
          ? lines.sublist(0, lines.length - 1)
          : inkHistory.removeLast();
    } else {
      draft = history.removeLast();
      menu = nextPart;
    }
  });

  void erase() {
    if (!drawing) return change(emptySlot);
    changeInk(const []);
  }

  Widget preview(double size, [Color? color]) => Mark(
    draft.reach ?? Spell.ahead,
    parts: draft,
    slot: draft.target ?? Property.flammable,
    size: size,
    ink: color,
  );

  Widget get slotPreview {
    if (!drawing) return preview(40, amber);
    if (widget.assembleDrawings && lines.isNotEmpty) {
      final mark = drawingMark;
      if (mark.parts != null) {
        return thumbnail(mark, assembleDrawings: true, ink: amber);
      }
    }
    if (widget.count == 8 && lines.isEmpty) {
      return const Mark(Spell.empty, ink: amber);
    }
    return SizedBox.square(
      dimension: 40,
      child: CustomPaint(painter: Handwriting.editor(lines)),
    );
  }

  Widget row(
    String text,
    Widget mark, {
    required VoidCallback tap,
    bool selected = false,
    String? hint,
  }) {
    final screen = MediaQuery.sizeOf(context);
    final body = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: (screen.height * .064).clamp(
          48,
          menu == _Menu.reaches ? 55 : 56,
        ),
      ),
      child: Row(
        children: [
          mark,
          SizedBox(width: screen.width < 365 ? 8 : 12),
          Expanded(
            child: Text(
              text,
              style: (screen.width < 365 ? GameText.compact : GameText.label)
                  .copyWith(color: selected ? rust : basalt),
            ),
          ),
          if (selected) const Icon(Icons.check, color: rust, size: 18),
        ],
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      hint: hint,
      child: InkWell(onTap: tap, child: body),
    );
  }

  Widget actionIcon(GlyphAction action) => Mark(
    Spell.ahead,
    layer: 0,
    size: 30,
    parts: (action: action, source: null, target: null, reach: null),
  );

  Rule? get lesson => widget.lessons.forDraft(drawing ? lines : null, draft);

  Rule get completedRule =>
      (drawing ? drawingMark : Inscription.assembled(draft)).compile()!;

  bool get earlierMiss =>
      lines.last.symbol != null && lines.any((line) => line.symbol == null);

  // Follow the player's action, even when it differs from the example.
  GlyphAction get suggested {
    final action = widget.example?.action ?? lesson?.action ?? HeatAction.give;
    return drawing ? lines.missingAction(action) : action;
  }

  Property get lessonTarget => lesson?.target ?? Property.flammable;

  _Cue get cue {
    if (!drawing) {
      return switch (menu) {
        _Menu.actions => draft.action == suggested ? _Cue.back : _Cue.action,
        _Menu.targets => draft.target == lessonTarget ? _Cue.back : _Cue.target,
        _Menu.reaches => draft.reach != null ? _Cue.back : _Cue.reach,
        _Menu.sources => draft.source == Property.hot ? _Cue.back : _Cue.source,
        _Menu.preview => _Cue.save,
      };
    }

    return switch (lines.nextStep) {
      DrawingStep.action => _Cue.action,
      DrawingStep.source => _Cue.source,
      DrawingStep.target => _Cue.target,
      DrawingStep.reach => _Cue.reach,
      DrawingStep.complete => _Cue.save,
      _ => _Cue.undo,
    };
  }

  Widget instruction() {
    final step = cue;
    final example = lesson!;
    if (example.action == HeatAction.transfer &&
        (step == _Cue.reach || step == _Cue.save)) {
      final signs = drawing ? lines.transferSigns : null;
      final reversed = drawing
          ? lines.any((line) => line.symbol == GlyphStroke.transfer) &&
                signs?.first.symbol == example.target.stroke &&
                signs?.last.symbol == example.source!.stroke
          : draft.action == HeatAction.transfer &&
                draft.source == example.target &&
                draft.target == example.source;
      if (reversed) {
        return TutorialBubble(
          '${example.backwards} is reversed',
          detail: drawing
              ? 'Hold the triangle. Redraw it left of the ${example.targetSign}.'
              : example.repairDirection(false),
          example: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Mark(
                Spell.ahead,
                layer: 1,
                slot: Property.hot,
                size: 28,
                ink: amber,
              ),
              const Icon(Icons.arrow_forward_rounded, color: amber, size: 16),
              Mark(
                Spell.ahead,
                layer: 1,
                slot: example.target,
                size: 28,
                ink: amber,
              ),
            ],
          ),
        );
      }
    }
    if (step == _Cue.save) {
      final rule = completedRule;
      final matches = rule.matchesExample(lesson!);
      final meaning = rule.meaning(widget.form);
      return TutorialBubble(
        meaning.title,
        detail: matches ? meaning.detail : 'Try ${lesson!.suggestion}.',
      );
    }
    if (step == _Cue.undo) {
      return TutorialBubble(
        earlierMiss ? 'Hold the plain line to erase it' : 'Check the drawing',
        detail: lines.correction(suggested, level: widget.palette),
      );
    }
    if (step == _Cue.back) {
      if (menu == _Menu.reaches && draft.reach?.direction != null) {
        return TutorialBubble(
          'Aim ${draft.reach!.reachLabel.toLowerCase()}',
          detail: switch (draft.action) {
            HeatAction.transfer =>
              'Aim from source to target ahead of Nib or across Nib.',
            null => 'The arrow stays fixed when Nib turns.',
            _ => 'Only the neighbouring cell counts.',
          },
        );
      }
      return const TutorialBubble(
        'This part is set',
        detail: 'Choose a replacement or tap another part.',
      );
    }
    final transfer = drawing
        ? lines.any((line) => line.symbol == GlyphStroke.transfer)
        : draft.action == HeatAction.transfer;
    final (shape, choice, detail, mark) = switch (step) {
      _Cue.action => (
        suggested == HeatAction.give
            ? 'Draw a vertical wave'
            : 'Draw a horizontal wave',
        suggested.label,
        suggested == HeatAction.give
            ? 'Give · Nib supplies the ${widget.form.resource.toLowerCase()}.'
            : drawing
            ? 'Four strokes in one slot. Lift after each.'
            : 'Transfer · Move heat between cells.',
        Mark(
          Spell.ahead,
          parts: (action: suggested, source: null, target: null, reach: null),
          layer: 0,
          size: 33,
          ink: amber,
        ),
      ),
      _Cue.source => (
        'Draw a triangle on the left',
        'Hot',
        drawing
            ? 'Source · Close the triangle for Hot.'
            : 'Source · Hot includes nearby lava.',
        const Mark(
          Spell.ahead,
          layer: 1,
          slot: Property.hot,
          size: 33,
          ink: amber,
        ),
      ),
      _Cue.target => (
        switch (lessonTarget) {
          Property.meltable => 'Draw a diamond',
          Property.liquid =>
            transfer ? 'Draw a drop on the right' : 'Draw a drop',
          _ =>
            transfer
                ? 'Draw three joined peaks on the right'
                : 'Draw three joined peaks',
        },
        lessonTarget.label,
        switch (lessonTarget) {
          Property.meltable => 'Target · Meltable selects glass or ice.',
          _ when drawing && transfer =>
            'Place the ${example.targetSign} to the right of the triangle.',
          Property.liquid => 'Target · Liquid selects water and molten lava.',
          _ => 'Target · Flammable selects fuel, including cork.',
        },
        Mark(Spell.ahead, layer: 1, size: 33, slot: lessonTarget, ink: amber),
      ),
      _ when transfer && example.reach == Spell.nearby => (
        'Draw a circle above',
        'Nearby',
        widget.palette == Level.firstLight && !drawing
            ? 'Nearby reaches Nib’s 3×3. Arrows aim in one direction.'
            : 'Nearby · Both cells must be in Nib’s 3×3.',
        const Mark(Spell.nearby, layer: 2, size: 33, ink: amber),
      ),
      _ => (
        'Draw an arch above',
        'Ahead',
        transfer ? transferAheadHint : 'Ahead · Aim at the adjacent barrier.',
        const Mark(Spell.ahead, layer: 2, size: 33, ink: amber),
      ),
    };
    return TutorialBubble(
      drawing ? shape : 'Choose $choice',
      detail: detail,
      example: mark,
    );
  }

  Widget part(_Menu section, String role, String? value, Widget icon) {
    final active = menu == section;
    final compact = MediaQuery.sizeOf(context).width < 365;
    final color = active
        ? rust
        : value == null
        ? const Color(0xff796451)
        : basalt;
    void select() => setState(() => menu = section);
    return Semantics(
      button: true,
      selected: active,
      label: value == null ? role : '$role, $value',
      excludeSemantics: true,
      onTap: select,
      child: Material(
        color: active ? const Color(0xffffe4b8) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: select,
          child: Container(
            constraints: BoxConstraints(minHeight: compact ? 48 : 56),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 3 : 5,
              vertical: 5,
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: compact ? 21 : 24,
                  child: FittedBox(child: icon),
                ),
                SizedBox(width: compact ? 4 : 6),
                Expanded(
                  child: Text(
                    active ? role : value ?? role,
                    style: (compact ? GameText.compact : GameText.caption)
                        .copyWith(
                          color: color,
                          fontWeight: active ? FontWeight.bold : null,
                        ),
                  ),
                ),
                if (active && widget.lessons.isEmpty && widget.example == null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: rust,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget get parts {
    final transfer = draft.action == HeatAction.transfer;
    Widget material(bool source) {
      final property = source ? draft.source : draft.target;
      final prefix = !transfer
          ? ''
          : source
          ? 'From '
          : 'To ';
      return part(
        source ? _Menu.sources : _Menu.targets,
        source
            ? 'Source'
            : draft.action is PhysicalAction
            ? 'Optional'
            : 'Target',
        property == null ? null : '$prefix${property.label}',
        property == null
            ? Icon(
                source ? Icons.call_made_rounded : Icons.category_outlined,
                color: basalt,
              )
            : Mark(Spell.ahead, layer: 1, size: 30, slot: property),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        part(
          _Menu.actions,
          'Action',
          draft.action?.label,
          draft.action == null
              ? const Icon(Icons.bolt_outlined, color: basalt)
              : actionIcon(draft.action!),
        ),
        if (transfer && !widget.form.usesStores) material(true),
        if (!widget.form.usesStores &&
                widget.form != NibForm.spark &&
                draft.action is! PhysicalAction ||
            (draft.action == PhysicalAction.push ||
                    draft.action == PhysicalAction.pull) &&
                widget.palette.introducesTarget(Property.heavy))
          material(false),
        if (draft.action is! PhysicalAction ||
            (draft.action as PhysicalAction).needsReach)
          part(
            _Menu.reaches,
            'Reach',
            draft.reach?.reachLabel,
            draft.reach == null
                ? const Icon(Icons.radar_rounded, color: basalt)
                : Mark(draft.reach!, layer: 2, size: 30),
          ),
      ],
    );
  }

  void chooseReach(Spell reach) => change((
    action: draft.action,
    source: draft.source,
    target: draft.target,
    reach: reach == draft.reach ? null : reach,
  ));

  Widget compassCell(Spell? reach) {
    final selected = reach != null && reach == draft.reach;
    final guided =
        reach != null &&
        reach == widget.example?.reach &&
        draft.action == widget.example?.action;
    return Expanded(
      child: SizedBox(
        height: 48,
        child: reach == null
            ? Center(
                child: FittedBox(
                  child: Text(
                    draft.action == null
                        ? 'Nib'
                        : draft.action == HeatAction.transfer
                        ? transferDistance
                        : '1 cell',
                    style: GameText.compact.copyWith(color: basalt),
                  ),
                ),
              )
            : Semantics(
                label: reach.reachLabel,
                button: true,
                selected: selected,
                child: InkWell(
                  onTap: () => chooseReach(reach),
                  borderRadius: BorderRadius.circular(12),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: selected || guided
                          ? const Color(0xffffe4b8)
                          : null,
                      border: guided ? Border.all(color: rust, width: 2) : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Mark(
                        reach,
                        layer: 2,
                        size: 32,
                        ink: selected ? rust : basalt,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget get compass => Column(
    children: [
      for (final line in const [
        [Spell.upLeft, Spell.up, Spell.upRight],
        [Spell.left, null, Spell.right],
        [Spell.downLeft, Spell.down, Spell.downRight],
      ])
        Row(children: line.map(compassCell).toList()),
    ],
  );

  Widget get choices {
    final choosingSource = menu == _Menu.sources;
    final selected = choosingSource ? draft.source : draft.target;

    final rows = switch (menu) {
      _Menu.actions => [
        for (final action in <GlyphAction>{
          ?widget.example?.action,
          ...widget.form.actions,
          if (widget.palette.hasPhysicalGlyphs) ...PhysicalAction.values,
        }.where(widget.palette.introducesAction))
          row(
            action.label,
            actionIcon(action),
            hint: switch (action) {
              PhysicalAction.push || PhysicalAction.pull
                  when widget.form == NibForm.spark &&
                      !widget.palette.introducesTarget(
                        Property.looseElectrical,
                      ) =>
                'Loose by default. Heavy includes walls and heavy pieces.',
              PhysicalAction a => a.explanationFor(widget.form),
              HeatAction.give when widget.form == NibForm.lodestone =>
                'Power a winding',
              HeatAction.take when widget.form == NibForm.lodestone =>
                'Recover the remaining pulse',
              HeatAction.transfer when widget.form == NibForm.lodestone =>
                'Move a pulse between windings',
              HeatAction.give when widget.form.usesStores =>
                'Fill a tank with compressed air',
              HeatAction.take when widget.form.usesStores =>
                'Draw air from a tank into Nib',
              HeatAction.transfer when widget.form.usesStores =>
                'Move air between tanks along the arrow',
              HeatAction.give when widget.form == NibForm.spark =>
                'Charge an empty capacitor',
              HeatAction.take when widget.form == NibForm.spark =>
                'Take charge from a full capacitor',
              HeatAction.give when widget.form == NibForm.frost =>
                'Give cold to liquid to freeze it',
              HeatAction.give => 'Send heat from Nib to the target',
              HeatAction.take when widget.form == NibForm.frost =>
                'Take cold to thaw ice or warm water',
              HeatAction.take => 'Draw heat into Nib from an adjacent cell',
              HeatAction.transfer =>
                'Move heat between cells, even through walls',
            },
            selected: draft.action == action,
            tap: () => change((
              action: action == draft.action ? null : action,
              source:
                  widget.form.usesStores &&
                      action == HeatAction.transfer &&
                      draft.action != action
                  ? Property.pressurized
                  : null,
              target: widget.form.usesStores || widget.form == NibForm.spark
                  ? draft.action != action
                        ? widget.form.implicitTarget(action)
                        : null
                  : action is PhysicalAction ||
                        draft.action is PhysicalAction ||
                        action == HeatAction.transfer &&
                            draft.target == Property.wetFlammable
                  ? null
                  : draft.target,
              reach: action is PhysicalAction && !action.needsReach
                  ? null
                  : draft.reach,
            )),
          ),
      ],
      _Menu.sources || _Menu.targets => [
        for (final property
            in (draft.action is PhysicalAction
                    ? [
                        Property.heavy,
                        if (widget.form == NibForm.spark)
                          Property.looseElectrical
                        else
                          Property.looseWet,
                      ]
                    : [
                        ...Property.heatTargets,
                        if (draft.action != HeatAction.transfer)
                          Property.wetFlammable,
                      ])
                .where(widget.palette.introducesTarget))
          row(
            property.label,
            Mark(Spell.ahead, layer: 1, size: 30, slot: property),
            hint:
                widget.form == NibForm.frost &&
                    property == Property.liquid &&
                    draft.action == HeatAction.give
                ? 'Cool first, then freeze up to half a cell'
                : property == Property.hot
                ? 'Any material with stored heat'
                : null,
            selected: selected == property,
            tap: () {
              final next = selected == property ? null : property;
              change((
                action: draft.action,
                source: choosingSource ? next : draft.source,
                target: choosingSource ? draft.target : next,
                reach: draft.reach,
              ));
            },
          ),
      ],
      _Menu.reaches => [
        for (final reach in [
          Spell.ahead,
          if (widget.palette.reached(Level.firstLight)) Spell.nearby,
        ])
          row(
            reach.reachLabel,
            Mark(reach, layer: 2, size: 30),
            selected: draft.reach == reach,
            tap: () => chooseReach(reach),
          ),
        if (widget.palette.reached(Level.firstLight)) compass,
      ],
      _Menu.preview => [Center(child: preview(136))],
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, item) in rows.indexed) ...[
          if (index > 0) const Divider(height: 1, color: Color(0xffdfd0bd)),
          item,
        ],
      ],
    );
  }

  Widget mode(bool draw, bool showIcon) {
    final selected = drawing == draw;
    final icon = switch ((draw, selected)) {
      (true, true) => Icons.edit_rounded,
      (true, false) => Icons.edit_outlined,
      (false, true) => Icons.layers_rounded,
      (false, false) => Icons.layers_outlined,
    };
    return Expanded(
      flex: draw ? 4 : 5,
      child: Semantics(
        selected: selected,
        child: TextButton(
          style: paperButtonStyle(primary: selected, compact: true),
          onPressed: () => setState(() {
            recognition.reset();
            drawing = draw;
          }),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showIcon) ...[
                  Icon(icon, size: 19),
                  const SizedBox(width: 6),
                ],
                Text(draw ? 'Draw' : 'Assemble'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget exampleStrip(Composition example) {
    final mark = Inscription.assembled(example);
    final matches = (drawing ? drawingMark.parts : draft) == example;
    return Row(
      children: [
        Mark(mark.reach, parts: example, size: 44),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Try ${mark.label}',
            style: GameText.action.copyWith(color: basalt),
          ),
        ),
        if (matches)
          const Icon(
            Icons.check_circle_rounded,
            color: teal,
            semanticLabel: 'Example matched',
          ),
      ],
    );
  }

  String? get pairFeedback {
    if (widget.form.usesStores || widget.form == NibForm.spark) {
      return null;
    }
    final materials = lines.materialSigns.toList();
    if (materials.length != 2) return null;
    final transfer = lines.any((l) => l.symbol == GlyphStroke.transfer);
    if (lines.joinSegment != null) {
      if (transfer || !lines.wetFuelSigns) return 'Separate the two properties';
      return Property.wetFlammable.label;
    }
    if (lines.wetFuelSigns &&
        !transfer &&
        lines.any(
          (l) => l.symbol == GlyphStroke.give || l.symbol == GlyphStroke.take,
        )) {
      return 'Touch the drop to the peaks';
    }
    if (transfer) {
      final ordered = lines.transferSigns;
      if (ordered == null) return 'Draw one property on each side';
      String label(InkStroke s) =>
          Property.heatTargets.singleWhere((p) => p.stroke == s.symbol).label;
      return '${label(ordered.first)} → ${label(ordered.last)}';
    }
    return null;
  }

  Widget workArea(double height) => Flexible(
    child: Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 9),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: drawing
            ? DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xffd8bfa2)),
                  color: const Color(0xfffff6e6),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Several strokes can finish before the pad rebuilds.
                      AnimatedBuilder(
                        animation: recognition,
                        builder: (context, _) => DrawingPad(
                          lines: lines,
                          emphasis: emphasis,
                          onStroke: finishStroke,
                          onRemove: (stroke) =>
                              changeInk([...lines]..remove(stroke)),
                        ),
                      ),
                      if ((widget.example == null ? pairFeedback : null)
                          case final feedback?)
                        Positioned(
                          top: 4,
                          left: 8,
                          right: 8,
                          child: IgnorePointer(
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                feedback,
                                textAlign: TextAlign.center,
                                style: GameText.detail.copyWith(color: basalt),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 44,
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: height),
                        child: Center(child: parts),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 20, color: Color(0xffdfd0bd)),
                  Expanded(
                    flex: 56,
                    child: SingleChildScrollView(
                      key: ValueKey(menu),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: height),
                        child: Center(child: choices),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    ),
  );

  bool get canErase => drawing ? lines.isNotEmpty : draft != emptySlot;

  Widget guidedTool(ActionButton button, _Cue step) => Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.center,
    children: [
      button,
      if (lesson != null &&
          (drawing || menu != _Menu.reaches) &&
          cue == step &&
          !(step == _Cue.undo && earlierMiss))
        Positioned(
          bottom: 59,
          right: step == _Cue.back ? 0 : null,
          child: TutorialBubble(
            step == _Cue.undo ? 'Undo' : 'Back',
            endInset: step == _Cue.back ? 24 : null,
          ),
        ),
    ],
  );

  Widget get tools {
    final canUndo = drawing
        ? lines.isNotEmpty || inkHistory.isNotEmpty
        : history.isNotEmpty;
    final choosing =
        !drawing && nextPart == _Menu.preview && menu != _Menu.preview;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, bounds) {
                // Give the labels priority on narrow screens and at large type.
                final textSize = MediaQuery.textScalerOf(context).scale(15);
                final showIcons = bounds.maxWidth >= 90 + 8 * textSize;
                return Row(
                  children: [
                    mode(true, showIcons),
                    const SizedBox(width: 10),
                    mode(false, showIcons),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          guidedTool(
            ActionButton(
              'Undo',
              Icons.undo_rounded,
              canUndo ? undo : null,
              onPaper: true,
            ),
            _Cue.undo,
          ),
          if (choosing)
            guidedTool(
              ActionButton(
                'Back to strokes',
                Icons.arrow_back_rounded,
                () => setState(() => menu = _Menu.preview),
                onPaper: true,
              ),
              _Cue.back,
            )
          else
            EraseButton(
              label: 'Erase glyph',
              onPressed: canErase ? erase : null,
              color: basalt,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final cell = ControlBand.cellWidth(context, widget.count);
    final control = ControlBand.controlWidth(context, widget.count);
    final inset = widget.sidePanel ? 16.0 : ControlBand.inset(context) + 9;
    final switching = !original.isEmpty && drawing != (original.ink != null);
    final locked =
        !widget.palette.hasPhysicalGlyphs &&
        drawing &&
        drawingMark.parts?.action is PhysicalAction;
    final canConfirm =
        !locked &&
        (drawing || draft.program != null) &&
        (!switching || canErase);
    final height = math.min(
      screen.width - 2 * inset,
      widget.sidePanel
          ? screen.height * .50
          : (screen.height * .30).clamp(200.0, 256.0),
    );
    final panel = ClipPath(
      clipper: const _Ridge(),
      child: Material(
        color: rockBase,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 5),
            Flexible(
              child: ClipPath(
                clipper: const _Ridge(),
                child: Material(
                  color: paper,
                  child: Padding(
                    // Keep the toolbar fixed as the paper grows upwards.
                    padding: EdgeInsets.fromLTRB(
                      inset,
                      _Ridge.depth / 2,
                      inset,
                      0,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (locked)
                          Text(
                            'Physical glyphs are unavailable here.',
                            style: GameText.detail.copyWith(color: rust),
                          ),
                        if (widget.example case final example?)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: exampleStrip(example),
                          ),
                        workArea(height),
                        tools,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ControlBand(
              sidePanel: widget.sidePanel,
              paperAbove: true,
              slotCount: widget.count,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: control,
                      child: ActionButton(
                        'Cancel changes',
                        Icons.close,
                        () => widget.close(null),
                      ),
                    ),
                  ),
                  ControlBand.glyphStrip(context, widget.count, [
                    for (int i = 0; i < widget.count; i++)
                      if (i != widget.index)
                        SizedBox(
                          width: cell,
                          height: ControlBand.slotHeight(context, widget.count),
                          child: widget.count == 8
                              ? ExcludeSemantics(
                                  child: Opacity(
                                    opacity: .55,
                                    child: Center(
                                      child: thumbnail(
                                        widget.marks[i],
                                        assembleDrawings:
                                            widget.assembleDrawings,
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        )
                      else
                        Semantics(
                          button: true,
                          label: 'Close glyph editor',
                          child: InkWell(
                            onTap: () => widget.close(null),
                            child: SizedBox(
                              width: widget.count == 1
                                  ? ControlBand.slotWidth(context)
                                  : cell,
                              height: ControlBand.slotHeight(
                                context,
                                widget.count,
                              ),
                              child: Center(child: slotPreview),
                            ),
                          ),
                        ),
                  ], sidePanel: widget.sidePanel),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: control,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          ActionButton(
                            widget.restarting && !unchanged
                                ? 'Apply and restart'
                                : 'Confirm spell',
                            Icons.check_rounded,
                            canConfirm ? confirm : null,
                            primary: true,
                          ),
                          if (lesson != null &&
                              cue == _Cue.save &&
                              completedRule.matchesExample(lesson!))
                            Positioned(
                              right: 62,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: math.max(
                                    48,
                                    screen.width / 2 - inset - 80,
                                  ),
                                ),
                                child: const TutorialBubble(
                                  'Save',
                                  direction: AxisDirection.right,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (lesson == null && !drawing) return panel;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        panel,
        Positioned(
          top: -10,
          left: inset,
          right: inset,
          child: FractionalTranslation(
            translation: const Offset(0, -1),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: screen.height * .21),
                child: AnimatedBuilder(
                  animation: recognition,
                  child: lesson == null ? null : instruction(),
                  builder: (context, hint) {
                    if (!recognition.isAnimating) {
                      return hint ?? const SizedBox.shrink();
                    }
                    return Opacity(
                      opacity: emphasis,
                      child: TutorialBubble(_strokeLabel(lines.last.symbol!)),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Ridge extends CustomClipper<Path> {
  const _Ridge();
  static const depth = 10.0;
  @override
  Path getClip(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(0, depth)
      ..lineTo(.17 * w, 3)
      ..lineTo(.48 * w, 6)
      ..lineTo(.79 * w, 0)
      ..lineTo(w, 8)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
  }

  @override
  bool shouldReclip(_Ridge old) => false;
}

class GlyphBrackets extends CustomPainter {
  const GlyphBrackets(this.count, {this.tiles = false});
  final bool tiles;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    // Frame just the ink within the taller tap targets.
    final inset = tiles
        ? -9.0
        : count == 1
        ? math.max(0.0, (size.width - 64) / 2)
        : 0.0;
    final right = size.width - inset;
    const top = 8.0, arm = 8.0;
    final bottom = size.height - top;
    canvas.drawPath(
      Path()
        ..moveTo(inset + arm, top)
        ..lineTo(inset, top)
        ..lineTo(inset, bottom)
        ..lineTo(inset + arm, bottom)
        ..moveTo(right - arm, top)
        ..lineTo(right, top)
        ..lineTo(right, bottom)
        ..lineTo(right - arm, bottom),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2
        ..color = paper.withValues(alpha: .68),
    );
  }

  @override
  bool shouldRepaint(GlyphBrackets old) =>
      old.count != count || old.tiles != tiles;
}

/// The header fits the meters. The footer reserves room for the glyph marker.
class ControlBand extends StatelessWidget {
  const ControlBand({
    super.key,
    required this.child,
    this.slotCount = 0,
    this.top = false,
    this.sidePanel = false,
    this.paperAbove = false,
    this.paperBelow = true,
  });
  final int slotCount;
  final bool top, sidePanel, paperAbove, paperBelow;
  // Leave a half-line below the centred 40 px mark for the status.
  // The room and both editors share this geometry.
  static const _verticalPadding = 9.0;
  static const _titleHeight = 52.0;
  static const headerHeight = _titleHeight + 2 * _verticalPadding;
  static const _doubleRowHeight = 60.0;
  static const _singleRowHeight = 66.0;
  static double slotHeight(BuildContext context, int count) =>
      rowsFor(context, count) == 2 ? _doubleRowHeight : _singleRowHeight;

  static const _gap = 4.0;
  static const _slotWidth = 48.0;
  static double _requiredWidth(int columns) =>
      (columns + 3) * _slotWidth + 2 * _gap;

  // Spend spare margin before wrapping, keeping the minimum phone inset.
  static double _bandInset(BuildContext context, int count) {
    final normal = inset(context);
    if (count <= 4) return normal;
    final spare =
        (MediaQuery.sizeOf(context).width - _requiredWidth(count)) / 2;
    return spare >= math.max(6, sideInset(context))
        ? math.min(normal, spare)
        : normal;
  }

  static double _available(BuildContext context, int count) =>
      MediaQuery.sizeOf(context).width - 2 * _bandInset(context, count);

  static int _columns(BuildContext context, int count) =>
      count > 4 && _available(context, count) < _requiredWidth(count)
      ? count ~/ 2
      : count;

  static int rowsFor(BuildContext context, int count) =>
      _columns(context, count) < count ? 2 : 1;

  static bool stackPlayback(BuildContext context, int count) =>
      count == 8 && _available(context, count) < _requiredWidth(4);

  static double controlWidth(BuildContext context, int count) {
    // Four glyphs always share one row with all three controls.
    if (count != 4) return 48;
    return ((_available(context, count) - 2 * _gap) / 7).clamp(42.0, 48.0);
  }

  static double cellWidth(BuildContext context, int count) {
    final tools = stackPlayback(context, count) ? 2 : 3;
    final space =
        _available(context, count) -
        tools * controlWidth(context, count) -
        2 * _gap;
    return math.min(_slotWidth, space / _columns(context, count));
  }

  // Erase and Play have equal widths. Reserve the extra speed column
  // when centring the strip, the active editor slot and its tutorial cue.
  static double speedInset(BuildContext context, int count) =>
      stackPlayback(context, count) ? 0 : controlWidth(context, count);

  static Widget glyphStrip(
    BuildContext context,
    int count,
    List<Widget> slots, {
    bool sidePanel = false,
  }) {
    final strip = CustomPaint(
      painter: GlyphBrackets(count),
      child: rowsFor(context, count) == 2
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var start = 0; start < count; start += count ~/ 2)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: slots.sublist(start, start + count ~/ 2),
                  ),
              ],
            )
          : Row(mainAxisSize: MainAxisSize.min, children: slots),
    );
    if (sidePanel) return strip;
    return Padding(
      padding: EdgeInsets.only(right: speedInset(context, count)),
      child: Center(child: strip),
    );
  }

  final Widget child;

  // Protect both ends of the toolbar from a one-sided cutout.
  static double sideInset(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    return math.max(safe.left, safe.right);
  }

  static double inset(BuildContext context) => math.max(
    sideInset(context),
    (MediaQuery.sizeOf(context).width * .08 - 18).clamp(6.0, 22.0),
  );

  static double slotWidth(BuildContext context) =>
      _available(context, 1) - 3 * controlWidth(context, 1) - 2 * _gap;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: Etching(
      sidePanel: sidePanel,
      top: top,
      paperAbove: paperAbove,
      paperBelow: paperBelow,
    ),
    child: Padding(
      padding:
          EdgeInsets.symmetric(
            horizontal: sidePanel && !paperAbove
                ? 16
                : _bandInset(context, slotCount),
            vertical: _verticalPadding,
          ).copyWith(
            left: top && !sidePanel ? MediaQuery.paddingOf(context).left : null,
            bottom:
                _verticalPadding + (top && paperBelow ? Etching.paperEdge : 0),
          ),
      child: SizedBox(
        height: top
            ? _titleHeight
            : rowsFor(context, slotCount) > 1
            ? 2 * _doubleRowHeight
            : _singleRowHeight,
        child: child,
      ),
    ),
  );
}

class Etching extends CustomPainter {
  const Etching({
    this.top = false,
    this.sidePanel = false,
    this.paperAbove = false,
    this.paperBelow = true,
  });
  // Space outside the lower rule, including the uneven edge of the paper.
  static const paperEdge = 15.0;
  static const ruleInset = 5.0;
  static const ruleWidth = 2.5;
  static const ruleEdge = 1.0;
  static const ruleColor = Color(0xffe9bc79);
  final bool top, sidePanel, paperAbove, paperBelow;
  static Path upperRule() => Path()
    ..moveTo(0, 6)
    ..quadraticBezierTo(85, 1, 185, 6)
    ..quadraticBezierTo(285, 11, 400, 4);

  static Path lowerRule(double y, {required bool top}) => Path()
    ..moveTo(0, y)
    ..cubicTo(100, y + (top ? -10 : 8), 230, y + (top ? 9 : -6), 400, y - 3);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, 1);
    final h = size.height;
    if (top && paperBelow) {
      canvas.drawPath(
        Path()
          ..moveTo(0, h)
          ..lineTo(0, h - 2)
          ..lineTo(119, h - 10)
          ..lineTo(311, h - 5)
          ..lineTo(400, h - 10)
          ..lineTo(400, h)
          ..close(),
        Paint()..color = paper,
      );
    }
    // Dark edging separates the gold from both the sky and the ice.
    void rule(Path path) {
      final ink = Paint()..style = PaintingStyle.stroke;
      canvas.drawPath(
        path,
        ink
          ..strokeWidth = ruleWidth + 2 * ruleEdge
          ..color = rockBase,
      );
      canvas.drawPath(
        path,
        ink
          ..strokeWidth = ruleWidth
          ..color = ruleColor,
      );
    }

    final upper = upperRule();
    if (paperAbove) {
      canvas.drawPath(
        upper
          ..lineTo(400, 0)
          ..lineTo(0, 0)
          ..close(),
        Paint()..color = paper,
      );
    } else if (!sidePanel || !top) {
      rule(upper);
    }
    final y = h - ruleInset - (top && paperBelow ? paperEdge : 0);
    if (!sidePanel || top) rule(lowerRule(y, top: top));
    canvas.restore();
  }

  @override
  bool shouldRepaint(Etching old) =>
      old.sidePanel != sidePanel ||
      old.top != top ||
      old.paperAbove != paperAbove ||
      old.paperBelow != paperBelow;
}

class EraseButton extends StatelessWidget {
  const EraseButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = paper,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    icon: CustomPaint(
      size: const Size.square(22),
      painter: _Eraser(
        onPressed == null ? color.withValues(alpha: .36) : color,
      ),
    ),
  );
}

class _Eraser extends CustomPainter {
  const _Eraser(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(3, 14)
        ..lineTo(15, 2)
        ..lineTo(22, 9)
        ..lineTo(10, 21)
        ..lineTo(9, 21)
        ..close()
        ..moveTo(7, 10)
        ..lineTo(14, 17)
        ..moveTo(9, 21)
        ..lineTo(22, 21),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Eraser old) => color != old.color;
}
