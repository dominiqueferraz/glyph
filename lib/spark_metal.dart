part of 'cavern.dart';

const sparkGold = Color(0xffffdb67);

/// One silhouette for the moving core and result screen.
class SparkPip extends StatelessWidget {
  const SparkPip({super.key, required this.size, this.charged = true});
  final double size;
  final bool charged;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _SparkIcon(charged)),
  );
}

class _SparkIcon extends CustomPainter {
  const _SparkIcon(this.charged);
  final bool charged;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    // The outlined crest spans y = 2.5 to 96.5 in the icon.
    canvas.translate(0, .5);
    final paint = Paint();
    const gold = Color(0xffffd21c);
    const pale = Color(0xfffff6b7);
    const ink = Color(0xff30202a);
    final crest = Path()
      ..moveTo(22, 59)
      ..lineTo(12, 39)
      ..lineTo(32, 48)
      ..lineTo(56, 5)
      ..lineTo(53, 30)
      ..lineTo(78, 18)
      ..lineTo(64, 48)
      ..lineTo(88, 39)
      ..lineTo(78, 61)
      ..cubicTo(85, 80, 69, 94, 50, 94)
      ..cubicTo(29, 94, 16, 80, 22, 59)
      ..close();
    canvas.drawPath(
      crest,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(crest, paint..color = const Color(0xffed9405));
    canvas.drawPath(
      Path()
        ..moveTo(25, 44)
        ..lineTo(35, 54)
        ..lineTo(55, 9)
        ..lineTo(48, 39)
        ..lineTo(74, 23)
        ..lineTo(60, 54)
        ..lineTo(80, 45)
        ..lineTo(73, 63)
        ..cubicTo(78, 78, 65, 89, 50, 89)
        ..cubicTo(32, 89, 21, 77, 27, 61)
        ..close(),
      paint..color = gold,
    );
    canvas.drawPath(
      Path()
        ..moveTo(30, 70)
        ..quadraticBezierTo(30, 60, 48, 51)
        ..lineTo(44, 60)
        ..lineTo(60, 51)
        ..lineTo(58, 58)
        ..cubicTo(80, 67, 68, 86, 50, 86)
        ..quadraticBezierTo(30, 86, 30, 70),
      paint..color = charged ? const Color(0xffffffff) : pale,
    );
    for (final x in [42.0, 58.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 70), width: 5, height: 8),
        paint..color = ink,
      );
    }
    if (charged) {
      for (final (x, y) in [(19.0, 21.0), (81.0, 12.5)]) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y - 10)
            ..lineTo(x + 2, y - 2)
            ..lineTo(x + 9, y)
            ..lineTo(x + 2, y + 2)
            ..lineTo(x, y + 10)
            ..lineTo(x - 2, y + 2)
            ..lineTo(x - 9, y)
            ..lineTo(x - 2, y - 2)
            ..close(),
          paint..color = pale,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SparkIcon oldDelegate) => charged != oldDelegate.charged;
}

/// Steel conducts along shared edges inside the grid. Outside
/// the playable bounds the backdrop has no cells or electrical contacts.
class MetalWalls extends CustomPainter {
  const MetalWalls(this.view, this.cave);
  final ChamberView view;
  final Cavern cave;
  List<String> get grid => cave.grid;

  @override
  void paint(Canvas canvas, Size size) {
    final d = view.cell;
    final paint = Paint();
    final field = Offset.zero & size;
    canvas.drawRect(field, paint..color = const Color(0xff13202a));
    // Cut the passages out of one sheet. Union removes the internal edges
    // before the bevel is drawn, including at a bend in the shaft.
    final origin = view.position(0, 0);
    final channel = Path();
    final corners = <(int, int)>{};
    void cut(int x, int y) {
      final cell = Rect.fromLTWH(origin.dx + x * d, origin.dy + y * d, d, d);
      channel.addRect(cell);
      canvas.drawRect(
        cell,
        paint
          ..color = const Color(0x12d6e3ed)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7,
      );
      for (final vertex in [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)]) {
        if (!corners.add(vertex)) corners.remove(vertex);
      }
    }

