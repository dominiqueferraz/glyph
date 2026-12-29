import 'package:material_ui/material_ui.dart';

import 'cavern.dart';
import 'typography.dart';

/// A single prompt attached to the current gesture or control. Its tail
/// extends into the gap between the bubble and the target.
class TutorialBubble extends StatelessWidget {
  const TutorialBubble(
    this.label, {
    super.key,
    this.detail,
    this.example,
    this.direction = AxisDirection.down,
    this.endInset,
  });

  static const _radius = Radius.circular(15);
  static const _stroke = 1.8;
  static const _padding = EdgeInsets.symmetric(horizontal: 13, vertical: 8);
  static final _labelStyle = GameText.action.copyWith(color: paper);

  // Long-press labels share the tutorial surface without a directional tail.
  static final tooltipTheme = TooltipThemeData(
    padding: _padding,
    textStyle: _labelStyle,
    textAlign: TextAlign.center,
    decoration: BoxDecoration(
      color: basalt,
      borderRadius: const BorderRadius.all(_radius),
      border: Border.all(color: amber, width: _stroke),
    ),
  );

  final String label;
  final String? detail;
  final Widget? example;
  final AxisDirection direction;
  final double? endInset;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Semantics(
      liveRegion: true,
      label: detail == null ? label : '$label. $detail',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, bounds) => FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: bounds.maxWidth),
            child: CustomPaint(
              painter: _BubbleShape(direction, endInset),
              child: Padding(
                padding: _padding,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (example != null) ...[
                      example!,
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: detail == null
                                ? _labelStyle
                                : GameText.action.copyWith(color: amber),
                          ),
                          if (detail != null)
                            Text(
                              detail!,
                              textAlign: TextAlign.center,
                              style: GameText.detail.copyWith(color: paper),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _BubbleShape extends CustomPainter {
  const _BubbleShape(this.direction, this.endInset);
  final AxisDirection direction;
  final double? endInset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, TutorialBubble._radius));
    final tip = switch (direction) {
      AxisDirection.left => rect.centerLeft,
      AxisDirection.right => rect.centerRight,
      AxisDirection.down => Offset(
        size.width - (endInset ?? size.width / 2),
        size.height,
      ),
      AxisDirection.up => rect.topCenter,
    };
    final normal = switch (direction) {
      AxisDirection.left => const Offset(-1, 0),
      AxisDirection.right => const Offset(1, 0),
      AxisDirection.down => const Offset(0, 1),
      AxisDirection.up => const Offset(0, -1),
    };
    final base = tip - normal * 2;
    final side = Offset(normal.dy, -normal.dx) * 9;
    final tail = Path()
      ..addPolygon([base - side, tip + normal * 10, base + side], true);
    final shape = Path.combine(PathOperation.union, body, tail);
    canvas.drawShadow(shape, const Color(0x70000000), 3, false);
    canvas.drawPath(shape, Paint()..color = basalt);
    canvas.drawPath(
      shape,
      Paint()
        ..color = amber
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = TutorialBubble._stroke,
    );
  }

  @override
  bool shouldRepaint(_BubbleShape old) =>
      direction != old.direction || endInset != old.endInset;
}
