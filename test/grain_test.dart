import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/shaft.dart';

// The golden files are also the tiles bundled with the game. Regenerate with
// bin/flutter test --update-goldens test/grain_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final seed in Level.values.map((level) => level.seed).toSet()) {
    test('bundled paper grain matches wall seed $seed', () async {
      final dice = WallDice(seed ^ 27851);
      const n = 192;
      final pixels = Uint8List(n * n * 4);
      for (var i = 0; i < pixels.length; i += 4) {
        final value = dice.next(20) - dice.next(20);
        pixels[i] = 31 + value;
        pixels[i + 1] = 26 + value;
        pixels[i + 2] = 25 + (value * .84).round();
        pixels[i + 3] = 255;
      }
      final tile = Completer<ui.Image>();
      ui.decodeImageFromPixels(
        pixels,
        n,
        n,
        ui.PixelFormat.rgba8888,
        tile.complete,
      );
      final image = await tile.future;
      addTearDown(image.dispose);
      await expectLater(image, matchesGoldenFile('../${Grain.asset(seed)}'));
    });
  }
}