    for (final light in cave.lights) {
      final lamp = view.at(light.dx, light.dy);
      canvas.drawCircle(
        lamp,
        d * 2.8,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xfff7c569), Color(0xff644730), Color(0x0013202a)],
            stops: [0, .25, 1],
          ).createShader(Rect.fromCircle(center: lamp, radius: d * 2.8)),
      );
    }
    for (final entry in cave._lights.entries) {
      final lamp = view.at(entry.value.dx, entry.value.dy);
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(lamp, d * .225, paint..color = sparkGold);
      canvas.drawCircle(lamp, d * .155, paint..color = const Color(0xfffffaec));
      cut(entry.key, -2);
      cut(entry.key, -1);
    }
    for (final (y, row) in grid.indexed) {
      for (var x = 0; x < row.length; x++) {
        if ('.PJVG'.contains(row[x])) cut(x, y);
      }
    }
    final opening = Path.combine(PathOperation.union, channel, Path());
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(field)
        ..addPath(opening, Offset.zero),
    );
    // Light the entire sheet in chamber coordinates, including the margins.
    canvas.drawRect(
      field,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff344553),
            Color(0xff516676),
            Color(0xff405362),
            Color(0xff344653),
          ],
          stops: [0, .4, .72, 1],
        ).createShader(field),
    );
    _weather(canvas, size);

    // A recessed lip catches the light on the lower and right edges.
    paint
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    void lip(double width, Color color, [double shift = 0]) {
      canvas.drawPath(
        opening.shift(Offset(shift, shift) * d),
        paint
          ..strokeWidth = width * d
          ..color = color,
      );
    }

    lip(.22, const Color(0xff25313c));
    lip(.155, const Color(0xff687e8d));
    lip(.115, const Color(0xff9db0b9), .018);
    lip(.10, const Color(0xff25313c), -.014);

    paint.style = PaintingStyle.fill;
    // Only exposed corners need a fastener.
    for (final (x, y) in corners) {
      final vertex = origin + Offset(x.toDouble(), y.toDouble()) * d;
      for (final (dx, dy) in const [(-1, -1), (1, -1), (-1, 1), (1, 1)]) {
        final offset = Offset(dx.toDouble(), dy.toDouble()) * (d * .19);
        if (opening.contains(vertex + offset) ||
            !opening.contains(vertex - offset)) {
          continue;
        }
        final cx = x + (dx < 0 ? -1 : 0), cy = y + (dy < 0 ? -1 : 0);
        if (cy >= 0 &&
            cy < grid.length &&
            cx >= 0 &&
            cx < grid.first.length &&
            grid[cy][cx] != '#') {
          continue;
        }
        final p = vertex + offset;
        canvas.drawCircle(
          p.translate(0, d * .018),
          d * .072,
          paint..color = const Color(0xff869ca8),
        );
        canvas.drawCircle(p, d * .072, paint..color = const Color(0xff222d38));
        canvas.drawCircle(p, d * .044, paint..color = const Color(0xff889fae));
        canvas.drawCircle(
          p.translate(-d * .012, -d * .012),
          d * .018,
          paint..color = const Color(0xffdbe3de),
        );
      }
    }
    canvas.restore();
  }

  // A few flat chips and paired scuffs echo the cut corners on the jumpers.
  // Place them across the whole sheet so they never outline the level grid.
  void _weather(Canvas canvas, Size size) {
    final random = math.Random(17).nextDouble;
    final d = view.cell;
    final area = size.width * size.height / (d * d);
    final paint = Paint();
    void chip(double x, double y, double w, double h, Color ink) {
      final cut = math.min(w, h) * .36;
      final mark = Path()
        ..moveTo(x + cut, y)
        ..lineTo(x + w, y)
        ..lineTo(x + w, y + h - cut)
        ..lineTo(x + w - cut, y + h)
        ..lineTo(x, y + h)
        ..lineTo(x, y + cut)
        ..close();
      canvas.drawPath(
        mark.shift(const Offset(0, 1.5)),
        paint..color = const Color(0x7296acb9),
      );
      canvas.drawPath(mark, paint..color = ink);
    }

    for (var i = 0; i < area * .31; i++) {
      canvas.save();
      canvas.translate(size.width * random(), size.height * random());
      canvas.scale(d / 100);
      final ink = i % 5 == 0
          ? const Color(0xff805b49)
          : const Color(0xff314351);
      if (i % 3 == 0) {
        canvas.rotate(random() < .5 ? -.65 : .52);
        final length = 18 + 20 * random();
        chip(0, 0, length, 3, ink);
        chip(5, 7, length * .5, 2.5, ink);
      } else {
        final width = 7 + random() * 10;
        chip(0, 0, width, 5 + random() * 4, ink);
        if (i.isEven) chip(width - 3, 11, 6, 4, ink);
        if (i % 4 != 1) chip(-6, 8, 4, 3.5, ink);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(MetalWalls oldDelegate) =>
      oldDelegate.grid != grid ||
      oldDelegate.view.scale != view.scale ||
      oldDelegate.view.position(0, 0) != view.position(0, 0);
}
