import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../theme.dart';
import 'lesson_visuals.dart';

/// A small drawing in the game's flat style. It fills a square box.
class Picture extends StatelessWidget {
  const Picture(this.pic, {super.key});
  final Pic pic;

  @override
  Widget build(BuildContext context) => FittedBox(
        child: switch (pic) {
          Pic.cup => const VesselView(Vessel.cup, height: 100),
          Pic.spoon => const VesselView(Vessel.spoon, height: 60),
          Pic.gallon => const VesselView(Vessel.gallon, height: 100),
          _ => SizedBox.square(dimension: 100, child: CustomPaint(painter: _PicturePainter(pic))),
        },
      );
}

const _brown = Color(0xFFC98F5A);
const _red = Color(0xFFFF6B6B);

class _PicturePainter extends ViewBoxPainter {
  const _PicturePainter(this.pic);
  final Pic pic;

  @override
  Size get viewBox => const Size(100, 100);

  @override
  bool shouldRepaint(_PicturePainter oldDelegate) => oldDelegate.pic != pic;

  Paint _p(Color c) => Paint()..color = c;
  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  RRect _rr(double x, double y, double w, double h, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

  @override
  void draw(Canvas c) {
    switch (pic) {
      case Pic.cup || Pic.spoon || Pic.gallon:
        break; // Drawn by VesselView.
      case Pic.ruler:
        _tilted(c, const Offset(50, 50), -.5, () => _ruler(c, 4, 37, 92));
      case Pic.road:
        c.drawPath(
          Path()
            ..moveTo(6, 92)
            ..cubicTo(10, 50, 88, 66, 60, 38)
            ..cubicTo(48, 26, 66, 20, 72, 16)
            ..lineTo(78, 18)
            ..cubicTo(74, 24, 68, 28, 78, 38)
            ..cubicTo(104, 64, 60, 66, 56, 92)
            ..close(),
          _p(const Color(0xFFA8A1BD)),
        );
        final dashes = _line(Colors.white, 3.5);
        c.drawLine(const Offset(33, 86), const Offset(38, 76), dashes);
        c.drawLine(const Offset(48, 66), const Offset(58, 60), dashes);
        c.drawLine(const Offset(70, 52), const Offset(71, 44), dashes);
        // A far-away flag to aim for.
        c.drawLine(const Offset(76, 20), const Offset(76, 2), _line(Palette.ink, 3));
        c.drawPath(
          Path()
            ..moveTo(77, 2)
            ..lineTo(94, 8)
            ..lineTo(77, 14)
            ..close(),
          _p(Palette.coral),
        );
      case Pic.bottleCap:
        drawBottleCap(c, 14, 86, 66);
      case Pic.thermometer:
        _thermometer(c, 50, 6, 1);
      case Pic.swimsuit:
        final suit = Path()
          ..moveTo(30, 10)
          ..lineTo(38, 10)
          ..quadraticBezierTo(50, 44, 62, 10)
          ..lineTo(70, 10)
          ..quadraticBezierTo(66, 42, 78, 72)
          ..quadraticBezierTo(60, 74, 54, 90)
          ..lineTo(46, 90)
          ..quadraticBezierTo(40, 74, 22, 72)
          ..quadraticBezierTo(34, 42, 30, 10)
          ..close();
        c.drawPath(suit, _p(Palette.coral));
        for (final (x, y) in const [(42.0, 46.0), (58.0, 46.0), (50.0, 60.0), (38.0, 64.0), (62.0, 64.0)]) {
          c.drawCircle(Offset(x, y), 3.5, _p(Colors.white));
        }
      case Pic.sunglasses:
        c.drawPath(
          Path()
            ..moveTo(12, 40)
            ..quadraticBezierTo(50, 30, 88, 40),
          _line(Palette.ink, 6),
        );
        for (final x in [12.0, 54.0]) {
          c.drawRRect(
            RRect.fromRectAndCorners(Rect.fromLTWH(x, 38, 34, 30),
                topLeft: const Radius.circular(8),
                topRight: const Radius.circular(8),
                bottomLeft: const Radius.circular(16),
                bottomRight: const Radius.circular(16)),
            _p(Palette.ink),
          );
          c.drawLine(Offset(x + 9, 54), Offset(x + 16, 46), _line(Colors.white, 3));
        }
      case Pic.coat:
        c.drawPath(
          Path()
            ..moveTo(34, 16)
            ..lineTo(66, 16)
            ..lineTo(92, 62)
            ..lineTo(80, 70)
            ..lineTo(72, 56)
            ..lineTo(74, 92)
            ..lineTo(26, 92)
            ..lineTo(28, 56)
            ..lineTo(20, 70)
            ..lineTo(8, 62)
            ..close(),
          _line(Palette.skyDeep, 6)..style = PaintingStyle.fill,
        );
        c.drawRRect(_rr(28, 8, 44, 18, 9), _p(Colors.white));
        c.drawRRect(_rr(28, 8, 44, 18, 9), _line(Palette.line, 2));
        c.drawRRect(_rr(24, 84, 52, 11, 5), _p(Colors.white));
        c.drawRRect(_rr(24, 84, 52, 11, 5), _line(Palette.line, 2));
        c.drawLine(const Offset(50, 28), const Offset(50, 82), _line(Palette.skyShadow, 3));
        for (final y in [40.0, 54.0, 68.0]) {
          c.drawCircle(Offset(57, y), 3, _p(Palette.sun));
        }
      case Pic.basket:
        c.drawPath(
          Path()
            ..moveTo(22, 52)
            ..cubicTo(22, 4, 78, 4, 78, 52),
          _line(_brown, 7),
        );
        c.drawCircle(const Offset(38, 46), 11, _p(_red)); // Apple
        c.drawPath(
          Path()
            ..moveTo(54, 54)
            ..lineTo(74, 26)
            ..lineTo(80, 36)
            ..close(),
          _line(const Color(0xFFFF9F43), 5)..style = PaintingStyle.fill,
        ); // Carrot
        c.drawPath(
          Path()
            ..moveTo(10, 50)
            ..lineTo(90, 50)
            ..lineTo(80, 92)
            ..lineTo(20, 92)
            ..close(),
          _p(const Color(0xFFE0AC74)),
        );
        for (final y in [62.0, 76.0]) {
          c.drawLine(Offset(16, y), Offset(84, y), _line(_brown, 3));
        }
        c.drawRRect(_rr(6, 45, 88, 11, 5), _p(_brown));
      case Pic.bag:
        _bag(c, 0);
      case Pic.spilledBag:
        c.save();
        c.translate(-2, 30);
        c.scale(.62);
        _tilted(c, const Offset(50, 50), -1.1, () => _bag(c, 0));
        c.restore();
        final wind = _line(Palette.sky, 4);
        for (final (x, y, w) in const [(6.0, 14.0, 30.0), (16.0, 25.0, 34.0)]) {
          c.drawPath(
            Path()
              ..moveTo(x, y)
              ..lineTo(x + w, y)
              ..cubicTo(x + w + 12, y, x + w + 9, y - 11, x + w + 1, y - 8),
            wind,
          );
        }
        c.save();
        c.translate(56, 58);
        c.scale(.42);
        _tilted(c, const Offset(50, 50), .4, () => _ruler(c, 4, 40, 92));
        c.restore();
        c.save();
        c.translate(62, 34);
        c.scale(.3);
        const VesselPainter(Vessel.cup, level: 0).draw(c);
        c.restore();
        _tilted(c, const Offset(80, 22), .7, () => _thermometer(c, 80, 4, .4));
      case Pic.tools:
        c.save();
        c.translate(-2, 30);
        c.scale(.44);
        _tilted(c, const Offset(50, 50), -.9, () => _ruler(c, 0, 37, 100));
        c.restore();
        c.save();
        c.translate(35, 34);
        c.scale(.38);
        const VesselPainter(Vessel.cup).draw(c);
        c.restore();
        _thermometer(c, 86, 30, .46);
    }
  }

  void _tilted(Canvas c, Offset around, double angle, void Function() paint) {
    c.save();
    c.translate(around.dx, around.dy);
    c.rotate(angle);
    c.translate(-around.dx, -around.dy);
    paint();
    c.restore();
  }

  void _ruler(Canvas c, double x, double y, double w) {
    c.drawRRect(_rr(x, y, w, 26, 5), _p(Palette.sun));
    c.drawRRect(_rr(x, y, w, 26, 5), _line(Palette.ink, 2.5));
    for (var i = 1; i < 12; i++) {
      final tx = x + w * i / 12;
      c.drawLine(Offset(tx, y), Offset(tx, y + (i.isEven ? 12 : 7)), _line(Palette.ink, 2));
    }
  }

  void _thermometer(Canvas c, double cx, double top, double s) {
    final tube = _rr(cx - 10 * s, top, 20 * s, 70 * s, 10 * s);
    final bulb = Offset(cx, top + 72 * s);
    final ink = _line(Palette.ink, 5 * s);
    c.drawRRect(tube, ink);
    c.drawCircle(bulb, 16 * s, ink);
    c.drawRRect(tube, _p(Colors.white));
    c.drawCircle(bulb, 16 * s, _p(Colors.white));
    c.drawCircle(bulb, 11 * s, _p(_red));
    c.drawRRect(_rr(cx - 4 * s, top + 24 * s, 8 * s, 46 * s, 4 * s), _p(_red));
  }

  void _bag(Canvas c, double _) {
    c.drawPath(
      Path()
        ..moveTo(34, 34)
        ..cubicTo(34, 4, 66, 4, 66, 34),
      _line(Palette.lilac, 7),
    );
    c.drawRRect(_rr(12, 32, 76, 60, 18), _p(const Color(0xFFB79CEB)));
    c.drawRRect(_rr(12, 32, 76, 24, 12), _p(Palette.lilac));
    drawStar(c, const Offset(50, 70), 12, Palette.sun);
  }
}

void drawStar(Canvas canvas, Offset center, double radius, Color color) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final p = center + Offset.fromDirection(-1.5707963 + i * .62831853, i.isEven ? radius : radius * .48);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  path.close();
  canvas.drawPath(path, Paint()..color = color);
  canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * .3
      ..strokeJoin = StrokeJoin.round,
  );
}

