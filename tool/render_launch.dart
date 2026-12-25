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
  lift(canvas, Path()..addOval(Rect.fromCircle(center: centre, radius: 80)));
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
    lift(canvas, Path()..addOval(const Rect.fromLTWH(-17, -17, 34, 34)), .55);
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

// A close contact shadow and a diffuse shadow from the lifted edge.
void lift(Canvas canvas, Path path, [double depth = 1]) {
  for (final (offset, blur, ink) in [
    (1.0, 1.1, 0x403d231e),
    (3.5, 4.0, 0x39352022),
  ]) {
    canvas.drawPath(
      path.shift(Offset(.6, offset) * depth),
      Paint()
        ..color = Color(ink)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur * depth),
    );
  }
}

void sheet(Canvas canvas, Path path, int color, {double depth = 1}) {
  canvas.drawPath(
    path.shift(Offset(0, -1.3 * depth)),
    Paint()
      ..color = const Color(0x48392824)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * depth),
  );
  lift(canvas, path, depth);
  canvas.drawPath(path, Paint()..color = Color(color));
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .65
      ..color = const Color(0x85fff9d9),
  );
}

void paintLandscape(Canvas canvas, Size size, ui.Image grain) {
  canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 90),
        const Offset(0, 345),
        const [Color(0xfffff7e8), Color(0xffffeac4), Color(0xffffcf85)],
        const [0, .56, 1],
      ),
  );

  // Low-relief ivory cutouts frame the type without crossing it.
  for (final right in [false, true]) {
    canvas.save();
    if (right) {
      canvas.translate(400, 8);
      canvas.scale(-1, 1);
    }
    sheet(
      canvas,
      Path()
        ..moveTo(-12, 62)
        ..cubicTo(29, 106, 1, 173, 81, 210)
        ..quadraticBezierTo(114, 226, 132, 347)
        ..lineTo(-12, 350)
        ..close(),
      0xffffebc7,
      depth: .58,
    );
    sheet(
      canvas,
      Path()
        ..moveTo(-12, 132)
        ..cubicTo(15, 195, 8, 221, 65, 241)
        ..quadraticBezierTo(98, 251, 110, 348)
        ..lineTo(-12, 354)
        ..close(),
      0xffffdfac,
      depth: .68,
    );
    // A narrow paper edge rolls back at the rim of the valley.
    canvas.translate(0, right ? 12 : -2);
    sheet(
      canvas,
      Path()
        ..moveTo(-8, 247)
        ..cubicTo(13, 227, 38, 229, 39, 208)
        ..cubicTo(40, 192, 18, 188, 17, 202)
        ..cubicTo(16, 212, 31, 212, 27, 203)
        ..cubicTo(32, 209, 21, 209, 21, 202)
        ..cubicTo(22, 194, 35, 196, 33, 206)
        ..cubicTo(30, 222, 3, 213, -8, 232)
        ..close(),
      0xfffff3cf,
      depth: .72,
    );
    canvas.restore();
  }

  // Long, offset crests keep a quiet valley behind the medallion.
  for (final (y, a, b, c, d, end, colour) in [
    (241.0, 90.0, 242.0, 241.0, 406.0, 219.0, 0xffefb868),
    (257.0, 139.0, 303.0, 300.0, 389.0, 249.0, 0xffc4cca4),
    (284.0, 116.0, 260.0, 235.0, 427.0, 271.0, 0xff8fb59e),
    (300.0, 107.0, 303.0, 292.0, 438.0, 305.0, 0xff508f87),
  ]) {
    sheet(
      canvas,
      Path()
        ..moveTo(-10, y)
        ..cubicTo(a, b, c, d, 410, end)
        ..lineTo(410, 460)
        ..lineTo(-10, 460)
        ..close(),
      colour,
    );
  }
  for (final (y, colour) in [
    (364.0, 0xffb5d3b9),
    (378.0, 0xff83bcb0),
    (391.0, 0xff549996),
    (409.0, 0xff337681),
    (422.0, 0xff235561),
  ]) {
    sheet(
      canvas,
      Path()
        ..moveTo(-10, y)
        ..cubicTo(120, y - 13, 290, y + 13, 410, y - 5)
        ..lineTo(410, 460)
        ..lineTo(-10, 460)
        ..close(),
      colour,
      depth: .52,
    );
  }
  final dice = math.Random(Level.firstLight.seed);
  for (var i = 0; i < 28; i++) {
    final x = 60 + dice.nextDouble() * 280, y = 368 + dice.nextDouble() * 63;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x, y),
        width: 4 + dice.nextDouble() * 17,
        height: 1,
      ),
      Paint()..color = const Color(0x99fff0c0),
    );
  }
  for (final right in [false, true]) {
    canvas.save();
    if (right) {
      canvas.translate(400, -6);
      canvas.scale(-1, 1);
    }
    sheet(
      canvas,
      Path()
        ..moveTo(-8, 312)
        ..cubicTo(54, 319, 61, 368, 134, 375)
        ..quadraticBezierTo(69, 386, -8, 404)
        ..close(),
      0xff266568,
    );
    for (final (x, y, angle, length, flower) in [
      (9.0, 349.0, .14, 102.0, true),

      (38.0, 371.0, .13, 65.0, true),
      (50.0, 376.0, .36, 56.0, right),
      (71.0, 383.0, .48, 45.0, false),
    ]) {
      sprig(
        canvas,
        Offset(x, y),
        angle + (right ? .08 : 0),
        length * (right ? .92 : 1),
        flower,
      );
    }
    sheet(
      canvas,
      Path()
        ..moveTo(-8, 333)
        ..cubicTo(48, 348, 34, 377, 136, 392)
        ..quadraticBezierTo(60, 393, -8, 422)
        ..close(),
      0xff15484d,
    );
    canvas.restore();
  }
  final land = Path()
    ..moveTo(-8, 352)
    ..cubicTo(64, 364, 44, 418, 151, 427)
    ..cubicTo(319, 455, 302, 384, 408, 353)
    ..lineTo(408, 460)
    ..lineTo(-8, 460)
    ..close();
  lift(canvas, land);
  canvas.drawPath(land, stoneInk(grain));

  // Fine fibres on the printed sheet, rendered once at export.
  for (var i = 0; i < 54000; i++) {
    final p = Offset(
      dice.nextDouble() * size.width,
      dice.nextDouble() * size.height,
    );
    canvas.drawLine(
      p,
      p + Offset(.3 + dice.nextDouble() * .85, dice.nextDouble() - .5),
      Paint()
        ..strokeWidth = .42
        ..color = Color(i.isEven ? 0x20473523 : 0x45fffceb),
    );
  }
}

