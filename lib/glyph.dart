import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'drawing_pad.dart';
import 'recognizer.dart';
import 'shaft.dart';
import 'tutorial.dart';
import 'tutorial_bubble.dart';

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
    child: spell == Spell.empty || parts == emptySlot
        ? Icon(Icons.add_rounded, color: ink ?? basalt, size: size * .75)
        : CustomPaint(painter: _Strokes(spell, ink, layer, parts, slot)),
  );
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
    // Centre each isolated stroke in the legend.
    final box = switch (layer) {
      0 => const Rect.fromLTWH(18, 9, 28, 28),
      1 when slot == Property.flammable => const Rect.fromLTWH(
        11,
        22.5,
        42,
        42,
      ),
      1 when slot == Property.hot => const Rect.fromLTWH(8, 4, 48, 48),
      1 => const Rect.fromLTWH(6, 10, 52, 52),
      2 when spell.direction != null => Rect.fromCenter(
        center: strokePath(spell.stroke).getBounds().center,
        width: 64,
        height: 64,
      ),
      2 when spell == Spell.ahead => const Rect.fromLTWH(-2, -14, 68, 68),
      _ => const Rect.fromLTWH(-2, -2, 68, 68),
    };
    canvas.scale(size.width / box.width);
    canvas.translate(-box.left, -box.top);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = switch (layer) {
        0 => 2.3,
        1 when slot == Property.flammable => 3.1,
        1 => 3.8,
        2 => 4.5,
        _ => size.width > 72 ? 3.0 : 3.8,
      };
    canvas.save();
    if (layer == null && spell.direction != null) {
      canvas.translate(25, 39);
      canvas.scale(.80);
      canvas.translate(-32, -32);
    }
    final transfer = layer == null && parts?.action == HeatAction.transfer;
    if (layer == 0 ||
        (layer == null && (parts == null || parts!.action != null))) {
      line.color = ink ?? heatInk;
      canvas.save();
      final action = parts?.action ?? HeatAction.give;
      // Leave clearance for the corners of each enclosing stroke.
      if (layer == null && !transfer && slot != Property.flammable) {
        if (slot == Property.hot) {
          canvas.translate(32, 33);
          canvas.scale(action == HeatAction.take ? .60 : .69);
        } else {
          canvas.translate(32, slot == Property.meltable ? 35 : 38);
          if (action == HeatAction.take) canvas.scale(.76);
        }
        canvas.translate(-32, -23);
      }
      canvas.drawPath(strokePath(action.stroke), line);
      canvas.restore();
    }
    if (transfer) {
      void endpoint(Property? property, double x) {
        if (property == null) return;
        final path = strokePath(property.stroke);
        final bounds = path.getBounds();
        final scale = 18 / bounds.longestSide;
        canvas.save();
        canvas.translate(x, 40);
        canvas.scale(scale);
        canvas.translate(-bounds.center.dx, -bounds.center.dy);
        final weight = line.strokeWidth;
        line.strokeWidth = weight * .84 / scale;
        line.color =
            ink ?? (property == Property.flammable ? flammableInk : teal);
        canvas.drawPath(path, line);
        line.strokeWidth = weight;
        canvas.restore();
      }

      endpoint(parts!.source, 20.5);
      endpoint(parts!.target, 43.5);
    } else if (layer == 1 ||
        (layer == null && (parts == null || parts!.target != null))) {
      final color = slot == Property.flammable ? flammableInk : teal;
      line.color = ink ?? color;
      canvas.drawPath(strokePath(slot.stroke), line);
    }
    canvas.restore();
    if (layer == 2 ||
        (layer == null && (parts == null || parts!.reach != null))) {
      line.color = ink ?? basalt;
      if (layer == null && spell.direction != null) {
        canvas.translate(50, 14);
        canvas.scale(.51);
        canvas.translate(-32, -32);
        line.strokeWidth *= 1.8;
      }
      canvas.drawPath(strokePath(spell.stroke), line);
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
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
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
  });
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
      foregroundColor: primary || onPaper ? basalt : paper,
      disabledForegroundColor: onPaper ? basalt.withValues(alpha: .36) : null,
      minimumSize: Size.square(compact ? 42 : 48),
      tapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: primary ? amber : null,
    ),
    icon: Icon(icon, size: primary && !compact ? 27 : 24),
  );
}

