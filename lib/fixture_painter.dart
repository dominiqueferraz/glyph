part of 'chamber.dart';

/// A short bolted shoe crosses the seam. A pickup needs a longer arm to
/// reach its ring, leaving the central arrow and the travel lane readable.
class _FixturePainter extends CustomPainter {
  _FixturePainter(this.run, this.view, this.mounts)
    : ice = {
        for (final b in run.bodies)
          if (b.solid && b.meltsToWater && run.attached(b))
            (b.column, b.row): b.frozenBed ? b.iceDepth : 1.0,
      };
  final Map<(int, int), (int, int)> mounts;
  final Map<(int, int), double> ice;
  final Attempt run;
  final ChamberView view;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint();
    const edge = Color(0xff201d29);
    final metal = switch (run.form) {
      NibForm.flame || NibForm.gale => const Color(0xffdbab6c),
      NibForm.spark => const Color(0xffc69878),
      NibForm.frost => const Color(0xff99c4da),
      NibForm.lodestone => const Color(0xffb1acc9),
    };
    for (final MapEntry(key: cell, value: support) in mounts.entries) {
      final (x, y) = cell;
      final dx = support.$1 - x, dy = support.$2 - y;
      // Frost's sheet is continuous. In every form the frozen edge
      // itself joins ice to rock, with no hardware on either face.
      if (ice.containsKey(cell)) {
        final (sx, sy) = support;
        final outside =
            sy < 0 ||
            sy >= run.grid.length ||
            sx < 0 ||
            sx >= run.grid.first.length;
        if (outside ||
            run.grid[sy][sx] == '#' ||
            (run.frost && ice.containsKey(support))) {
          continue;
        }
      }
      final centre = view.position(x + .5, y + .5);
      final ring = run.magnet?.pickups.containsKey(cell) ?? false;
      canvas.save();
      canvas.translate(centre.dx, centre.dy);
      final depth = ice[cell] ?? 1.0;
      if (dx != 0 && depth < 1) {
        canvas.translate(0, view.cell * (1 - depth) / 2);
      }
      canvas.rotate(math.atan2(dy, dx));
      canvas.scale(view.cell / 100);
      void plate(double x, double y, double w, double h, Color color) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            const Radius.circular(3),
          ),
          ink..color = color,
        );
      }

      if (ice.containsKey(cell)) {
        // Ice fuses across a face. Use a pale dovetail, never a metal
        // fastener floating in the water above a low shelf.
        if (dx != 0) canvas.scale(1, math.min(1.0, depth * 3));
        if (dy < 0) canvas.translate(-100 * (1 - depth), 0);
        final joint = Path()
          ..moveTo(40, -10)
          ..lineTo(50, -6)
          ..lineTo(59, -10)
          ..lineTo(59, 10)
          ..lineTo(50, 6)
          ..lineTo(40, 10)
          ..close();
        canvas.drawPath(joint, ink..color = const Color(0xaa538aa8));
        plate(43, -4, 13, 8, const Color(0xdddefaff));
        canvas.restore();
        continue;
      }
      if (ring) {
        plate(19, -8, 34, 16, edge);
        plate(22, -4, 27, 8, const Color(0xffffac67));
      }
      if (!run.form.usesStores) {
        // The plate overlaps both surfaces, including inset sprites.
        canvas.translate(50, 0);
        canvas.scale(1.35, .8);
        canvas.translate(-50, 0);
      }
      plate(40, -24, 20, 48, edge);
      plate(43, -20, 14, 40, metal);
      plate(44, -19, 3, 38, const Color(0xfffff3d7));
      for (final side in [-12.0, 12.0]) {
        canvas.drawCircle(Offset(51, side), 3.5, ink..color = edge);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FixturePainter old) =>
      old.mounts != mounts ||
      old.run != run ||
      old.view.origin != view.origin ||
      old.view.cell != view.cell;
}