/// All of Biscuit's friends at the picnic.
class PicnicScene extends StatelessWidget {
  const PicnicScene({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: "Biscuit's friends Turtle, Fox, Hedgehog and Bear around the picnic basket",
        child: const SizedBox(width: 340, height: 300, child: CustomPaint(painter: _PicnicPainter())),
      );
}

class _PicnicPainter extends ViewBoxPainter {
  const _PicnicPainter();
  @override
  Size get viewBox => const Size(340, 300);

  @override
  void draw(Canvas c) {
    Paint p(Color color) => Paint()..color = color;
    c.drawCircle(const Offset(290, 48), 28, p(Palette.sun));

    // Every friend is a blob like Biscuit.
    void friend(double x, double ground, double w, double h, Color color, void Function() behind, {Color? muzzle}) {
      behind();
      c.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(x - w / 2, ground - h, w, h),
            topLeft: Radius.circular(w / 2), topRight: Radius.circular(w / 2), bottomLeft: const Radius.circular(10), bottomRight: const Radius.circular(10)),
        p(color),
      );
      final face = ground - h + w * .52;
      if (muzzle != null) {
        c.drawOval(Rect.fromCenter(center: Offset(x, face + 11), width: w * .5, height: w * .34), p(muzzle));
      }
      for (final side in [-1.0, 1.0]) {
        c.drawCircle(Offset(x + side * w * .2, face), 3.6, p(Palette.ink));
      }
      c.drawArc(Rect.fromCenter(center: Offset(x, face + 7), width: 13, height: 10), .2, 2.74, false,
          Paint()
            ..color = Palette.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round);
    }