Widget thumbnail(Inscription mark, double highlight) => mark.ink == null
    ? Mark(
        mark.reach,
        parts: mark.parts,
        slot: mark.parts?.target ?? Property.flammable,
        ink: Color.lerp(paper, amber, highlight),
      )
    : SizedBox.square(
        dimension: 40,
        child: CustomPaint(painter: Handwriting.slot(mark.ink!, highlight)),
      );

class Editor extends StatefulWidget {
  const Editor({
    super.key,
    required this.original,
    required this.lessons,
    required this.index,
    required this.count,
    required this.restarting,
    required this.close,
  });
  final Inscription original;
  final List<Rule> lessons;
  final int index, count;
  final bool restarting;
  final ValueChanged<Inscription?> close;

  @override
  State<Editor> createState() => _EditorState();
}

enum _Menu { strokes, actions, sources, targets, reaches }

enum _Cue { action, source, target, ahead, undo, save, back }

class _EditorState extends State<Editor> {
  Inscription get original => widget.original;
  late bool drawing = original.ink != null || original.isEmpty;
  // Switching tools never translates the ink into answers in the palette.
  late InkLines lines = original.ink ?? const [];
  late Composition draft = original.ink == null ? original.parts! : emptySlot;
  final history = <Composition>[];
  final inkHistory = <InkLines>[];
  var menu = _Menu.strokes;

  bool get unchanged => drawing
      ? listEquals(lines, original.ink ?? const <InkStroke>[])
      : draft == (original.ink == null ? original.parts : emptySlot);

  void confirm() {
    if (unchanged) return widget.close(original);
    widget.close(
      drawing ? Inscription.fromStrokes(lines) : Inscription.assembled(draft),
    );
  }

  void change(Composition value) => setState(() {
    history.add(draft);
    draft = value;
    menu = _Menu.strokes;
  });

  void changeInk(InkLines next) => setState(() {
    inkHistory.add(lines);
    lines = next;
  });

  void undo() => setState(() {
    if (drawing) {
      lines = inkHistory.isEmpty
          ? lines.sublist(0, lines.length - 1)
          : inkHistory.removeLast();
    } else {
      draft = history.removeLast();
      menu = _Menu.strokes;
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

  Widget row(
    String text,
    Widget mark, {
    required VoidCallback tap,
    bool selected = false,
    bool more = false,
    bool guide = false,
    String? hint,
    String? detail,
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    color: selected ? rust : basalt,
                    fontWeight: FontWeight.w600,
                    fontSize: screen.width < 365 ? 13 : 15,
                  ),
                ),
                if (detail != null)
                  Text(
                    detail,
                    style: const TextStyle(color: basalt, fontSize: 12),
                  ),
              ],
            ),
          ),
          if (selected) const Icon(Icons.check, color: rust, size: 18),
          if (guide && lesson != null)
            const Icon(Icons.arrow_back_rounded, color: rust, size: 20)
          else if (more)
            const Icon(Icons.chevron_right, color: Color(0xff7e6247), size: 19),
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

  Widget actionIcon(HeatAction action) => Mark(
    Spell.ahead,
    layer: 0,
    size: 30,
    parts: (action: action, source: null, target: null, reach: null),
  );

  Rule? get lesson => widget.lessons.forDraft(drawing ? lines : null, draft);

  Rule get completedRule =>
      (drawing ? Inscription.fromStrokes(lines) : Inscription.assembled(draft))
          .compile()!;

  bool get earlierMiss =>
      lines.last.symbol != null && lines.any((line) => line.symbol == null);

  // Follow the player's action, even when it differs from the example.
  HeatAction get suggested => lesson?.action ?? HeatAction.give;
  Property get lessonTarget => lesson?.target ?? Property.flammable;

  _Cue get cue {
    if (!drawing) {
      return switch (menu) {
        _Menu.actions => draft.action == suggested ? _Cue.back : _Cue.action,
        _Menu.targets => draft.target == lessonTarget ? _Cue.back : _Cue.target,
        _Menu.reaches => draft.reach != null ? _Cue.back : _Cue.ahead,
        _Menu.sources => draft.source == Property.hot ? _Cue.back : _Cue.source,
        _Menu.strokes when draft.action == null => _Cue.action,
        _Menu.strokes
            when draft.action == HeatAction.transfer && draft.source == null =>
          _Cue.source,
        _Menu.strokes when draft.target == null => _Cue.target,
        _Menu.strokes when draft.reach == null => _Cue.ahead,
        _Menu.strokes => _Cue.save,
      };
    }

    return switch (lines.nextStep(suggested)) {
      DrawingStep.action => _Cue.action,
      DrawingStep.source => _Cue.source,
      DrawingStep.target => _Cue.target,
      DrawingStep.reach => _Cue.ahead,
      DrawingStep.complete => _Cue.save,
      _ => _Cue.undo,
    };
  }

