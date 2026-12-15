import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/shaft.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
        for (var seed = 0; seed < 32; seed++) Cavern(grid, seed),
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
