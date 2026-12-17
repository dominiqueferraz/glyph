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

// Keep the wordmark and Nib on their own transparent layer. They can then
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
    // Render the same transparent cover art as Android's adaptive icon.
    final wisp = await decode(
      'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png',
    );
    const lines = ['Nib', 'and the', 'Living Script'];
    expect(lines.join(' '), gameTitle);
    final name = titleLine(lines[0], 77);
    final join = titleLine(
      lines[1],
      26,
      tracking: .3,
      color: const Color(0xff915523),
    );
    final subtitle = titleLine(lines[2], 51);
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
        paintLine(canvas, name, 111);
        // Match the visible gaps above and below the smaller lettering.
        paintLine(canvas, join, 140);
        paintLine(canvas, subtitle, 185);
        paintHalo(canvas);
        // The native foreground has a 19% safe inset on all sides.
        final inset = wisp.width * .19;
        canvas.drawImageRect(
          wisp,
          Rect.fromLTWH(
            inset,
            inset,
            wisp.width - 2 * inset,
            wisp.height - 2 * inset,
          ),
          const Rect.fromLTWH(130, 255, 140, 140),
          Paint()..filterQuality = FilterQuality.high,
        );
      });
    }
    name.dispose();
    join.dispose();
    subtitle.dispose();
    wisp.dispose();
    grain.dispose();
  });
}

TextPainter titleLine(
  String text,
  double size, {
  double tracking = -.6,
  Color color = const Color(0xff163d46),
}) {
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: displayFont,
        fontWeight: FontWeight.w800,
        color: color,
        fontSize: size,
        letterSpacing: tracking,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
}

void paintLine(Canvas canvas, TextPainter line, double baseline) {
  final dy =
      baseline - line.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  line.paint(canvas, Offset((400 - line.width) / 2, dy));
}

// All coordinates are in the 400 × 448 cover's design space. Only the
// landscape stretches for different screens. Keep the five signs with Nib.
void paintHalo(Canvas canvas) {
  const centre = Offset(200, 327);
  const brass = Color(0xffb78c49);
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas.drawCircle(centre, 80, Paint()..color = const Color(0xfffcf2d9));
  canvas.drawCircle(centre, 79, pen..color = const Color(0xffe3ba73));
  canvas.drawCircle(centre, 74, pen..color = const Color(0xffefdcb4));
  const radius = 102.0;
  canvas.drawArc(
    Rect.fromCircle(center: centre, radius: radius),
    -math.pi,
    math.pi,
    false,
    pen
      ..color = brass
      ..strokeWidth = 1.4,
  );
  for (var index = 0; index < 5; index++) {
    final angle = math.pi * (1.08 + .21 * index);
    final point = centre + Offset.fromDirection(angle, radius);
    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.drawCircle(Offset.zero, 17, Paint()..color = paper);
    canvas.drawCircle(
      Offset.zero,
      16,
      pen
        ..color = brass
        ..strokeWidth = 1.1,
    );
    pen
      ..strokeWidth = 2.1
      ..color = const Color(0xff245b5a);
    switch (index) {
      case 0: // Flame
        canvas.drawPath(
          Path()
            ..moveTo(-2, -10)
            ..cubicTo(0, -3, -8, -3, -7, 4)
            ..cubicTo(-5, 13, 8, 10, 7, 1)
            ..lineTo(5, -4)
            ..lineTo(3, 0)
            ..quadraticBezierTo(4, -5, -2, -10)
            ..close(),
          Paint()..color = const Color(0xffc75330),
        );
      case 1: // Frost
        for (var arm = 0; arm < 6; arm++) {
          canvas.drawPath(
            Path()
              ..moveTo(0, 0)
              ..lineTo(0, -10)
              ..moveTo(-2.6, -7.6)
              ..lineTo(0, -5)
              ..lineTo(2.6, -7.6),
            pen
              ..color = const Color(0xff267599)
              ..strokeWidth = 1.65,
          );
          canvas.rotate(math.pi / 3);
        }
      case 2: // Gale
        canvas.drawPath(
          Path()
            ..moveTo(-8, -3)
            ..lineTo(2, -3)
            ..cubicTo(9, -3, 6, -12, 1, -8)
            ..moveTo(-10, 1)
            ..lineTo(6, 1)
            ..quadraticBezierTo(10, 1, 10, -3)
            ..moveTo(-6, 5)
            ..lineTo(1, 5)
            ..quadraticBezierTo(6, 5, 4, 9),
          pen,
        );
      case 3: // Spark
        canvas.drawPath(
          Path()
            ..moveTo(5, -11)
            ..lineTo(-8, 2)
            ..lineTo(-1, 2)
            ..lineTo(-4, 11)
            ..lineTo(8, -3)
            ..lineTo(1, -3)
            ..close(),
          Paint()..color = const Color(0xffb86b13),
        );
      case 4: // Lodestone
        canvas.rotate(.55);
        canvas.drawPath(
          Path()
            ..moveTo(-6, -3)
            ..lineTo(-6, 2)
            ..cubicTo(-6, 11, 6, 11, 6, 2)
            ..lineTo(6, -3),
          pen
            ..strokeWidth = 3.6
            ..color = const Color(0xff4e507e),
        );
        for (final x in [-6.0, 6.0]) {
          canvas.drawLine(Offset(x, -8), Offset(x, -7), pen);
        }
    }
    canvas.restore();
    if (index < 4) {
      canvas.drawCircle(
        centre + Offset.fromDirection(angle + .105 * math.pi, radius),
        2.6,
        Paint()..color = brass,
      );
    }
  }
  for (final sign in [-1, 1]) {
    canvas.drawCircle(
      centre + Offset(sign * radius, 0),
      2.5,
      Paint()..color = brass,
    );
  }
}