  Widget instruction() {
    final step = cue;
    final example = lesson!;
    if (example.action == HeatAction.transfer &&
        (step == _Cue.ahead || step == _Cue.save)) {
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
      return TutorialBubble(
        rule.meaning.title,
        detail: matches ? rule.meaning.detail : 'Try ${lesson!.suggestion}.',
      );
    }
    if (step == _Cue.undo) {
      return TutorialBubble(
        earlierMiss ? 'Hold the plain line to erase it' : 'Check the drawing',
        detail: lines.correction(suggested),
      );
    }
    if (step == _Cue.back) {
      if (menu == _Menu.reaches && draft.reach?.direction != null) {
        return TutorialBubble(
          'Aim ${draft.reach!.reachLabel.toLowerCase()}',
          detail: switch (draft.action) {
            HeatAction.transfer =>
              'First visible match. Both ends within 3 cells.',
            null => 'The arrow stays fixed when Pip turns.',
            _ => 'Only the neighbouring cell counts.',
          },
        );
      }
      return const TutorialBubble(
        'This part is set',
        detail: 'Go back or choose a replacement.',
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
            ? 'Action · Give heat from Pip’s flame.'
            : drawing
            ? 'Four strokes in one slot. Lift after each.'
            : 'Action · Transfer heat between cells.',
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
          Property.liquid => 'Target · Liquid selects the water.',
          _ => 'Target · Flammable selects timber.',
        },
        Mark(Spell.ahead, layer: 1, size: 33, slot: lessonTarget, ink: amber),
      ),
      _ => (
        'Draw an arch above',
        'Ahead',
        transfer
            ? 'Ahead · Both ends within 3 cells of Pip.'
            : 'Ahead · Aim at the adjacent barrier.',
        const Mark(Spell.ahead, layer: 2, size: 33, ink: amber),
      ),
    };
    return TutorialBubble(
      drawing ? shape : 'Choose $choice',
      detail: detail,
      example: mark,
    );
  }

  Widget materialRow({required bool source}) {
    final property = source ? draft.source : draft.target;
    final transfer = draft.action == HeatAction.transfer;
    final role = source ? 'Source' : 'Target';
    final prefix = !transfer
        ? ''
        : source
        ? 'From '
        : 'To ';
    return row(
      property == null ? role : '$prefix${property.label}',
      property == null
          ? Icon(
              source ? Icons.call_made_rounded : Icons.category_outlined,
              size: 30,
              color: basalt,
            )
          : Mark(Spell.ahead, layer: 1, size: 30, slot: property),
      more: true,
      guide: cue == (source ? _Cue.source : _Cue.target),
      tap: () => setState(() => menu = source ? _Menu.sources : _Menu.targets),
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
    return Expanded(
      child: SizedBox(
        height: 48,
        child: reach == null
            ? Center(
                child: FittedBox(
                  child: Text(
                    draft.action == null
                        ? 'Pip'
                        : draft.action == HeatAction.transfer
                        ? '3 cells'
                        : '1 cell',
                    style: const TextStyle(
                      color: basalt,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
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
                      color: selected ? const Color(0xffffe4b8) : null,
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

  Widget get strokes {
    final nextCue = cue;
    final choosingSource = menu == _Menu.sources;
    final selected = choosingSource ? draft.source : draft.target;

    final rows = switch (menu) {
      _Menu.actions => [
        for (final action in HeatAction.values)
          row(
            action.label,
            actionIcon(action),
            hint: switch (action) {
              HeatAction.give => 'Send heat from Pip to the target',
              HeatAction.take => 'Draw heat into Pip from an adjacent cell',
              HeatAction.transfer =>
                'Move heat between two cells visible to Pip',
            },
            guide: nextCue == _Cue.action && action == suggested,
            selected: draft.action == action,
            tap: () => change((
              action: action == draft.action ? null : action,
              source: null,
              target: draft.target,
              reach: draft.reach,
            )),
          ),
      ],
      _Menu.sources || _Menu.targets => [
        for (final property in Property.heatTargets)
          row(
            property.label,
            Mark(Spell.ahead, layer: 1, size: 30, slot: property),
            hint: property == Property.hot
                ? 'Any material with stored heat'
                : null,
            guide: choosingSource
                ? nextCue == _Cue.source && property == Property.hot
                : nextCue == _Cue.target && property == lessonTarget,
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
        for (final reach in [Spell.ahead, Spell.nearby])
          row(
            reach.reachLabel,
            Mark(reach, layer: 2, size: 30),
            detail: switch ((reach, draft.action)) {
              (Spell.nearby, _) => 'Share · visible 3 × 3',
              (_, HeatAction.transfer) => 'Next barrier · 3 cells',
              (_, null) => 'Next barrier',
              _ => 'Next barrier · adjacent',
            },
            guide: nextCue == _Cue.ahead && reach == Spell.ahead,
            selected: draft.reach == reach,
            tap: () => chooseReach(reach),
          ),
        Column(
          children: [
            for (final line in const [
              [Spell.upLeft, Spell.up, Spell.upRight],
              [Spell.left, null, Spell.right],
              [Spell.downLeft, Spell.down, Spell.downRight],
            ])
              Row(children: line.map(compassCell).toList()),
          ],
        ),
      ],
      _Menu.strokes => [
        row(
          draft.action?.label ?? 'Action',
          draft.action == null
              ? const Icon(Icons.bolt_outlined, size: 30, color: basalt)
              : actionIcon(draft.action!),
          more: true,
          guide: nextCue == _Cue.action,
          tap: () => setState(() => menu = _Menu.actions),
        ),
        if (draft.action == HeatAction.transfer) materialRow(source: true),
        materialRow(source: false),
        row(
          draft.reach?.reachLabel ?? 'Reach',
          draft.reach == null
              ? const Icon(Icons.radar_rounded, size: 30, color: basalt)
              : Mark(draft.reach!, layer: 2, size: 30),
          more: true,
          guide: nextCue == _Cue.ahead,
          tap: () => setState(() => menu = _Menu.reaches),
        ),
      ],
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
            drawing = draw;
            menu = _Menu.strokes;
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

  Widget workArea(double height) => Flexible(
    child: Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 9),
      child: SizedBox(
        // Keep the compass and canvas within the same footprint.
        height: drawing || menu == _Menu.reaches ? height : null,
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
                  // Several strokes can finish before the pad rebuilds.
                  child: DrawingPad(
                    lines: lines,
                    onStroke: (stroke) => changeInk([...lines, stroke]),
                    onRemove: (stroke) => changeInk([...lines]..remove(stroke)),
                  ),
                ),
              )
            : Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Center(
                      heightFactor: 1,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            preview(136),
                            if (menu == _Menu.reaches)
                              const SizedBox(
                                width: 136,
                                child: Text(
                                  'Draw an arrow in one stroke. Return to the tip between wings.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 13, color: basalt),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 6,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: height),
                      child: SingleChildScrollView(
                        key: ValueKey(menu),
                        child: strokes,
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
          menu != _Menu.reaches &&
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
    final choosing = !drawing && menu != _Menu.strokes;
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
                () => setState(() => menu = _Menu.strokes),
                onPaper: true,
              ),
              _Cue.back,
            )
          else
            IconButton(
              tooltip: 'Erase glyph',
              onPressed: canErase ? erase : null,
              icon: CustomPaint(
                size: const Size.square(22),
                painter: _Eraser(canErase),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final inset = ControlBand.inset(context) + 9;
    final switching = !original.isEmpty && drawing != (original.ink != null);
    final canConfirm =
        (drawing || draft.program != null) && (!switching || canErase);
    final height = math.min(
      screen.width - 2 * inset,
      (screen.height * .30).clamp(200.0, 256.0),
    );
    final panel = ClipPath(
      clipper: const _Ridge(),
      child: Material(
        color: basalt,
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
                      children: [workArea(height), tools],
                    ),
                  ),
                ),
              ),
            ),
            ControlBand(
              paperAbove: true,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: ControlBand.cellWidth(context),
                      child: ActionButton(
                        'Cancel changes',
                        Icons.close,
                        () => widget.close(null),
                      ),
                    ),
                  ),
                  ControlBand.glyphStrip(context, widget.count, [
                    SizedBox(
                      width: ControlBand.cellWidth(context) * widget.index,
                    ),
                    Semantics(
                      button: true,
                      label: 'Close glyph editor',
                      child: InkWell(
                        onTap: () => widget.close(null),
                        child: SizedBox(
                          width: widget.count == 1
                              ? ControlBand.slotWidth(context)
                              : ControlBand.cellWidth(context),
                          height: 66,
                          child: Center(
                            child: drawing
                                ? SizedBox.square(
                                    dimension: 40,
                                    child: CustomPaint(
                                      painter: Handwriting.editor(lines),
                                    ),
                                  )
                                : preview(40, amber),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width:
                          ControlBand.cellWidth(context) *
                          (widget.count - widget.index - 1),
                    ),
                  ]),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: ControlBand.cellWidth(context),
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
    if (lesson == null) return panel;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        panel,
        Positioned(
          top: -66,
          height: 56,
          left: inset,
          right: inset,
          child: Center(child: instruction()),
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

/// The header fits the meters. The footer reserves room for the glyph marker.
class ControlBand extends StatelessWidget {
  const ControlBand({
    super.key,
    required this.child,
    this.top = false,
    this.paperAbove = false,
  });
  final bool top, paperAbove;
  static double cellWidth(BuildContext context) =>
      math.min(48, (MediaQuery.sizeOf(context).width - 2 * inset(context)) / 7);

  // Settings sits on the left and two playback buttons on the right.
  // Reserve the extra cell on the right in both the room and editor.
  static Widget glyphStrip(
    BuildContext context,
    int count,
    List<Widget> slots, {
    CustomPainter? frame,
  }) => Padding(
    padding: EdgeInsets.only(right: count == 1 ? 0 : cellWidth(context)),
    child: CustomPaint(
      painter: frame,
      child: Row(mainAxisSize: MainAxisSize.min, children: slots),
    ),
  );
  final Widget child;

  // Keep the glyph on the chamber axis even with a one-sided cutout.
  static double sideInset(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    return math.max(safe.left, safe.right);
  }

  static double inset(BuildContext context) => math.max(
    sideInset(context),
    (MediaQuery.sizeOf(context).width * .08 - 18).clamp(6.0, 22.0),
  );

  static double slotWidth(BuildContext context) =>
      (MediaQuery.sizeOf(context).width - 2 * inset(context) - 198).clamp(
        48.0,
        176.0,
      );

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: Etching(top: top, paperAbove: paperAbove),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: inset(context), vertical: 9)
          .copyWith(
            left: top ? MediaQuery.paddingOf(context).left : null,
            bottom: 9 + (top ? Etching.paperEdge : 0),
          ),
      child: SizedBox(height: top ? 52 : 66, child: child),
    ),
  );
}

class Etching extends CustomPainter {
  const Etching({this.top = false, this.paperAbove = false});
  // Space outside the lower rule, including the uneven edge of the paper.
  static const paperEdge = 15.0;
  final bool top, paperAbove;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, 1);
    final h = size.height;
    if (top) {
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
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = paper;
    final upperRule = Path()
      ..moveTo(0, 6)
      ..quadraticBezierTo(85, 1, 185, 6)
      ..quadraticBezierTo(285, 11, 400, 4);
    if (paperAbove) {
      canvas.drawPath(
        upperRule
          ..lineTo(400, 0)
          ..lineTo(0, 0)
          ..close(),
        Paint()..color = paper,
      );
    } else {
      canvas.drawPath(upperRule, ink);
    }
    final y = h - 5 - (top ? paperEdge : 0);
    canvas.drawPath(
      Path()
        ..moveTo(0, y)
        ..cubicTo(
          100,
          y + (top ? -10 : 8),
          230,
          y + (top ? 9 : -6),
          400,
          y - 3,
        ),
      ink,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(Etching old) =>
      old.top != top || old.paperAbove != paperAbove;
}

class _Eraser extends CustomPainter {
  const _Eraser(this.enabled);
  final bool enabled;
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
        ..color = basalt.withValues(alpha: enabled ? 1 : .36)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Eraser old) => enabled != old.enabled;
}
