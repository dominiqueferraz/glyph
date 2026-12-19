import 'package:flutter/widgets.dart';

import 'cavern.dart';
import 'typography.dart';

/// A single prompt attached to the current gesture or control. Its tail
/// extends into the gap between the bubble and the target.
class TutorialBubble extends StatelessWidget {
  const TutorialBubble(
    this.label, {
    super.key,
    this.example,
    this.detail,
    this.direction = AxisDirection.down,
    this.endInset,
  });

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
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
                        crossAxisAlignment: example == null
                            ? CrossAxisAlignment.center
                            : CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: GameText.action.copyWith(
                              color: detail == null ? paper : amber,
                            ),
                          ),
                          if (detail != null)
                            Text(
                              detail!,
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
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(15)));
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
        ..strokeWidth = 1.8,
    );
  }

  @override
  bool shouldRepaint(_BubbleShape old) =>
      direction != old.direction || endInset != old.endInset;
}
