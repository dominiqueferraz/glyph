import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'shaft.dart';

const mint = Color(0xff82f5d4);
const _ink = Color(0xff153634);
const _ivory = Color(0xfffff6db);

class GaleNib extends StatelessWidget {
  const GaleNib({super.key, this.full = true});
  final bool full;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Wisp(full), size: const Size.square(52));
}

class _Wisp extends CustomPainter {
  const _Wisp(this.full);
  final bool full;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 100, s.height / 100);
    final shape = Path()
      ..moveTo(23, 50)
      ..cubicTo(1, 21, 39, -1, 54, 15)
      ..cubicTo(65, 27, 49, 39, 42, 27)
      ..cubicTo(36, 34, 44, 45, 60, 38)
      ..quadraticBezierTo(79, 30, 87, 13)
      ..quadraticBezierTo(94, 34, 76, 47)
      ..cubicTo(110, 99, 9, 115, 13, 60)
      ..lineTo(4, 46)
      ..close();
    c.drawPath(
      shape,
      Paint()
        ..color = _ink
        ..strokeWidth = 7
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    c.drawPath(shape, Paint()..color = full ? mint : const Color(0xff60bcae));
    c.drawOval(const Rect.fromLTWH(24, 50, 52, 37), Paint()..color = _ivory);
    for (final x in [40.0, 60.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, 68), width: 6, height: 11),
        Paint()..color = _ink,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Wisp old) => full != old.full;
}

class SeedFace extends CustomPainter {
  const SeedFace(this.waxed, this.wet);
  final bool waxed, wet;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 100, s.height / 100);
    final p = Paint();
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xff432b21);
    final hull = Path()
      ..moveTo(52, 18)
      ..cubicTo(81, 32, 99, 57, 80, 81)
      ..cubicTo(59, 108, 9, 90, 14, 58)
      ..quadraticBezierTo(17, 37, 52, 18)
      ..close();
    c.drawPath(
      hull,
      p
        ..color = wet
            ? const Color(0xff80503e)
            : waxed
            ? const Color(0xffffcf63)
            : const Color(0xffdc8542),
    );
    c.drawPath(hull, rim);
    c.drawPath(
      Path()
        ..moveTo(51, 23)
        ..quadraticBezierTo(34, 61, 55, 89),
      rim..strokeWidth = 3,
    );
    for (final side in [-1, 1]) {
      c.save();
      c.translate(50, 23);
      c.scale(side.toDouble(), 1);
      final leaf = Path()
        ..quadraticBezierTo(2, -20, 29, -18)
        ..quadraticBezierTo(22, 5, 0, 0);
      c.drawPath(leaf, p..color = const Color(0xffbada6a));
      c.drawPath(
        leaf,
        rim
          ..color = _ink
          ..strokeWidth = 4,
      );
      c.restore();
    }
    if (waxed) {
      c.drawPath(
        Path()
          ..moveTo(58, 38)
          ..quadraticBezierTo(77, 45, 73, 63),
        rim
          ..strokeWidth = 8
          ..color = _ivory
          ..strokeCap = StrokeCap.round,
      );
    } else {
      for (final d in [
        const Offset(31, 58),
        const Offset(36, 71),
        const Offset(63, 48),
      ]) {
        c.drawCircle(d, 3.5, p..color = const Color(0xff633729));
      }
    }
    if (wet) {
      c.drawPath(
        Path()
          ..moveTo(68, 48)
          ..cubicTo(59, 64, 50, 76, 68, 81)
          ..cubicTo(86, 77, 77, 65, 68, 48),
        p..color = const Color(0xff72dfff),
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(SeedFace old) => waxed != old.waxed || wet != old.wet;
}

class TankFace extends CustomPainter {
  TankFace(AirTank t) : vent = t.vent, fill = t.fill;
  final bool vent;
  final double fill;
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

    const brass = Color(0xffe8ad67);
    box(1, 1, 98, 98, 13, _ink);
    box(5, 5, 90, 90, 10, const Color(0xff477473));
    box(11, 30, 78, 58, 10, _ink);
    if (fill > 0) box(16, 83 - 48 * fill, 68, 48 * fill, 5, mint);
    for (final y in [47.0, 59.0, 71.0]) {
      box(16, y, 13, 3, 1, const Color(0xff477473));
    }
    if (vent) {
      for (final x in [30.0, 50.0, 70.0]) {
        c.drawPath(
          Path()
            ..moveTo(x - 7, 23)
            ..lineTo(x, 13)
            ..lineTo(x + 7, 23),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round
            ..color = fill > 0 ? mint : _ivory,
        );
      }
    } else {
      box(23, 11, 54, 13, 4, brass);
    }
    for (final x in [11.0, 89.0]) {
      c.drawCircle(Offset(x, 16), 3.5, p..color = brass);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(TankFace old) => old.fill != fill || old.vent != vent;
}

class JetTrails extends CustomPainter {
  JetTrails(this.wind, this.cell, this.origin, this.time, this.show);
  final Gale wind;
  final double cell, time;
  final Offset origin;
  final bool show;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.translate(origin.dx, origin.dy);
    c.scale(cell);
    final p = Paint()..strokeCap = StrokeCap.round;
    for (final t in wind.tanks.values.where((t) => t.blowing)) {
      final base = t.cell.$2.toDouble(), length = base - wind.top(t);
      if (length <= 0) continue;
      final x = t.cell.$1 + .5;
      c.drawRect(
        Rect.fromLTWH(x - .4, base - length, .8, length),
        p..color = mint.withValues(alpha: .14),
      );
      for (var i = 0; i < length * 5; i++) {
        final y = base - (time * 2 + i * .71) % length;
        final dx = x + .28 * math.sin(i * 7.3 + y * 1.6);
        c.drawLine(
          Offset(dx, y),
          Offset(dx, math.min(base, y + .15)),
          p
            ..color = mint
            ..strokeWidth = .045,
        );
      }
    }
    if (show) {
      for (final (a, b) in wind.transfers.values) {
        final from = Offset(a.$1 + .5, a.$2 + .5),
            to = Offset(b.$1 + .5, b.$2 + .5);
        c.drawLine(
          from,
          to,
          p
            ..color = mint
            ..strokeWidth = .05,
        );
        c.drawCircle(
          Offset.lerp(from, to, (time * 5) % 1)!,
          .09,
          p..color = _ivory,
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(JetTrails old) => true;
}
