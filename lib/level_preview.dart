part of 'level_book.dart';

/// Draw the starting layout directly from the grid, without running a room.
class _Miniature extends StatelessWidget {
  const _Miniature(this.level);
  // The outline and hatching are in room coordinates at every preview size.
  static final _caves = <Level, Cavern>{};
  static const sprites = {
    'P': 'png/wisp',
    'B': 'png/wood',
    'G': 'png/glass',
    'W': 'png/water',
    'L': 'png/lava',
    's': 'png/water',
    'I': 'png/ice',
    'H': 'states/png/iron-heated',
    'F': 'png/iron',
    'R': 'png/rope',
    'M': 'states/png/moss-dry',
    'D': 'png/moss',
  };
  final Level level;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final view = level.outlets.isNotEmpty
            ? ChamberView(box.biggest, level.grid)
            : ChamberView.preview(box.biggest, level.grid.first.length);
        final cave = _caves.putIfAbsent(level, () => Cavern.forLevel(level));
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _Landscape(cave, view)),
            for (final (y, row) in level.grid.indexed)
              for (var x = 0; x < row.length; x++)
                if (materialColors.containsKey(row[x]))
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: view.position(x + .5, y + .5),
                      width: view.cell,
                      height: view.cell,
                    ),
                    child: CustomPaint(
                      painter: Specimen.cell(
                        level.grid,
                        x,
                        y,
                        sandFill: level.sandFill,
                      ),
                    ),
                  )
                else if (sprites[row[x]] case final sprite?)
                  Positioned.fromRect(
                    rect: Rect.fromCenter(
                      center: view
                          .position(x + .5, y + .5)
                          .translate(0, row[x] == 's' ? view.cell / 3 : 0),
                      width: view.cell,
                      height: row[x] == 's' ? view.cell / 3 : view.cell,
                    ),
                    child: row[x] == 'R'
                        ? ropeCell(
                            level.grid,
                            x,
                            y,
                            Image.asset('concepts/sprites/$sprite.png'),
                          )
                        : Image.asset(
                            '${spriteRoot(row[x], x, y)}/$sprite.png',
                            fit: row[x] == 's' ? BoxFit.fill : BoxFit.contain,
                          ),
                  ),
            CustomPaint(painter: RockLips(cave, view)),
          ],
        );
      },
    );
  }
}

class _Landscape extends CustomPainter {
  const _Landscape(this.cave, this.view);
  final Cavern cave;
  final ChamberView view;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper);
    canvas.save();
    view.transform(canvas);
    if (cave.openings.isNotEmpty) {
      for (final light in cave.lights) {
        canvas.drawCircle(light, 42, Paint()..color = amber);
      }
      cave.paintRock(canvas);
      canvas.restore();
      return;
    }
    // Leave room for the hills above the chamber's mouth.
    final sun = cave.sunlight.translate(0, -172);
    canvas.drawCircle(sun, 89, Paint()..color = amber);
    for (final (dy, ink) in const [
      (0.0, Color(0xfff8ce96)),
      (110.0, Color(0xffd68b50)),
    ]) {
      final hills = Path()..moveTo(-1100, 300);
      for (var x = -1100.0; x < 2250; x += 230) {
        final distance = (x - sun.dx).abs();
        final rise = math.min(360.0, distance * .36);
        hills.lineTo(
          x,
          280 - rise + dy + 62 * math.sin(x / 155 + dy + cave.seed),
        );
      }
      hills.lineTo(2250, 300);
      canvas.drawPath(hills..close(), Paint()..color = ink);
    }
    for (final light in cave.lights) {
      if (light == cave.sunlight) continue;
      canvas.drawCircle(light, 42, Paint()..color = amber);
    }
    cave.paintRock(canvas);
    for (final (at, scale) in cave.plants) {
      grass(canvas, at, scale * 1.6);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Landscape old) =>
      old.cave != cave ||
      old.view.scale != view.scale ||
      old.view.origin != view.origin;
}
