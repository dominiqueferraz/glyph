import 'package:flutter/widgets.dart';

import 'shaft.dart';

const _iron = Color(0xff252336);
const _light = Color(0xffffefc4);
const _violet = Color(0xffd5a6ff);
const _cyan = Color(0xff70e7ff);
const _copper = Color(0xffffac67);

class LodestoneNib extends StatelessWidget {
  const LodestoneNib({super.key, this.full = true});
  final bool full;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(52),
    painter: MagneticFace('P', full ? 1 : 0),
  );
}

/// Pole marks and travel arrows survive greyscale and small board sizes.
class MagneticFace extends CustomPainter {
  const MagneticFace(this.tile, this.fill, {this.wet = false});
  final String tile;
  final double fill;
  final bool wet;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 100, s.height / 100);
    final p = Paint();
    void box(double x, double y, double w, double h, double r, Color color) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        p..color = color,
      );
    }

    void dot(double x, double y, double r, Color color) =>
        c.drawCircle(Offset(x, y), r, p..color = color);
    void arrow(double x, double y, bool up, Color color) {
      final d = up ? 1.0 : -1.0;
      c.drawPath(
        Path()
          ..moveTo(x - 15, y + 6 * d)
          ..lineTo(x, y - 8 * d)
          ..lineTo(x + 15, y + 6 * d),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 6
          ..color = color,
      );
    }

    final tint = ';5'.contains(tile)
        ? _cyan
        : '38'.contains(tile)
        ? _copper
        : _violet;
    if (tile == 'P') {
      final gem = Path()
        ..moveTo(50, 4)
        ..lineTo(93, 41)
        ..lineTo(84, 80)
        ..quadraticBezierTo(50, 109, 16, 80)
        ..lineTo(7, 41)
        ..close();
      c.drawPath(
        gem,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 8
          ..color = _iron,
      );
      c.drawPath(gem, p..color = fill > 0 ? _violet : const Color(0xff9584b7));
      box(19, 43, 62, 40, 19, _light);
      for (final x in [39.0, 61.0]) {
        box(x - 3, 56, 6, 14, 3, _iron);
      }
      arrow(50, 29, true, _iron);
    } else if (':;'.contains(tile)) {
      for (final y in [36.0, 64.0]) {
        for (final x in [1.0, 82.0]) {
          box(x, y - 10, 17, 21, 5, _iron);
          box(x + 3, y - 6, 11, 13, 3, _copper);
        }
      }
      dot(50, 50, 23, _iron);
      if (fill > 0) {
        dot(50, 50, 13, tint);
      } else {
        arrow(50, 50, tile == ':', tint);
      }
    } else {
      box(2, 2, 96, 96, 17, _iron);
      if ('ijo'.contains(tile)) {
        box(8, 8, 84, 84, 11, const Color(0xff918fa7));
        box(9, 10, 82, 66, 9, const Color(0xffd6d4e0));
        if (tile != 'o') {
          box(8, 10, 84, 17, 5, _copper);
          box(8, 73, 84, 17, 5, _violet);
        }
        dot(50, 50, 20, _iron);
        if (wet) {
          c.drawPath(
            Path()
              ..moveTo(50, 34)
              ..quadraticBezierTo(26, 65, 50, 65)
              ..quadraticBezierTo(74, 65, 50, 34),
            p..color = _cyan,
          );
        } else {
          dot(50, 50, 10, tile == 'o' ? _copper : _light);
        }
      } else {
        box(8, 8, 84, 84, 11, const Color(0xff4b425d));
        box(12, 12, 76, 76, 9, _iron);
        if ('27'.contains(tile)) {
          box(27, 23, 46, 49, 6, _light);
          box(39, 16, 22, 9, 3, _light);
          box(33, 29, 34, 37, 3, _iron);
          if (fill > 0) {
            box(
              36,
              64 - 31 * fill,
              28,
              31 * fill,
              2,
              tile == '7' ? _violet : _light,
            );
          }
          if (tile == '7') arrow(50, 47, true, _violet);
        } else {
          for (var i = 0; i < 4; i++) {
            box(16, 22 + i * 12, 68, 9, 4, fill > 0 ? _light : _copper);
          }
          dot(50, 44, 24, _iron);
          if (tile == '6') {
            arrow(36, 44, true, tint);
            arrow(64, 44, true, tint);
          } else if (tile == '8') {
            box(33, 40, 34, 8, 3, tint);
            box(46, 27, 8, 34, 3, tint);
          } else {
            arrow(50, 44, tile != '5', tile == '0' ? _light : tint);
          }
        }
        box(20, 77, 60, 6, 3, const Color(0xff625c76));
        if (fill > 0) box(20, 77, 60 * fill, 6, 3, tint);
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(MagneticFace old) =>
      tile != old.tile || fill != old.fill || wet != old.wet;
}

class FieldLines extends CustomPainter {
  const FieldLines(this.field, this.origin, this.cell);
  final Lodestone field;
  final Offset origin;
  final double cell;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.translate(origin.dx, origin.dy);
    c.scale(cell);
    c.clipRect(
      Rect.fromLTWH(
        0,
        0,
        field.grid.first.length.toDouble(),
        field.grid.length.toDouble(),
      ),
    );
    for (final coil in field.coils) {
      if (!coil.active) continue;
      final (x, y) = coil.cell;
      final kind = field.tile(coil.cell);
      final color = kind == '3'
          ? _copper
          : kind == '5'
          ? _cyan
          : _violet;
      final radius = kind == '6' ? 1.45 : .45;
      for (final sign in [-1, 1]) {
        final end = (y + .5 + sign * 4).clamp(.5, field.grid.length - .5);
        final area = Rect.fromLTRB(
          x + .5 - radius,
          y + .5,
          x + .5 + radius,
          end,
        );
        final rect = Rect.fromPoints(area.topLeft, area.bottomRight);
        c.drawRect(rect, Paint()..color = color.withValues(alpha: .12));
        for (final f in [.72, .96]) {
          c.drawOval(
            Rect.fromCenter(
              center: rect.center,
              width: 2 * radius * f,
              height: rect.height,
            ),
            Paint()
              ..color = color.withValues(alpha: .7)
              ..style = PaintingStyle.stroke
              ..strokeWidth = .035,
          );
        }
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(FieldLines old) => true;
}
