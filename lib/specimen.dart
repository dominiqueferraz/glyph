part of 'cavern.dart';

const materialColors = {
  'C': Color(0xffbb7742),
  'S': Color(0xffdc9c4b),
  'A': Color(0xff568256),
  'N': Color(0xff636273),
  'T': Color(0xff543346),
  'Q': Color(0xff978675),
  'K': Color(0xffad542d),
  'Z': Color(0xff374450),
};

class Specimen extends CustomPainter {
  const Specimen(this.tile, {this.fill = 1, this.moisture = 0, this.heat = 0});
  final String tile;
  final double fill, moisture, heat;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 100, size.height / 100);
    final ink = Paint()
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final base = Color.lerp(materialColors[tile], amber, heat.clamp(0, 1))!;
    final light = Color.lerp(base, paper, .55)!;
    final dark = Color.lerp(base, basalt, .65)!;
    void line(
      double x,
      double y,
      double u,
      double v,
      Color color, [
      double w = 3,
    ]) {
      c.drawLine(
        Offset(x, y),
        Offset(u, v),
        ink
          ..color = color
          ..strokeWidth = w
          ..style = PaintingStyle.stroke,
      );
    }

    void dot(double x, double y, double r, Color color) {
      c.drawCircle(
        Offset(x, y),
        r,
        ink
          ..style = PaintingStyle.fill
          ..color = color,
      );
    }

    void shape(Path path) {
      c.drawPath(
        path,
        ink
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(
            const Offset(14, 0),
            const Offset(78, 98),
            [light, base, dark],
            const [0, .33, 1],
          ),
      );
      ink.shader = null;
      c.drawPath(
        path,
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = dark,
      );
    }

    final rng = WallDice(37);
    if (tile == 'A') {
      c.scale(1, fill);
      for (int i = 0; i < 7; i++) {
        final x = 5 + i * 13.0;
        final dx = (x - 48) * .18;
        shape(
          Path()
            ..moveTo(x, 0)
            ..lineTo(x + 15, 0)
            ..lineTo(x + 14 - dx, 88 + rng.range(0, 10))
            ..lineTo(x + 4 - dx, 88)
            ..close(),
        );
        line(x + 7, 4, x + 9 - dx, 80, light, 2);
      }
      for (final y in [11.0, 18.0, 46.0]) {
        line(7, y, 93, y, dark, 4);
      }
    } else if (tile == 'S') {
      final y = (1 - fill) * 100;
      shape(
        Path()
          ..moveTo(0, 100)
          ..lineTo(0, y + 9)
          ..quadraticBezierTo(43, y - 9, 100, y + 6)
          ..lineTo(100, 100)
          ..close(),
      );
      for (var i = 0; i < 48; i++) {
        dot(
          rng.range(5, 95),
          rng.range(y + 10, 98),
          rng.range(1, 3),
          i.isEven ? light : dark,
        );
      }
    } else if (tile == 'T') {
      shape(
        Path()
          ..moveTo(0, 3)
          ..quadraticBezierTo(50, 5 + heat * 40, 100, 3)
          ..lineTo(98, 85)
          ..quadraticBezierTo(70, 78, 55, 98)
          ..quadraticBezierTo(20, 78, 2, 90)
          ..close(),
      );
      for (var i = 0; i < 4; i++) {
        final y = 19 + i * 14.0;
        c.drawPath(
          Path()
            ..moveTo(6, y)
            ..quadraticBezierTo(45, y + 18, 90, y + 3),
          ink
            ..color = i.isOdd ? dark : light
            ..strokeWidth = 3,
        );
      }
    } else {
      shape(
        Path()
          ..moveTo(3, 17)
          ..lineTo(16, 3)
          ..lineTo(86, 2)
          ..lineTo(98, 13)
          ..lineTo(98, 85)
          ..lineTo(83, 98)
          ..lineTo(14, 97)
          ..lineTo(2, 84)
          ..close(),
      );
      switch (tile) {
        case 'N':
          line(12, 20, 28, 9, light, 5);
          line(28, 9, 81, 9, light, 5);
          line(63, 4, 50, 35, dark, 5);
          line(50, 35, 61, 49, dark);
          line(50, 35, 29, 41, dark);
          line(26, 87, 80, 87, dark, 5);
          for (var i = 0; i < 24; i++) {
            dot(
              rng.range(14, 86),
              rng.range(13, 85),
              rng.range(1, 3),
              i.isEven ? light : dark,
            );
          }
        case 'C':
          for (var i = 0; i < 42; i++) {
            dot(
              rng.range(9, 92),
              rng.range(10, 87),
              rng.range(1, 4),
              i.isEven ? dark : light,
            );
          }
          for (final y in [26.0, 68.0]) {
            line(5, y, 95, y, dark, 6);
            line(5, y - 3, 95, y - 3, light, 2);
          }
          line(5, 78, 95, 78, const Color(0xff8edbde), 4);
        case 'Q':
          for (var i = 0; i < 13; i++) {
            final x = 16 + (i % 4) * 21.5 + rng.range(-4, 4),
                y = 14 + (i ~/ 4) * 22.0 + rng.range(-3, 4);
            dot(x, y + 2, 8, light);
            dot(x, y, 7, i < 13 * moisture ? teal : dark);
          }
        case 'K':
          for (final x in [22.0, 50.0, 78.0]) {
            line(x, 3, x, 97, dark, 15);
            line(x, 3, x, 97, light, 9);
            line(x - 2, 4, x - 2, 96, paper, 2);
          }
          line(4, 50, 96, 50, base, 18);
          line(5, 44, 95, 44, light, 3);
        case 'Z':
          for (final x in [10.0, 28.0, 66.0]) {
            line(x, 74, x + 24, 28, light, 4);
          }
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(Specimen old) =>
      tile != old.tile ||
      heat != old.heat ||
      fill != old.fill ||
      moisture != old.moisture;
}

class CargoBead extends StatelessWidget {
  const CargoBead(this.load, {super.key});
  final Load load;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: basalt, width: 1),
        gradient: RadialGradient(
          center: const Alignment(-.35, -.45),
          radius: .8,
          colors: [
            paper,
            load.property == Property.liquid
                ? const Color(0xff238ca3)
                : materialColors['S']!,
          ],
        ),
      ),
    ),
  );
}
