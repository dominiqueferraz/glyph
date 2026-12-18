part of 'chamber.dart';

class _CircuitPainter extends CustomPainter {
  _CircuitPainter(this.view, this.circuit, this.selected);
  final (int, int)? selected;
  final ChamberView view;
  final Circuit circuit;
  static const copper = Color(0xffdf7838);
  static const edge = Color(0xff542c20);
  static const plate = Color(0xff393032);
  static const live = Color(0xff64ffee);

  @override
  void paint(Canvas canvas, Size size) {
    final d = view.cell;
    Offset at((int, int) cell) => view.position(cell.$1 + .5, cell.$2 + .5);
    final paint = Paint()..strokeCap = StrokeCap.round;
    void line(Offset a, Offset b, Color color, double w) => canvas.drawLine(
      a,
      b,
      paint
        ..color = color
        ..strokeWidth = d * w,
    );
    void dot(Offset p, Color color, double r) =>
        canvas.drawCircle(p, d * r, paint..color = color);
    void box(Offset p, double w, double h, Color color, [double r = .08]) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: p, width: w * d, height: h * d),
            Radius.circular(d * r),
          ),
          paint..color = color,
        );
    final contacts = circuit.contacts;
    final route = contacts.route;
    Offset centre((int, int) node) {
      final piece = contacts.moving[node];
      return piece == null
          ? at(node)
          : view.position(piece.left + .5, piece.top + .5);
    }

    for (final entry in circuit.fixed.entries) {
      if (entry.value != SparkMaterial.mica) continue;
      final p = at(entry.key);
      box(p, .98, .98, const Color(0xff483b52));
      box(p, .87, .87, const Color(0xffb2a1be));
      box(p, .77, .77, const Color(0xff746480));
      for (final i in [-1, 0, 1]) {
        final middle = p.translate(i * d * .11, i * d * .11);
        line(
          middle.translate(-d * .14, d * .14),
          middle.translate(d * .14, -d * .14),
          const Color(0xffead9ed),
          .065,
        );
      }
    }
    for (final entry in circuit.parts.entries) {
      if (entry.value != SparkMaterial.sled) continue;
      final b = entry.key;
      final p = view.position(b.left + .5, b.top + .5);
      box(p, .98, .98, basalt);
      box(p, .89, .86, const Color(0xffcbadda));
      box(p, .78, .71, const Color(0xff695377));
      for (final x in [-1, 0, 1]) {
        line(
          p.translate(d * (x * .18 - .09), .15 * d),
          p.translate(d * (x * .18 + .09), -.15 * d),
          const Color(0xffebd4f3),
          .072,
        );
      }
      for (final side in [-1, 1]) {
        line(
          p.translate(-d * .3, side * d * .43),
          p.translate(d * .3, side * d * .43),
          silver,
          .075,
        );
      }
    }
    for (final entry in circuit.coils.entries) {
      final coil = at(entry.key);
      final gate = entry.value;
      final p = view.position(gate.left + .5, gate.top + .5);
      final color = gate.solid ? silver : live;
      final end = gate.solid
          ? p
          : p.translate((coil.dx - p.dx).sign * d * .42, 0);
      line(coil, end, basalt, .14);
      line(coil, end, color, .045);
      if (gate.solid) {
        box(p, 1, .88, basalt);
        for (var i = -1; i <= 1; i++) {
          final bar = p.translate(0, d * .25 * i);
          box(bar, .95, .22, const Color(0xff837a7a), .03);
          box(bar.translate(0, -.065 * d), .92, .05, silver);
          for (final side in [-1, 1]) {
            dot(bar.translate(side * d * .38, 0), basalt, .038);
          }
        }
        box(p, .38, .52, plate);
        for (final side in [-1, 1]) {
          line(
            p.translate(side * .10 * d, .03 * d),
            p.translate(0, -.09 * d),
            sparkGold,
            .055,
          );
        }
      } else {
        for (final side in [-1, 1]) {
          box(p.translate(side * d * .45, 0), .13, .82, teal);
        }
      }
    }
    for (final node in circuit.rails) {
      final p = at(node);
      box(p, .98, .98, edge, .12);
      box(p, .91, .91, plate, .1);
      for (final side in [-1, 1]) {
        dot(p.translate(.33 * d * side, .33 * d * side), copper, .032);
      }
    }
    // Show both the permanent rails and the actual contact on this frame.
    for (final (x, y) in {...circuit.rails, ...contacts.moving.keys}) {
      final node = (x, y);
      for (final next in [(x + 1, y), (x, y + 1)]) {
        if (!contacts.touches(node, next) ||
            circuit.fixed[next] == SparkMaterial.steel) {
          continue;
        }
        final a = centre(node), b = centre(next);
        line(a, b, edge, .27);
        line(a, b, copper, .18);
        line(
          a,
          b,
          route.contains(node) && route.contains(next)
              ? sparkGold
              : const Color(0xffffbd85),
          .052,
        );
      }
    }
    // Steel carries charge through the panel itself. Show the actual
    // route across it without drawing permanent copper over every seam.
    for (var i = 1; i < route.length; i++) {
      final prev = route[i - 1], next = route[i];
      if (circuit.fixed[prev] != SparkMaterial.steel &&
          circuit.fixed[next] != SparkMaterial.steel) {
        continue;
      }
      line(centre(prev), centre(next), basalt, .145);
      line(centre(prev), centre(next), sparkGold, .075);
    }
    for (final node in circuit.rails) {
      final p = at(node);
      if (node == circuit.capacitor) {
        box(p, .63, .80, copper);
        box(p, .51, .69, basalt);
        for (var i = -1; i <= 1; i++) {
          box(
            p.translate(0, i * d * .20),
            .38,
            .145,
            circuit.stored ? live : const Color(0xff736361),
            .025,
          );
        }
      } else if (circuit.coils.containsKey(node)) {
        box(p, .7, .71, basalt);
        for (var i = -2; i <= 2; i++) {
          final turn = p.translate(0, d * .125 * i);
          box(turn, .62, .102, circuit.coils[node]!.solid ? copper : live);
          box(turn.translate(-.08 * d, -.018 * d), .21, .04, paper);
        }
      } else {
        dot(p, edge, .155);
        dot(p, copper, .119);
        dot(p, route.contains(node) ? sparkGold : paper, .05);
      }
    }
    for (final reed in circuit.reeds) {
      _paintReed(
        canvas,
        at(reed.rest),
        d,
        reed,
        route.contains(reed.rest) || route.contains(reed.bent),
      );
    }
    for (final node in contacts.moving.keys) {
      _paintJumper(
        canvas,
        centre(node),
        d,
        route.contains(node),
        contacts.moving[node]!.mass > 1,
      );
    }
    if (selected case final cell?) {
      final stroke = Paint()..style = PaintingStyle.stroke;
      for (final node in {...contacts.component(cell), cell}) {
        final active = node == cell;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: centre(node),
              width: d * .93,
              height: d * .93,
            ),
            Radius.circular(d * .1),
          ),
          stroke
            ..color = active ? sparkGold : live
            ..strokeWidth = d * (active ? .075 : .032),
        );
      }
    }
    if (circuit.pulse.isNotEmpty) {
      final pulse = circuit.pulse;
      final p = Offset.lerp(
        centre(pulse.first),
        centre(pulse[1]),
        (circuit.run.step % HeatEngine.beat) / HeatEngine.beat,
      )!;
      canvas.drawCircle(
        p,
        d * .29,
        Paint()
          ..color = live
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, d * .14),
      );
      dot(p, teal, .21);
      dot(p, live, .165);
      dot(p, Colors.white, .095);
    }
  }

  void _paintReed(
    Canvas canvas,
    Offset base,
    double d,
    Reed reed,
    bool onRoute,
  ) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale((reed.bent.$1 - reed.rest.$1) * d / 100, d / 100);
    final paint = Paint()..strokeCap = StrokeCap.round;
    void rect(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double radius = 5,
    ]) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        Radius.circular(radius),
      ),
      paint..color = color,
    );
    void line(double x, double y, double u, double v, Color color, double w) =>
        canvas.drawLine(
          Offset(x, y),
          Offset(u, v),
          paint
            ..color = color
            ..strokeWidth = w,
        );
    const jade = Color(0xff23555a),
        mint = Color(0xffa3efd2),
        dark = Color(0xff10282f);
    final step = circuit.run.step;
    final bend = reed.gust.bend(step);
    final blowing = reed.gust.blowing(circuit.windPhase);
    final t = step / HeatEngine.beat;
    for (final x in [0.0, 100.0]) {
      rect(x, 0, 99, 99, dark, 10);
      rect(x, 0, 92, 92, jade, 8);
      rect(x, 0, 85, 83, dark, 7);
      for (final side in [-1, 1]) {
        rect(x, side * 44, 36, 11, edge);
        rect(x, side * 44, 30, 7, copper);
      }
    }
    // Bellows, hood and drifting seeds share the reed's clock.
    rect(-38, 0, 17, 63, reed.gust.sheltered ? silver : jade);
    for (final y in [-17.0, 0.0, 17.0]) {
      rect(-38, y, 11, 8, blowing ? mint : dark);
    }
    if (reed.gust.sheltered) {
      rect(-24, 0, 9, 80, const Color(0xffd8bada));
      for (final y in [-35.0, 35.0]) {
        rect(-17, y, 20, 10, silver);
      }
    } else {
      for (var i = 0; i < 3; i++) {
        final p = (t * .62 + i * .37) % 1;
        final x = blowing ? -25 + 157 * p : 48.0;
        final y = (i - 1) * 17.0 + math.sin(p * math.pi * 2) * 3;
        line(x, y, x + (blowing ? 15 : 6), y, blowing ? mint : jade, 4);
        if (blowing) rect(x + 16, y, 7, 5, paper);
      }
    }
    final x = 100 * bend;
    final stem = Path()
      ..moveTo(0, 36)
      ..cubicTo(2, 9, x * .68, 19, x, -14);
    for (final (width, color) in [(13.0, dark), (8.0, mint)]) {
      canvas.drawPath(
        stem,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color,
      );
    }
    paint.style = PaintingStyle.fill;
    line(x * .52, 23, x * .52 + 19, 8, mint, 6);
    rect(0, 36, 24, 9, jade);
    rect(x, 0, 27, 82, edge);
    rect(x, 0, 18, 80, copper);
    rect(x, 0, 6, 75, onRoute ? sparkGold : paper);
    for (final side in [-1, 1]) {
      rect(x, side * 34, 34, 10, onRoute ? sparkGold : const Color(0xffffb77c));
    }
    rect(x, 0, 29, 23, edge);
    rect(x, 0, 20, 14, onRoute ? live : copper);
    canvas.restore();
  }

  void _paintJumper(
    Canvas canvas,
    Offset centre,
    double cell,
    bool connected,
    bool heavy,
  ) {
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.scale(cell / 100);
    final paint = Paint();
    void plate(double x, double y, double w, double h, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          const Radius.circular(2),
        ),
        paint..color = color,
      );
    }

    const graphite = Color(0xff0b1319);
    const gold = Color(0xffffbd62);

    // The gold shoes meet the tracks at cell boundaries. The angled
    // copper trace stays upright as the whole jumper slides.
    for (final side in [-1.0, 1.0]) {
      plate(0, 40 * side, 40, 20, edge);
      plate(0, 41 * side, 34, 16, connected ? sparkGold : copper);
      plate(0, 46 * side, 34, 5, connected ? paper : gold);
    }
    final housing = Path()
      ..moveTo(-35, -24)
      ..lineTo(-25, -35)
      ..lineTo(25, -35)
      ..lineTo(35, -25)
      ..lineTo(35, 25)
      ..lineTo(25, 35)
      ..lineTo(-25, 35)
      ..lineTo(-35, 25)
      ..close();
    canvas.drawPath(
      housing,
      Paint()
        ..color = graphite
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );
    canvas.drawPath(
      housing,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff2b857c), Color(0xff12564f), Color(0xff103434)],
        ).createShader(housing.getBounds()),
    );
    canvas.drawPath(
      housing,
      Paint()
        ..color = const Color(0xff75b7ab)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (final side in [-1.0, 1.0]) {
      if (heavy) {
        plate(39 * side, 0, 17, 54, graphite);
        plate(39 * side, 0, 12, 49, const Color(0xff8695a1));
        plate(39 * side, -20, 12, 5, silver);
      }
      for (final y in [-12.0, 0.0, 12.0]) {
        plate(side * (heavy ? 39 : 29), y, heavy ? 12 : 6, 5, graphite);
      }
    }
    final trace = Path()
      ..moveTo(0, -37)
      ..lineTo(0, -24)
      ..lineTo(11, -13)
      ..lineTo(11, -11)
      ..lineTo(-11, 11)
      ..lineTo(-11, 13)
      ..lineTo(0, 24)
      ..lineTo(0, 37);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      trace,
      stroke
        ..color = edge
        ..strokeWidth = 17,
    );
    canvas.drawPath(
      trace,
      stroke
        ..color = connected ? sparkGold : copper
        ..strokeWidth = 12,
    );
    canvas.drawPath(
      trace,
      stroke
        ..color = connected ? paper : gold
        ..strokeWidth = 4,
    );
    for (final side in [-1.0, 1.0]) {
      plate(0, side * 30, 21, 11, connected ? paper : gold);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CircuitPainter oldDelegate) => true;
}
