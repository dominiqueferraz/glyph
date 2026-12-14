// On macOS, run bin/flutter test tool/render_launch.dart.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glyph/cavern.dart';
import 'package:glyph/main.dart';
import 'package:glyph/shaft.dart';

Future<ui.Image> decode(String path) async {
  final codec = await ui.instantiateImageCodec(await File(path).readAsBytes());
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}

// Keep the wordmark and Pip on their own transparent layer. They can then
// stay proportional when the hills fill a wider screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('render launch and Home artwork', () async {
    final font = File('assets/fonts/Alegreya.ttf');
    await (FontLoader(displayFont)..addFont(
          font.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        ))
        .load();
    final grain = await decode(Grain.asset(Level.firstLight.seed));
    final pip = await decode(pipArt);
    final split = gameTitle.indexOf(' ');
    final title = TextPainter(
      text: TextSpan(
        text: '${gameTitle.substring(0, split)}\n',
        style: const TextStyle(
          fontFamily: displayFont,
          fontWeight: FontWeight.w800,
          color: basalt,
          fontSize: 96,
          letterSpacing: 1.5,
          height: 1.08,
        ),
        children: [
          TextSpan(
            text: gameTitle.substring(split + 1),
            style: const TextStyle(
              fontSize: 50,
              fontWeight: FontWeight.w600,
              letterSpacing: -.3,
              height: 1.22,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    for (var scale = 1; scale <= 3; scale++) {
      Future<void> render(
        String name,
        int height,
        void Function(Canvas) draw,
      ) async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)..scale(scale.toDouble());
        draw(canvas);
        final picture = recorder.endRecording();
        final image = await picture.toImage(400 * scale, height * scale);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        final suffix = scale == 1 ? '' : '@${scale}x';
        await File('ios/Glyph/Assets.xcassets/$name.imageset/$name$suffix.png')
            .writeAsBytes(png!.buffer.asUint8List());
        image.dispose();
        picture.dispose();
      }

      await render('LaunchImage', 448, (canvas) {
        paintLandscape(canvas, const Size(400, 448), grain);
      });
      await render('LaunchMark', 448, (canvas) {
        // Reserve room for the status bar inside the artwork. The system and
        // Flutter can report different top insets during the launch animation.
        canvas.translate(0, 48);
        const unit = 400 / 18;
        final zoom = 7 * unit / title.height;
        canvas.save();
        canvas.translate(200 - title.width * zoom / 2, unit);
        canvas.scale(zoom);
        title.paint(canvas, Offset.zero);
        canvas.restore();
        canvas.drawImageRect(
          pip,
          Rect.fromLTWH(0, 0, pip.width.toDouble(), pip.height.toDouble()),
          const Rect.fromLTWH(6 * unit, 9 * unit, 6 * unit, 6 * unit),
          Paint()..filterQuality = FilterQuality.medium,
        );
      });
    }
    title.dispose();
    pip.dispose();
    grain.dispose();
  });
}

/// A surface vignette above the list, drawn in the same ink as the room.
void paintLandscape(Canvas canvas, Size size, ui.Image grain) {
  canvas.drawRect(Offset.zero & size, Paint()..color = paper);
  canvas.save();
  canvas.translate(0, size.height);
  canvas.scale(size.width / 940, size.height / 940);
  final dice = math.Random(Level.firstLight.seed);
  canvas.drawCircle(const Offset(735, -365), 59, Paint()..color = amber);
  void ridge(double height, double depth, Paint paint) {
    final path = Path()..moveTo(0, 0);
    for (var i = 0; i <= 12; i++) {
      final t = i / 12;
      final y =
          -height + depth * math.sin(math.pi * t) - dice.nextDouble() * 48;
      path.lineTo(940 * t, y);
    }
    canvas.drawPath(
      path
        ..lineTo(940, 0)
        ..close(),
      paint,
    );
  }

  ridge(286, 166, Paint()..color = const Color(0xfff8ce96));
  ridge(202, 136, Paint()..color = const Color(0xffd68b50));
  final land = Path()
    ..moveTo(0, -208)
    ..lineTo(160, -182)
    ..lineTo(266, -86)
    ..lineTo(388, -47)
    ..lineTo(543, -43)
    ..lineTo(683, -90)
    ..lineTo(811, -201)
    ..lineTo(940, -228)
    ..lineTo(940, 0)
    ..lineTo(0, 0)
    ..close();
  canvas.drawPath(land, stoneInk(grain));
  for (final (x, y, s) in const [
    (89.0, -195.0, .94),
    (127.0, -188.0, .55),
    (852.0, -209.0, 1.15),
    (898.0, -218.0, .6),
  ]) {
    grass(canvas, Offset(x, y), s);
  }
  canvas.restore();
}