void sprig(
  Canvas canvas,
  Offset root,
  double angle,
  double length,
  bool flower,
) {
  canvas.save();
  canvas.translate(root.dx, root.dy);
  canvas.rotate(angle);
  canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-7, -length * .56, 0, -length),
    Paint()
      ..color = const Color(0xff275954)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25,
  );
  for (var i = 0; i < 4; i++) {
    canvas.save();
    canvas.translate(-3, -length * (.18 + .2 * i));
    final scale = length / 100 * (1.18 - .13 * i);
    canvas.scale(i.isEven ? scale : -scale, scale);
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(0, -16, 21, -24)
      ..quadraticBezierTo(17, -6, 0, 0);
    lift(canvas, leaf, .55);
    canvas.drawPath(leaf, Paint()..color = const Color(0xff245e57));
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(0, -16, 21, -24)
        ..quadraticBezierTo(8, -9, 0, 0),
      Paint()..color = const Color(0xff91b496),
    );
    canvas.restore();
  }
  if (!flower) {
    canvas.drawOval(
      const Rect.fromLTWH(-2.1, -10, 4.2, 11).shift(Offset(0, -length)),
      Paint()..color = const Color(0xffae6e31),
    );
  } else {
    canvas.translate(0, -length);
    final petals = Path();
    for (var i = 0; i < 5; i++) {
      petals.addOval(
        Rect.fromCircle(
          center: Offset.fromDirection(i * 2 * math.pi / 5, 4),
          radius: 3.3,
        ),
      );
    }
    sheet(canvas, petals, 0xfffdf5d8, depth: .54);
    canvas.drawCircle(
      Offset.zero,
      2.4,
      Paint()..color = const Color(0xffe99c33),
    );
  }
  canvas.restore();
}