    const fox = Color(0xFFFF9552), bear = Color(0xFFA9765B), hog = Color(0xFFD9B08C), spikes = Color(0xFF7A5C58);
    const turtle = Color(0xFF7CCB74), shell = Color(0xFF4B9B62);
    friend(226, 190, 84, 116, bear, () {
      for (final side in [-1.0, 1.0]) {
        c.drawCircle(Offset(226 + side * 30, 84), 14, p(bear));
      }
    }, muzzle: const Color(0xFFD9B59E));
    friend(120, 190, 70, 96, fox, () {
      for (final side in [-1.0, 1.0]) {
        c.drawPath(
          Path()
            ..moveTo(120 + side * 33, 122)
            ..lineTo(120 + side * 31, 78)
            ..lineTo(120 + side * 6, 98)
            ..close(),
          p(fox),
        );
      }
    }, muzzle: Colors.white);
    friend(48, 212, 56, 66, turtle, () {
      c.drawOval(Rect.fromCenter(center: const Offset(48, 188), width: 84, height: 60), p(shell));
    });
    friend(304, 212, 46, 52, hog, () {
      for (var i = 0; i < 11; i++) {
        final a = 3.0 + i * .33;
        c.drawPath(
          Path()
            ..addPolygon([
              const Offset(304, 184) + Offset.fromDirection(a - .22, 24),
              const Offset(304, 184) + Offset.fromDirection(a, 44),
              const Offset(304, 184) + Offset.fromDirection(a + .22, 24),
            ], true),
          p(spikes),
        );
      }
      c.drawCircle(const Offset(304, 186), 31, p(spikes));
    });

    // Blanket and basket.
    final blanket = Path()
      ..moveTo(50, 206)
      ..lineTo(290, 206)
      ..lineTo(334, 288)
      ..lineTo(6, 288)
      ..close();
    c.drawPath(blanket, p(Colors.white));
    c.save();
    c.clipPath(blanket);
    for (var i = 0; i < 6; i++) {
      final top = 50 + i * 240 / 6, bottom = 6 + i * 328 / 6;
      if (i.isEven) {
        c.drawPath(
          Path()
            ..moveTo(top, 206)
            ..lineTo(top + 40, 206)
            ..lineTo(bottom + 328 / 6, 288)
            ..lineTo(bottom, 288)
            ..close(),
          p(const Color(0x88FF8A80)),
        );
      }
    }
    c.drawRect(const Rect.fromLTWH(0, 236, 340, 24), p(const Color(0x66FF8A80)));
    c.restore();
    c.save();
    c.translate(122, 172);
    c.scale(.95);
    const _PicturePainter(Pic.basket).draw(c);
    c.restore();
    for (final x in [82.0, 258.0]) {
      c.save();
      c.translate(x - 20, 222);
      c.scale(.42);
      const VesselPainter(Vessel.cup).draw(c);
      c.restore();
    }
  }
}