void paintLandscape(Canvas canvas, Size size, ui.Image grain) {
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 160),
        const Offset(0, 378),
        [paper, const Color(0xfff6d8a4)],
      ),
  );
  final dice = math.Random(Level.firstLight.seed);
  void ridge(double start, double rise, int color) {
    final path = Path()..moveTo(0, 448);
    for (var i = 0; i <= 20; i++) {
      final t = i / 20;
      final y = start + rise * math.sin(math.pi * t) - dice.nextDouble() * 17;
      path.lineTo(400 * t, y);
    }
    canvas.drawPath(
      path
        ..lineTo(400, 448)
        ..close(),
      Paint()..color = Color(color),
    );
  }

  ridge(253, 90, 0xffecc287);
  ridge(279, 75, 0xff95b8a4);
  ridge(310, 67, 0xff4e8984);
  const water = Rect.fromLTWH(0, 367, 400, 81);
  canvas.drawRect(
    water,
    Paint()
      ..shader = ui.Gradient.linear(
        water.topCenter,
        water.bottomCenter,
        const [Color(0xffb9dbcc), Color(0xff337982), Color(0xff224752)],
        const [0, .55, 1],
      ),
  );
  for (var i = 0; i < 74; i++) {
    final y = 368 + dice.nextDouble() * 72;
    final x = 40 + dice.nextDouble() * 320;
    canvas.drawRect(
      Rect.fromLTWH(x, y, 4 + dice.nextDouble() * 24, 1.2),
      Paint()..color = const Color(0x70ffe4ae),
    );
  }
  // A pair of banks with flax flowers and reed heads framing the water.
  for (final right in [false, true]) {
    canvas.save();
    if (right) {
      canvas.translate(400, 0);
      canvas.scale(-1, 1);
    }
    final bank = Path()
      ..moveTo(0, 320)
      ..lineTo(32, 331)
      ..lineTo(76, 367)
      ..lineTo(143, 380)
      ..lineTo(64, 391)
      ..lineTo(0, 410)
      ..close();
    canvas.drawPath(bank, Paint()..color = const Color(0xff205961));
    final plants = Paint()
      ..color = const Color(0xff15454c)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 11; i++) {
      final x = 10 + 7.0 * i;
      final y = 345 + 3.6 * i;
      final top = y - 40 - dice.nextDouble() * 45;
      final bend = dice.nextDouble() * 20 - 6;
      canvas.save();
      canvas.translate(x, y);
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-6, -30, bend, top - y),
        plants,
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-14, -19, -13, -36)
          ..quadraticBezierTo(-2, -19, 0, 0)
          ..moveTo(0, 0)
          ..quadraticBezierTo(6, -32, 18, -42)
          ..quadraticBezierTo(14, -17, 0, 0),
        Paint()..color = plants.color,
      );
      canvas.translate(bend, top - y);
      if (i % 3 == 1) {
        for (var p = 0; p < 5; p++) {
          canvas.drawOval(
            const Rect.fromLTWH(-3, -7, 6, 8),
            Paint()..color = const Color(0xff397a9a),
          );
          canvas.rotate(math.pi * 2 / 5);
        }
        canvas.drawCircle(Offset.zero, 2, Paint()..color = paper);
      } else {
        canvas.rotate(.25);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-2, -13, 4, 15),
            const Radius.circular(2),
          ),
          Paint()..color = plants.color,
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }
  final land = Path()
    ..moveTo(0, 340)
    ..lineTo(38, 357)
    ..lineTo(56, 389)
    ..lineTo(111, 405)
    ..lineTo(160, 429)
    ..lineTo(235, 434)
    ..lineTo(293, 424)
    ..lineTo(337, 391)
    ..lineTo(400, 360)
    ..lineTo(400, 448)
    ..lineTo(0, 448)
    ..close();
  canvas.drawPath(land, stoneInk(grain));
}
