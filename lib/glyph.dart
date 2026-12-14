import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'drawing_pad.dart';
import 'recognizer.dart';
import 'shaft.dart';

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
    if (layer == 2 ||
        (layer == null && (parts == null || parts!.reach != null))) {
      line.color = ink ?? basalt;
      canvas.drawPath(
        strokePath(switch (spell) {
          Spell.ahead => GlyphStroke.ahead,
          _ => GlyphStroke.nearby,
        }),
        line,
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
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    );

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label,
    this.icon,
    this.onTap, {
    super.key,
    this.primary = false,
    this.onPaper = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary, onPaper;
  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: label,
    style: IconButton.styleFrom(
      foregroundColor: primary || onPaper ? basalt : paper,
      disabledForegroundColor: onPaper ? basalt.withValues(alpha: .36) : null,
      minimumSize: const Size.square(48),
      backgroundColor: primary ? amber : null,
    ),
    icon: Icon(icon, size: primary ? 27 : 24),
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
    required this.index,
    required this.count,
    required this.restarting,
    required this.close,
  });
  final Inscription original;
  final int index, count;
  final bool restarting;
  final ValueChanged<Inscription?> close;

  @override
  State<Editor> createState() => _EditorState();
}

enum _Menu { strokes, actions, sources, targets, reaches }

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
    String? hint,
    String? detail,
  }) {
    final screen = MediaQuery.sizeOf(context);
    final body = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: (screen.height * .064).clamp(48, 56),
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
          if (more)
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
      tap: () => setState(() => menu = source ? _Menu.sources : _Menu.targets),
    );
  }

  Widget get strokes {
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
              HeatAction.take => 'Draw heat from the target into Pip',
              HeatAction.transfer =>
                'Move heat from the chosen source to the target',
            },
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
            detail: reach == Spell.ahead
                ? 'Next barrier · 1½ cells'
                : 'Visible cells · 3 × 3',
            selected: draft.reach == reach,
            tap: () => change((
              action: draft.action,
              source: draft.source,
              target: draft.target,
              reach: reach == draft.reach ? null : reach,
            )),
          ),
      ],
      _Menu.strokes => [
        row(
          draft.action?.label ?? 'Action',
          draft.action == null
              ? const Icon(Icons.bolt_outlined, size: 30, color: basalt)
              : actionIcon(draft.action!),
          more: true,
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
      padding: const EdgeInsets.symmetric(vertical: 17),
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
                  Expanded(flex: 4, child: FittedBox(child: preview(150))),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 6,
                    child: SingleChildScrollView(
                      key: ValueKey(menu),
                      child: strokes,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );

  bool get canErase => drawing ? lines.isNotEmpty : draft != emptySlot;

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
          ActionButton(
            'Undo',
            Icons.undo_rounded,
            canUndo ? undo : null,
            onPaper: true,
          ),
          if (choosing)
            ActionButton(
              'Back to strokes',
              Icons.arrow_back_rounded,
              () => setState(() => menu = _Menu.strokes),
              onPaper: true,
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
      (screen.height * .36).clamp(180.0, 312.0),
    );
    return ClipPath(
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
                    // Measure from the middle of the uneven paper edge down
                    // to the toolbar, with equal space on either side.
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ActionButton(
                    'Cancel changes',
                    Icons.close,
                    () => widget.close(null),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 52.0 * widget.index),
                      Semantics(
                        button: true,
                        label: 'Close glyph editor',
                        child: InkWell(
                          onTap: () => widget.close(null),
                          child: SizedBox(
                            width: widget.count == 1
                                ? ControlBand.slotWidth(context)
                                : 52,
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
                      SizedBox(width: 52.0 * (widget.count - widget.index - 1)),
                    ],
                  ),
                  ActionButton(
                    widget.restarting && !unchanged
                        ? 'Apply and restart'
                        : 'Confirm spell',
                    Icons.check_rounded,
                    canConfirm ? confirm : null,
                    primary: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
      padding: EdgeInsets.symmetric(
        horizontal: inset(context),
        vertical: 9,
      ).copyWith(bottom: 9 + (top ? Etching.paperEdge : 0)),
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
