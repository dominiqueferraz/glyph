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
    for (final (x, y) in {
      ...circuit.rails,
      ...circuit.pads.keys,
      ...contacts.moving.keys,
    }) {
      final node = (x, y);
      for (final next in [(x + 1, y), (x, y + 1)]) {
        if ((!contacts.touches(node, next) && !contacts.touches(next, node)) ||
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
      if (circuit.stores.contains(node)) {
        box(p, .63, .80, copper);
        box(p, .51, .69, basalt);
        for (var i = -1; i <= 1; i++) {
          box(
            p.translate(0, i * d * .20),
            .38,
            .145,
            circuit.charged.contains(node) ? live : const Color(0xff736361),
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
    // The blue fill measures water. The gold line is the minimum
    // level, and the white crystal marks salt even when the pad is open.
    for (final entry in circuit.pads.entries) {
      final pad = entry.value;
      final p = at(entry.key);
      Offset q(double x, double y) => p.translate(d * x, d * y);
      const rim = Color(0xff508e98), deep = Color(0xff112d41);
      box(p, .98, .98, basalt);
      box(p, .91, .91, pad.conducts ? sparkGold : rim);
      box(p, .82, .82, deep);
      final height = .76 * pad.waterUnits / Body.waterLatent;
      if (height > 0) {
        box(q(0, .38 - height / 2), .75, height, const Color(0xff197db2), .04);
        line(q(-.34, .38 - height), q(.34, .38 - height), live, .045);
      }
      if (pad.material == SparkMaterial.blend) {
        final surface = .38 - height;
        box(q(0, surface - .095), .75, .18, const Color(0xffe49836), .035);
        line(q(-.32, surface - .18), q(.32, surface - .18), sparkGold, .035);
      }
      if (pad.material == SparkMaterial.grate) {
        for (final i in [-1, 0, 1]) {
          line(q(i * .23, -.36), q(i * .23, .36), silver, .08);
        }
      } else {
        if (pad.exposed) {
          for (final side in [-1, 1]) {
            line(q(.34 * side, .19), q(.2 * side, .19), sparkGold, .045);
            box(q(.43 * side, 0), .09, .24, pad.conducts ? live : copper);
          }
        }
        if (pad.soluteUnits > 0) {
          final r = pad.saturation >= .25 ? .12 : .06;
          for (final side in [-1, 1]) {
            line(q(-r, .26), q(0, .26 + side * r), paper, .038);
            line(q(r, .26), q(0, .26 + side * r), paper, .038);
          }
        }
        if (pad.cylinder) {
          if (pad.stopUnits > 0) {
            for (var i = 0; i < 3; i++) {
              box(
                q((i - 1) * .18, .13),
                .16,
                .34 * pad.stopUnits / (3 * ReefPad.drip),
                paper,
                .02,
              );
            }
          }
        } else if (pad.material == SparkMaterial.blind) {
          for (final i in [-1, 0, 1]) {
            dot(q(i * .2, -.14), silver, .055);
          }
        } else if (pad.material == SparkMaterial.braid ||
            pad.material == SparkMaterial.fresh) {
          for (final side in [-1, 1]) {
            line(q(-.27, -.1 + side * .1), q(.27, -.1 - side * .1), paper, .05);
          }
        } else {
          final up =
              pad.wick ||
              circuit.pads[(entry.key.$1, entry.key.$2 - 1)]?.wick == true;
          final sign = up ? -1.0 : 1.0;
          line(q(0, -.13 - .14 * sign), q(0, -.13 + .14 * sign), paper, .055);
          for (final side in [-1, 1]) {
            line(q(side * .13, -.13), q(0, -.13 + .14 * sign), paper, .055);
          }
        }
      }
    }
    for (final MapEntry(key: node, value: m) in circuit.fixed.entries) {
      final p = at(node);
      Offset q(double x, double y) => p.translate(d * x, d * y);
      switch (m) {
        case SparkMaterial.east || SparkMaterial.west:
          box(p, .73, .63, basalt);
          final sign = m == SparkMaterial.east ? 1.0 : -1.0;
          for (final x in [-.19, .08]) {
            for (final side in [-1, 1]) {
              line(
                q(x * sign, side * .17),
                q((x + .16) * sign, 0),
                sparkGold,
                .075,
              );
            }
          }
        case SparkMaterial.high:
          box(p, .86, .84, const Color(0xff112d41));
          for (final side in [-1, 1]) {
            line(q(side * .36, -.38), q(side * .36, .48), silver, .05);
          }
        case SparkMaterial.pane:
          box(p, .98, .98, basalt);
          line(q(-.44, 0), q(.44, 0), copper, .16);
          box(p, .94, .94, const Color(0x885acaff));
          box(p, .84, .84, const Color(0x993e749d));
          for (final i in [-1, 1]) {
            line(
              q(-.26 + i * .09, .21),
              q(.18 + i * .09, -.23),
              const Color(0xbbffffff),
              .045,
            );
          }
        case SparkMaterial.pitchFilm || SparkMaterial.waterFilm:
          final water = m == SparkMaterial.waterFilm;
          box(
            q(0, -.35),
            .96,
            .25,
            water ? const Color(0xff237fb2) : const Color(0xff180f23),
          );
          for (final i in [-1, 0, 1]) {
            box(
              q(i * .27, -.33),
              water ? .17 : .08,
              water ? .045 : .14,
              water ? live : Color(0xffb593c4),
            );
          }
        case SparkMaterial.petrol:
          final h = circuit.desert!.trays[node]! * .072;
          box(p, .8, .7, basalt);
          if (h > 0) box(q(0, .3 - h / 2), .71, h, const Color(0xffc78a38));
          line(q(-.33, .15), q(.33, .15), paper, .035);
          for (final i in [-1, 0, 1]) {
            dot(q(i * .18, -.25 + i * .04), h > 0 ? paper : live, .045);
          }
        case SparkMaterial.strip:
          final n = circuit.desert!.expansion[node]!;
          box(p, .87, .87, basalt);
          for (final side in [-1, 1]) {
            final w = .19 + n * .1;
            box(
              q(side * (.48 - w / 2), 0),
              w,
              .22,
              n == 0 ? silver : sparkGold,
            );
          }
        case SparkMaterial.filament:
          box(p, .84, .74, basalt);
          for (var i = 0; i < 6; i++) {
            line(
              q(-.36 + i * .12, i.isEven ? -.15 : .15),
              q(-.24 + i * .12, i.isEven ? .15 : -.15),
              sparkGold,
              .06,
            );
          }
        case SparkMaterial.solder:
          box(q(0, -.35), .79, .24, silver);
          dot(q(0, -.32), copper, .09);
        default:
          break;
      }
    }
    for (final entry in circuit.pads.entries) {
      final pad = entry.value;
      if (!pad.cylinder) continue;
      final (x, y) = entry.key;
      final upper = circuit.fixed[(x, y - 1)] == SparkMaterial.high;
      final p = at((x, upper && pad.raised ? y - 1 : y));
      final colour = pad.raised && !upper ? silver : sparkGold;
      box(p, .92, .33, edge);
      box(p, .9, .22, colour);
      dot(p, basalt, .23);
      dot(p, colour, .18);
      dot(
        p,
        pad.material == SparkMaterial.flooded
            ? const Color(0xff1677b0)
            : basalt,
        .10,
      );
      if (pad.material == SparkMaterial.flooded) {
        line(p.translate(0, -.28 * d), p, live, .055);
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
    for (final MapEntry(key: b, value: m) in circuit.parts.entries) {
      if (!m.slider || m == SparkMaterial.sled || !b.inPlace) continue;
      final node = (b.column, b.row);
      final p = view.position(b.left + .5, b.top + .5);
      final broken = circuit.desert?.cracked.contains(b) == true;
      if (contacts.moving[node] == b) {
        _paintJumper(canvas, p, d, route.contains(node), b.mass > 1);
      } else {
        box(p, .94, .94, basalt);
        box(p, .8, .84, plate);
      }
      if (m == SparkMaterial.hollow) {
        dot(p, silver, .24);
        dot(p, basalt, .16);
      }
      if (m == SparkMaterial.ceramic || m == SparkMaterial.sleeve) {
        for (final side in [-1, 1]) {
          box(
            p.translate(side * .27 * d, 0),
            .22,
            .78,
            const Color(0xffffe0b1),
          );
        }
        if (!broken && m == SparkMaterial.sleeve) {
          box(p, .55, .78, const Color(0xffffe0b1));
        }
        if (broken) {
          line(p.translate(-.35 * d, -.18 * d), p, basalt, .085);
          line(p, p.translate(.35 * d, .16 * d), basalt, .085);
        }
      }
      if (circuit.desert?.fused.contains(b) == true ||
          circuit.desert?.cooling.containsKey(b) == true) {
        box(
          p.translate(0, .48 * d),
          .84,
          .18,
          circuit.desert!.fused.contains(b) ? silver : sparkGold,
        );
      }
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
