import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/widgets.dart'
    show Center, ColoredBox, RepaintBoundary, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/phase_painter.dart' show SeaSquare;
import 'package:glyph/shaft.dart';

import 'granite_ledge.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'block artwork has clear corners and only glass transmits light',
    (tester) async {
      for (final sprite in ['glass', 'wood', 'iron']) {
        await tester.pumpWidget(
          Center(
            child: RepaintBoundary(
              child: SizedBox.square(
                dimension: 64,
                child: fittedSprite(
                  sprite,
                  const ColoredBox(color: Color(0xffffffff)),
                ),
              ),
            ),
          ),
        );
        final layer = tester.renderObject<RenderRepaintBoundary>(
          find
              .ancestor(
                of: find.byType(ColoredBox),
                matching: find.byType(RepaintBoundary),
              )
              .first,
        );
        final data = await tester.runAsync(() async {
          final image = await layer.toImage();
          final bytes = await image.toByteData();
          image.dispose();
          return bytes;
        });
        int alpha(int x, int y) => data!.getUint8(4 * (y * 64 + x) + 3);
        for (final x in [0, 63]) {
          for (final y in [0, 63]) {
            expect(alpha(x, y), 0, reason: sprite);
          }
        }
        expect(
          alpha(32, 32),
          sprite == 'glass' ? inInclusiveRange(100, 200) : equals(255),
          reason: sprite,
        );
        expect(alpha(32, 0), alpha(32, 32), reason: sprite);
      }
    },
  );

  test('neighbouring sprites vary across rows and columns', () {
    for (final tile in ['B', 'G', 'L', 'W', 's', 'ash']) {
      for (var i = 0; i < 6; i++) {
        final root = spriteRoot(tile, i, 0);
        expect(spriteRoot(tile, i + 1, 0), isNot(root), reason: tile);
        expect(spriteRoot(tile, i, 1), isNot(root), reason: tile);
      }
    }
  });

  test('Every Gale shaft closes just beyond its exit light', () {
    for (final level in Level.values.where((level) => level.gale)) {
      final cave = Cavern.forLevel(level);
      for (final entry in cave.openings.entries) {
        final port = entry.key;
        final direction = Offset(port.dx.toDouble(), port.dy.toDouble());
        final across = Offset(-direction.dy, direction.dx);
        final light = entry.value;
        final reason = '${level.title} $port';
        for (final axis in [direction, across, -across]) {
          expect(
            cave.rock.contains(light + axis * (Cavern.lightRadius + 10)),
            isFalse,
            reason: reason,
          );
          expect(cave.rock.contains(light + axis * 90), isTrue, reason: reason);
        }
      }
    }
  });

  test(
    'Pumice and magnetite keep the passages and exit lights clear',
    () async {
      for (final level in Level.values) {
        expect(Cavern.forLevel(level).gale, level.form.usesStores);
      }
      for (final level in [
        Level.ballastReturn,
        Level.fullChorus,
        Level.duneDivide,
        Level.stormLadder,
        Level.theLastGale,
        Level.throughStone,
        Level.waxwing,
      ]) {
        final cave = Cavern.forLevel(level);
        for (final size in [const Size(320, 640), const Size(640, 360)]) {
          final view = ChamberView(size, level.grid);
          final recorder = PictureRecorder();
          CavernPainter(cave, view, null).paint(Canvas(recorder), size);
          final picture = recorder.endRecording();
          final image = await picture.toImage(
            size.width.toInt(),
            size.height.toInt(),
          );
          final pixels = (await image.toByteData())!;
          image.dispose();
          picture.dispose();
          Color at(Offset point) {
            final i =
                (point.dy.floor() * size.width.toInt() + point.dx.floor()) * 4;
            return Color.fromARGB(
              pixels.getUint8(i + 3),
              pixels.getUint8(i),
              pixels.getUint8(i + 1),
              pixels.getUint8(i + 2),
            );
          }

          final wall = at(const Offset(6, 6));
          expect(level.lodestone ? wall.b : wall.g, greaterThan(wall.r));
          final row = level.grid.indexWhere((line) => line.contains('P'));
          final column = level.grid[row].indexOf('P');
          expect(at(view.position(column + .5, row + .5)), paper);
          for (final lamp in cave.lights) {
            expect(at(view.at(lamp.dx, lamp.dy)), amber);
          }
        }
      }
    },
  );

  test(
    'steel reaches the chamber edges without extending the circuit',
    () async {
      const level = Level.breakBeforeMake;
      final cave = Cavern.forLevel(level);
      final circuit = Attempt(level).circuit!;
      for (final size in [const Size(320, 640), const Size(480, 360)]) {
        final view = ChamberView(size, level.grid);
        final lamp = view.at(cave.sunlight.dx, cave.sunlight.dy);
        final recorder = PictureRecorder();
        MetalWalls(view, cave).paint(Canvas(recorder), size);
        final picture = recorder.endRecording();
        final image = await picture.toImage(
          size.width.toInt(),
          size.height.toInt(),
        );
        final pixels = (await image.toByteData())!;
        image.dispose();
        picture.dispose();
        int brightness(Offset point) {
          final i =
              (point.dy.floor() * size.width.toInt() + point.dx.floor()) * 4;
          return pixels.getUint8(i) +
              pixels.getUint8(i + 1) +
              pixels.getUint8(i + 2);
        }

        final passage = brightness(view.position(4.5, 3.5));
        expect(brightness(lamp), greaterThan(600));
        // A run of steel shares one surface across both axes. An internal
        // cell edge should have neither a black groove nor a bright bevel.
        for (final (x, y) in [(2.0, 1.5), (1.5, 2.0)]) {
          final at = brightness(view.position(x, y));
          final beside = brightness(view.position(x + .15, y + .15));
          expect((at - beside).abs(), lessThan(55));
        }
        // The electrical grid ends here, but the metal must look continuous.
        final vertical = size.height > size.width;
        final across = vertical ? const Offset(0, 1) : const Offset(1, 0);
        for (final limit
            in vertical
                ? [
                    view.position(1.5, 0),
                    view.position(1.5, level.grid.length.toDouble()),
                  ]
                : [
                    view.position(0, 1.5),
                    view.position(level.grid.first.length.toDouble(), 1.5),
                  ]) {
          final jump = brightness(limit + across) - brightness(limit - across);
          expect(jump.abs(), lessThan(12), reason: 'Grid edge at $limit');
        }
        final origin = view.position(0, 0);
        for (final offset
            in size.height > size.width
                ? [const Offset(0, -1), const Offset(0, 1)]
                : [const Offset(-1, 0), const Offset(1, 0)]) {
          final edge =
              size.center(Offset.zero) +
              offset * (size.longestSide / 2 - view.cell / 2);
          final location = (edge - origin) / view.cell;
          final x = location.dx.floor(), y = location.dy.floor();
          expect(
            brightness(view.position(x + .5, y + .5)),
            greaterThan(passage),
          );
          expect(circuit.contacts.contains((x, y)), isFalse);
        }
      }
    },
  );

  test('both Spark shafts end in visible lights', () async {
    const size = Size(320, 640);
    for (final level in [
      Level.softStop,
      Level.emptyShell,
      Level.undertowReef,
    ]) {
      final cave = Cavern.forLevel(level);
      final view = ChamberView(size, level.grid);
      expect(cave.lights, hasLength(2));
      final recorder = PictureRecorder();
      MetalWalls(view, cave).paint(Canvas(recorder), size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        size.width.toInt(),
        size.height.toInt(),
      );
      final pixels = (await image.toByteData())!;
      for (final light in cave.lights) {
        final p = view.at(light.dx, light.dy);
        final i = (p.dy.floor() * image.width + p.dx.floor()) * 4;
        expect(pixels.getUint8(i + 1), greaterThan(230), reason: level.title);
      }
      image.dispose();
      picture.dispose();
    }
  });

  test('coastal lighting changes water and leaves the ice alone', () async {
    const size = Size(240, 360);
    final level = Level.firstRime;
    final cave = Cavern.forLevel(level);
    final view = ChamberView(size, level.grid, frost: true);
    final origin = view.position(4, 5);
    Future<(int, int)> sample(CoastSetting coast, {bool glow = false}) async {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      CavernPainter(cave, view, null, coast: coast).paint(canvas, size);
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      SeaSquare(
        4,
        5,
        level.grid.length,
        1,
        0,
        coast: coast,
        lava: glow ? const [(Offset(4.5, 6.5), 1.0)] : const [],
      ).paint(canvas, Size.square(view.cell));
      canvas.restore();
      GlacierPainter(cave, view, const {(4, 5): .5}).paint(canvas, size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(240, 360);
      final bytes = (await image.toByteData())!;
      image.dispose();
      picture.dispose();
      int pixel(double y) {
        final point = view.position(4.5, y);
        return bytes.getUint32(4 * (point.dy.floor() * 240 + point.dx.floor()));
      }

      return (pixel(5.25), pixel(5.75));
    }

    final samples = [
      for (final coast in CoastSetting.values) await sample(coast),
      await sample(CoastSetting.volcanicShelf, glow: true),
    ];
    expect(
      samples.map((s) => s.$1).toSet(),
      hasLength(CoastSetting.values.length + 1),
    );
    expect(samples.map((s) => s.$2).toSet(), hasLength(1));
  });

  test('a single jagged shore splits only when the channel opens', () {
    final level = Level.firstRime;
    final view = ChamberView(const Size(390, 540), level.grid);
    Path shore(double middle) => GlacierPainter(Cavern.forLevel(level), view, {
      (1, 2): 1,
      (2, 2): middle,
      (3, 2): 1,
    }).surface();
    final wall = shore(1);
    final shelf = shore(.5);
    expect(wall.computeMetrics(), hasLength(1));
    expect(shelf.computeMetrics(), hasLength(1));
    expect(shore(0).computeMetrics(), hasLength(2));
    expect(shelf.contains(view.position(2.5, 2.25)), isFalse);
    expect(shelf.contains(view.position(2.5, 2.75)), isTrue);
    expect(
      wall.computeMetrics().first.length,
      shore(1).computeMetrics().first.length,
    );
  });

  test('the glacier and stone fill the margins around open exits', () {
    for (final level in Level.values.where((l) => l.frost)) {
      final cave = Cavern.forLevel(level);
      for (final size in [
        const Size(320, 300),
        const Size(430, 620),
        const Size(768, 980),
      ]) {
        final view = ChamberView(size, level.grid, frost: true);
        final depths = {
          for (final (y, row) in level.grid.indexed)
            for (var x = 0; x < row.length; x++)
              if ('i↑↓←→'.contains(row[x])) (x, y): 1.0,
        };
        Path sheet() => GlacierPainter(cave, view, depths).surface(size: size);
        final ice = sheet();
        bool bank(Offset p) =>
            ice.contains(p) ||
            cave.rock.contains((p - view.origin) / view.scale);
        final reason = '${level.title} at $size';
        for (final x in [.5, size.width - .5]) {
          for (final y in [.5, size.height - .5]) {
            expect(bank(Offset(x, y)), isTrue, reason: reason);
          }
        }
        for (final entry in cave.openings.entries) {
          final port = entry.key;
          final axis = Offset(port.dx.toDouble(), port.dy.toDouble());
          final side = Offset(-axis.dy, axis.dx) * (.68 * view.cell);
          final centre = view.position(port.x + .5, port.y + .5);
          final light = view.at(entry.value.dx, entry.value.dy);
          expect(
            ice.contains(centre),
            depths.containsKey((port.x, port.y)),
            reason: reason,
          );
          expect(ice.contains(light), isFalse, reason: reason);
          final bounds = Offset.zero & size;
          for (
            var point = centre + axis * (.54 * view.cell);
            bounds.contains(point);
            point += axis * (.1 * view.cell)
          ) {
            expect(bank(point), isFalse, reason: reason);
            expect(bank(point + side), isTrue, reason: reason);
            expect(bank(point - side), isTrue, reason: reason);
          }
          depths.remove((port.x, port.y));
          final opened = sheet();
          expect(opened.contains(centre), isFalse, reason: reason);
          expect(
            opened.contains(Offset.lerp(centre, light, .45)!),
            isFalse,
            reason: reason,
          );
        }
        depths.remove((0, 0));
        expect(
          sheet().contains(view.position(.5, .1)),
          isFalse,
          reason: reason,
        );
      }
    }
  });

  test('ice cuts fit both neighbours and repeat on replay', () {
    final cave = Cavern.forLevel(Level.firstRime);
    final replay = Cavern.forLevel(Level.firstRime);
    for (final vertical in [true, false]) {
      final first = cave.iceOutline(0, 0);
      final next = vertical ? cave.iceOutline(1, 0) : cave.iceOutline(0, 1);
      final cuts = <int>{};
      for (var i = 32.0; i < 112; i += 2) {
        Offset point(double across) =>
            vertical ? Offset(across, i) : Offset(i, across);
        int inset(Path face, bool far) {
          for (var d = 0; d <= 8; d++) {
            if (face.contains(point(far ? 144.0 - d : d.toDouble()))) return d;
          }
          fail('Ice edge more than eight units inside its cell');
        }

        final cut = inset(first, true);
        expect(cut, inset(replay.iceOutline(0, 0), true));
        expect(cut + inset(next, false), inInclusiveRange(8, 9));
        cuts.add(cut);
      }
      expect(cuts.length, greaterThan(1));
    }
  });

  test('stone tabs and rope sockets vary but repeat for a room', () {
    // Sample beyond the thin seam, 15 units into the glass and rope.
    (String, String) fixings(int seed) {
      final cave = Cavern(const ['.#', 'GR', '..', 'G.'], seed);
      String profile(Offset start, Offset along) => [
        for (var i = 0; i < 144; i++)
          cave.lips.contains(start + along * i.toDouble()) ? '#' : '.',
      ].join();
      final side = profile(const Offset(341, 514), const Offset(0, 1));
      final corner = profile(const Offset(341, 802), const Offset(0, 1));
      final ceiling = profile(const Offset(470, 529), const Offset(1, 0));
      expect(RegExp('#+').allMatches(side), hasLength(2));
      // The bottom edge of this glass also meets rock. Ignore its seam.
      expect(RegExp('#+').allMatches(corner.substring(0, 119)), hasLength(1));
      expect(side[72], '.');
      expect(RegExp('#+').allMatches(ceiling), hasLength(1));
      expect(ceiling[72], '#');
      return (side, ceiling);
    }

    final profiles = List.generate(24, fixings);
    expect(List.generate(24, fixings), profiles);
    expect(profiles.map((p) => p.$1).toSet().length, greaterThan(12));
    expect(profiles.map((p) => p.$2).toSet().length, greaterThan(12));
  });

  test('straight shafts vary the positions of outcrops and depressions', () {
    final shaft = List.filled(7, '.');
    final profiles = <String>{};
    for (var seed = 0; seed < 32; seed++) {
      final cave = Cavern(shaft, seed);
      // Measure how far the left wall projects into each open cell.
      final profile = <int>[];
      for (var y = 442.0; y < 1378; y += 144) {
        final projection = List.generate(
          30,
          (i) => 34 - i * 2,
        ).firstWhere((d) => cave.rock.contains(Offset(398.0 + d, y)));
        expect(projection, inInclusiveRange(-22, 32));
        profile.add(projection);
      }
      if (profile.any((d) => d <= -4) && profile.any((d) => d >= 8)) {
        profiles.add(profile.join(','));
      }
    }
    expect(profiles.length, greaterThan(5));
  });

  test('wall cuts preserve the playable cells across layouts and seeds', () {
    for (final level in Level.values) {
      final grid = level.grid;
      final left = 470.0 - grid.first.length * 72;
      for (final cave in [
        Cavern.forLevel(level),
        for (var seed = 0; seed < 32; seed++)
          Cavern(grid, seed, metal: level.spark),
      ]) {
        for (final (row, cells) in grid.indexed) {
          for (var col = 0; col < cells.length; col++) {
            final centre = Offset(left + 144 * col + 72, 442.0 + 144 * row);
            final solid = cells[col] == '#';
            // Check inside all four edges, including both ends of a divider.
            // Control points reach 32 units into air and 21 into rock.
            final span = solid ? 50.0 : 39.0;
            for (final dx in [-span, 0.0, span]) {
              for (final dy in [-span, 0.0, span]) {
                if (cave.rock.contains(centre.translate(dx, dy)) != solid) {
                  fail(
                    '${level.title} seed ${cave.seed} changed cell ($col, $row) at ($dx, $dy)',
                  );
                }
              }
            }
          }
        }
      }
    }
  });

  test('Granite ledge continues into the frame on both sides of the exit', () {
    final cave = Cavern.forLevel(graniteLedge);
    const size = Size(390, 670);
    final view = ChamberView(size, cave.grid, frost: true);
    final ice = GlacierPainter(cave, view, const {}).surface(size: size);
    final mouth = Offset(view.position(2.5, 8).dx, size.height - 1);
    expect(ice.contains(mouth), isFalse);
    expect(cave.rock.contains((mouth - view.origin) / view.scale), isFalse);
    for (final x in [1.5, 3.5, 8.5]) {
      final point = Offset(view.position(x, 8).dx, size.height - 1);
      expect(ice.contains(point), isFalse);
      expect(cave.rock.contains((point - view.origin) / view.scale), isTrue);
    }
    expect(ice.contains(view.position(6, -.5)), isTrue);
  });

  test('ice freezes flush to rock and opens a gap when released', () {
    final cave = Cavern.forLevel(graniteLedge);
    final view = ChamberView(const Size(390, 670), cave.grid, frost: true);
    final bonded = GlacierPainter(cave, view, const {(2, 6): 1}).surface();
    final shelf = GlacierPainter(cave, view, const {(2, 6): .5}).surface();
    final loose = GlacierPainter(
      cave,
      view,
      const {},
      loose: [(2, 6, view.position(2, 6), 1.0)],
    ).surface();
    final contact = view.position(2.5, 6);
    expect(bonded.contains(contact), isTrue);
    expect(shelf.contains(contact), isFalse);
    expect(loose.contains(contact), isFalse);
    expect(shelf.contains(view.position(2, 6.75)), isTrue);
  });

  test('Frost bedrock follows the grid without internal boundaries', () {
    for (final level in Level.campaign.where((l) => l.frost)) {
      final cave = Cavern.forLevel(level);
      final wall = cave.rock;
      for (final (y, row) in level.grid.indexed) {
        for (var x = 0; x < row.length; x++) {
          final centre = Offset(
            470 + 144 * (x + .5 - row.length / 2),
            Cavern.gridTop + 144 * (y + .5),
          );
          final reason = '${level.title} ($x,$y)';
          expect(wall.contains(centre), row[x] == '#', reason: reason);
          if (row[x] != '#') continue;
          if (x > 0 && row[x - 1] == '#') {
            expect(
              wall.contains(centre.translate(-72, 0)),
              isTrue,
              reason: reason,
            );
          }
          if (y > 0 && level.grid[y - 1][x] == '#') {
            expect(
              wall.contains(centre.translate(0, -72)),
              isTrue,
              reason: reason,
            );
          }
        }
      }
    }
  });

  for (final level in [
    Level.emberStair,
    Level.narrowLanding,
    Level.kilnMouth,
  ]) {
    test('${level.title} has continuous rock across shared edges', () async {
      final cave = Cavern.forLevel(level);
      final recorder = PictureRecorder();
      const cell = 36;
      final width = cell * cave.grid.first.length;
      final canvas = Canvas(recorder)
        ..scale(cell / 144)
        ..translate(72.0 * cave.grid.first.length - 470, -Cavern.gridTop);
      cave.paintRock(canvas);
      final picture = recorder.endRecording();
      final image = await picture.toImage(width, cell * cave.grid.length);
      final pixels = (await image.toByteData())!.buffer.asUint8List();
      image.dispose();
      picture.dispose();
      // Opaque throughout, with the same dark wash across internal faces.
      void expectStone(int x, int y) {
        final i = 4 * (y * width + x);
        expect(pixels[i + 3], 255);
        expect(pixels[i], lessThan(64));
      }

      for (final (y, row) in cave.grid.indexed) {
        for (var x = 0; x < row.length; x++) {
          final cx = x * cell + cell ~/ 2;
          final cy = y * cell + cell ~/ 2;
          if (row[x] != '#') {
            expect(pixels[4 * (cy * width + cx) + 3], 0);
            continue;
          }
          expectStone(cx, cy);
          if (x > 0 && row[x - 1] == '#') {
            expectStone(x * cell, cy);
          }
          if (y > 0 && cave.grid[y - 1][x] == '#') {
            expectStone(cx, y * cell);
          }
        }
      }
    });
  }

  test(
    'etched hatching repeats in the rock and leaves the shaft clear',
    () async {
      Future<Uint8List> render(int seed) async {
        final cave = Cavern(List.filled(7, '.'), seed);
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder)
          ..scale(.25)
          ..translate(0, -370);
        cave.paintRock(canvas);
        final picture = recorder.endRecording();
        final image = await picture.toImage(235, 252);
        final bytes = await image.toByteData();
        image.dispose();
        picture.dispose();
        return bytes!.buffer.asUint8List();
      }

      final pixels = await render(17);
      expect(await render(17), pixels);
      final other = await render(83);
      var scratches = 0;
      for (var y = 0; y < 252; y++) {
        for (var x = 0; x < 235; x++) {
          final i = (235 * y + x) * 4;
          if (x >= 108 && x < 127 && pixels[i + 3] != 0) {
            fail('Decoration crossed into the shaft at ($x, $y)');
          }
          // The left bank is solid in both seeds. Keep even overlapping
          // scratches dark, with a slight paper tint.
          if (x < 80) {
            final value = pixels[i];
            if (value > 85 || (value - pixels[i + 2]).abs() > 10) {
              fail('Bright or tinted rock at ($x, $y)');
            }
            if (value > 22 && value != other[i]) scratches++;
          }
        }
      }
      expect(scratches, greaterThan(100));
    },
  );
}
