import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../theme.dart';
import 'pictures.dart';

/// The picture for a lesson slide. Diagrams are drawn in code so counts are
/// exact: the foot ruler has 12 inch marks, and the gallon sits beside 4 quarts.
class LessonDiagram extends StatelessWidget {
  const LessonDiagram(this.visual, {super.key, this.measured});
  final LessonVisual visual;

  /// For "tap to measure" slides: how many taps so far. Null shows the
  /// finished picture.
  final int? measured;

  @override
  Widget build(BuildContext context) {
    return switch (visual) {
      LessonVisual.inch => const _Painted(InchPainter(), 'A bottle cap is about 1 inch wide on a ruler'),
      LessonVisual.foot => _Painted(FootPainter(measured ?? 12), 'A ruler with 12 inches makes 1 foot'),
      LessonVisual.yard => _Painted(YardPainter(measured ?? 3), 'Three 1-foot rulers make 1 yard'),
      LessonVisual.mile => const _Painted(MilePainter(), 'A long road to a house 1 mile away'),
      LessonVisual.distanceLadder => const SizeLadder(steps: [
          (Pic.bottleCap, 44, 'inch'),
          (Pic.ruler, 62, 'foot'),
          (Pic.ruler, 84, 'yard'),
          (Pic.road, 104, 'mile'),
        ]),
      LessonVisual.teaspoon => const Pouring(result: (Vessel.spoon, 'teaspoon', 80)),
      LessonVisual.cup => const Pouring(result: (Vessel.cup, 'cup', 150)),
      LessonVisual.pint =>
        Pouring(from: (Vessel.cup, 'cup', 74), count: 2, poured: measured, result: const (Vessel.pint, 'pint', 118)),
      LessonVisual.quart =>
        Pouring(from: (Vessel.pint, 'pint', 80), count: 2, poured: measured, result: const (Vessel.quart, 'quart', 140)),
      LessonVisual.gallon =>
        Pouring(from: (Vessel.quart, '', 72), count: 4, poured: measured, result: const (Vessel.gallon, 'gallon', 130)),
      LessonVisual.volumeLadder => const VesselRow([
          (Vessel.spoon, 'teaspoon', 30),
          (Vessel.cup, 'cup', 54),
          (Vessel.pint, 'pint', 66),
          (Vessel.quart, 'quart', 92),
          (Vessel.gallon, 'gallon', 116),
        ]),
      LessonVisual.thermometer => const _Painted(
          ThermometerPainter(level: 60, marks: [
            (92, 'hotter', Palette.coralShadow),
            (12, 'colder', Palette.skyDeep),
          ]),
          'A thermometer at 60 degrees. Hotter is up, colder is down.',
        ),
      LessonVisual.hotCold => const Row(mainAxisSize: MainAxisSize.min, children: [
          _Caption(_Painted(ThermometerPainter(level: 20), 'Thermometer at 20 degrees', height: 220), '20°', Palette.skyDeep),
          SizedBox(width: 36),
          _Caption(_Painted(ThermometerPainter(level: 90), 'Thermometer at 90 degrees', height: 220), '90°', Palette.coralShadow),
        ]),
      LessonVisual.temperatureLandmarks => const _Painted(
          ThermometerPainter(level: 70, marks: [
            (90, '90° beach', Palette.coralShadow),
            (70, '70° just right', Palette.mintShadow),
            (50, '50° jacket', Palette.lilac),
            (32, '32° ice', Palette.skyDeep),
          ]),
          'Thermometer landmarks: 32 ice, 50 jacket, 70 just right, 90 beach day',
        ),
    };
  }
}

// ---------------------------------------------------------------------------
// Shared drawing helpers. Painters draw in a fixed "view box" and scale to fit.

abstract class ViewBoxPainter extends CustomPainter {
  const ViewBoxPainter();
  Size get viewBox;
  void draw(Canvas canvas);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / viewBox.width);
    draw(canvas);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Painted extends StatelessWidget {
  const _Painted(this.painter, this.label, {this.height});
  final ViewBoxPainter painter;
  final String label;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final ratio = painter.viewBox.width / painter.viewBox.height;
    final paint = Semantics(image: true, label: label, child: CustomPaint(painter: painter));
    final h = height ?? 280;
    final w = height == null && ratio > 320 / 280 ? 320.0 : h * ratio;
    return SizedBox(width: w, height: w / ratio, child: paint);
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.child, this.caption, this.color);
  final Color color;
  final Widget child;
  final String caption;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        child,
        const SizedBox(height: 6),
        Text(caption, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color)),
      ]);
}

const _ink = Palette.ink;
Paint _fill(Color c) => Paint()..color = c;
final _stroke = Paint()
  ..color = _ink
  ..style = PaintingStyle.stroke
  ..strokeWidth = 2.5
  ..strokeJoin = StrokeJoin.round;

/// Draws text centered on [x] (or ending at it) with its baseline near [y].
void drawLabel(Canvas canvas, String text, double x, double y,
    {double size = 18, Color color = _ink, TextAlign align = TextAlign.center}) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: color)),
    textDirection: TextDirection.ltr,
  )..layout();
  final dx = switch (align) {
    TextAlign.left || TextAlign.start => x,
    TextAlign.right || TextAlign.end => x - tp.width,
    _ => x - tp.width / 2,
  };
  tp.paint(canvas, Offset(dx, y - size * 0.95));
}

void drawRuler(Canvas canvas, int n, double u, {double x = 10, double y = 60, bool labels = true, double h = 44}) {
  final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, n * u, h), const Radius.circular(6));
  canvas.drawRRect(r, _fill(Palette.sun));
  canvas.drawRRect(r, _stroke);
  final tick = Paint()
    ..color = _ink
    ..strokeWidth = 2;
  for (var i = 1; i < n * 2; i++) {
    final major = i.isEven;
    if (!major && u < 20) continue;
    final tx = x + i * u / 2;
    canvas.drawLine(Offset(tx, y), Offset(tx, y + (major ? 18 : 10)), tick);
  }
  if (labels) {
    for (var k = 0; k <= n; k++) {
      drawLabel(canvas, '$k', x + k * u, y + h + 20, size: (u * 0.62).clamp(0, 18).toDouble());
    }
  }
}

void drawBracket(Canvas canvas, double x1, double x2, double y, String label, {bool below = false}) {
  final d = below ? -8.0 : 8.0;
  canvas.drawPath(
    Path()
      ..moveTo(x1, y + d)
      ..lineTo(x1, y)
      ..lineTo(x2, y)
      ..lineTo(x2, y + d),
    Paint()
      ..color = Palette.skyDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
  drawLabel(canvas, label, (x1 + x2) / 2, below ? y + 26 : y - 10, size: 19, color: Palette.skyDeep);
}

/// A bottle cap seen from the side, exactly as wide as asked.
void drawBottleCap(Canvas canvas, double x1, double x2, double bottom) {
  final w = x2 - x1;
  final top = bottom - w * .42;
  final path = Path()
    ..moveTo(x1 + w * .1, top + w * .1)
    ..quadraticBezierTo(x1 + w * .12, top, x1 + w * .24, top)
    ..lineTo(x2 - w * .24, top)
    ..quadraticBezierTo(x2 - w * .12, top, x2 - w * .1, top + w * .1)
    ..lineTo(x2, bottom - w * .05);
  const teeth = 8;
  for (var i = 0; i < teeth; i++) {
    final x = x2 - w * i / teeth;
    path.quadraticBezierTo(x - w / teeth / 2, bottom + w * .06, x - w / teeth, bottom - w * .05);
  }
  path.close();
  canvas.drawPath(path, _fill(Palette.coral));
  canvas.drawPath(path, _stroke);
  for (var i = 1; i < teeth; i++) {
    final x = x1 + w * i / teeth;
    canvas.drawLine(Offset(x, bottom - w * .05), Offset(x + (x1 + w / 2 - x) * .12, bottom - w * .2), _stroke);
  }
}

// ---------------------------------------------------------------------------
// Distance

class InchPainter extends ViewBoxPainter {
  const InchPainter();
  @override
  Size get viewBox => const Size(300, 196);
  @override
  void draw(Canvas canvas) {
    drawBottleCap(canvas, 20, 110, 62);
    drawRuler(canvas, 3, 90, x: 20, y: 72);
    drawBracket(canvas, 20, 110, 150, '1 inch', below: true);
  }
}

class FootPainter extends ViewBoxPainter {
  const FootPainter(this.counted);

  /// Inches counted so far: they light up from the left.
  final int counted;

  @override
  Size get viewBox => const Size(320, 150);

  @override
  bool shouldRepaint(FootPainter oldDelegate) => oldDelegate.counted != counted;

  @override
  void draw(Canvas canvas) {
    if (counted == 12) {
      drawBracket(canvas, 14, 302, 40, '1 foot');
    } else if (counted > 0) {
      drawLabel(canvas, '$counted', 14 + counted * 24.0 - 12, 42, size: 34, color: Palette.coralShadow);
    }
    drawRuler(canvas, 12, 24, x: 14, y: 52, h: 60);
    for (var i = 0; i < counted; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(14 + i * 24.0 + 3, 78, 18, 28), const Radius.circular(6)),
        _fill(Palette.coral),
      );
    }
  }
}

class YardPainter extends ViewBoxPainter {
  const YardPainter(this.placed);

  /// Rulers put down so far. The rest are empty outlines.
  final int placed;

  @override
  Size get viewBox => const Size(320, 140);

  @override
  bool shouldRepaint(YardPainter oldDelegate) => oldDelegate.placed != placed;

  @override
  void draw(Canvas canvas) {
    if (placed == 3) drawBracket(canvas, 14, 302, 40, '1 yard');
    for (var i = 0; i < 3; i++) {
      final x = 14 + i * 96.0;
      if (i < placed) {
        drawRuler(canvas, 12, 8, x: x, y: 52, labels: false);
        drawLabel(canvas, '${i + 1}', x + 48, 126, size: 24);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x + 3, 54, 90, 40), const Radius.circular(8)),
          _fill(Palette.line),
        );
      }
    }
  }
}

class MilePainter extends ViewBoxPainter {
  const MilePainter();
  @override
  Size get viewBox => const Size(320, 190);
  @override
  void draw(Canvas canvas) {
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 320, 190), const Radius.circular(18)), _fill(const Color(0xFFDDF2FF)));
    canvas.drawPath(
      Path()
        ..moveTo(0, 118)
        ..quadraticBezierTo(160, 88, 320, 108)
        ..lineTo(320, 172)
        ..quadraticBezierTo(320, 190, 302, 190)
        ..lineTo(18, 190)
        ..quadraticBezierTo(0, 190, 0, 172)
        ..close(),
      _fill(const Color(0xFFBDEBC9)),
    );
    final road = Path()
      ..moveTo(36, 172)
      ..cubicTo(110, 160, 120, 118, 200, 112)
      ..cubicTo(280, 106, 282, 98, 282, 92);
    canvas.drawPath(
        road,
        Paint()
          ..color = const Color(0xFFB9B2CC)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22
          ..strokeCap = StrokeCap.round);
    // Dashed center line.
    final dash = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final m in road.computeMetrics()) {
      for (double d = 0; d < m.length; d += 20) {
        canvas.drawPath(m.extractPath(d, d + 10), dash);
      }
    }
    for (final (x, y) in const [(96.0, 112.0), (236.0, 158.0), (30.0, 122.0)]) {
      drawTree(canvas, x, y);
    }
    drawHouse(canvas, 282, 92);
    drawBunnyBlob(canvas, 34, 174);
    drawLabel(canvas, '1 mile', 150, 48, size: 30, color: Palette.skyDeep);
  }
}

void drawTree(Canvas canvas, double x, double ground) {
  canvas.drawRect(Rect.fromLTWH(x - 3, ground - 12, 6, 12), _fill(const Color(0xFFA9826B)));
  canvas.drawCircle(Offset(x, ground - 24), 15, _fill(Palette.mintDeep));
}

void drawHouse(Canvas canvas, double x, double ground) {
  canvas.drawRect(Rect.fromLTWH(x - 20, ground - 28, 40, 28), _fill(Colors.white));
  canvas.drawPath(
    Path()
      ..moveTo(x - 27, ground - 26)
      ..lineTo(x, ground - 50)
      ..lineTo(x + 27, ground - 26)
      ..close(),
    _fill(Palette.coral),
  );
  canvas.drawRRect(
    RRect.fromRectAndCorners(Rect.fromLTWH(x - 6, ground - 17, 12, 17),
        topLeft: const Radius.circular(6), topRight: const Radius.circular(6)),
    _fill(Palette.lilac),
  );
}

/// A tiny Biscuit, for scenes where she is far away.
void drawBunnyBlob(Canvas canvas, double x, double ground) {
  for (final side in [-1.0, 1.0]) {
    canvas.drawOval(Rect.fromCenter(center: Offset(x + side * 6, ground - 32), width: 7, height: 20), _fill(Colors.white));
  }
  canvas.drawRRect(
    RRect.fromRectAndCorners(Rect.fromLTWH(x - 13, ground - 27, 26, 27),
        topLeft: const Radius.circular(13), topRight: const Radius.circular(13)),
    _fill(Colors.white),
  );
  for (final side in [-1.0, 1.0]) {
    canvas.drawCircle(Offset(x + side * 5, ground - 16), 2, _fill(_ink));
  }
}

class SizeLadder extends StatelessWidget {
  const SizeLadder({super.key, required this.steps});
  final List<(Pic pic, double size, String name)> steps;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 230,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 20,
          runSpacing: 18,
          children: [
            for (final (pic, size, name) in steps)
              Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox.square(dimension: size, child: Picture(pic)),
                const SizedBox(height: 4),
                Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ]),
          ],
        ),
      );
}

// ---------------------------------------------------------------------------
// Volume

enum Vessel { spoon, cup, pint, quart, gallon }

class VesselPainter extends ViewBoxPainter {
  const VesselPainter(this.vessel, {this.level = 1});
  final Vessel vessel;

  /// How full it is, from 0 to 1.
  final double level;

  static Size viewBoxOf(Vessel v) => switch (v) {
        Vessel.spoon => const Size(120, 60),
        Vessel.cup => const Size(100, 100),
        Vessel.pint => const Size(100, 120),
        Vessel.quart => const Size(100, 150),
        Vessel.gallon => const Size(150, 170),
      };

  @override
  Size get viewBox => viewBoxOf(vessel);

  @override
  bool shouldRepaint(VesselPainter oldDelegate) => oldDelegate.vessel != vessel || oldDelegate.level != level;

  void _both(Canvas c, RRect r, Color fill) {
    c.drawRRect(r, _fill(fill));
    c.drawRRect(r, _stroke);
  }

  /// Lemonade inside [shape], filled up to [level].
  void _liquid(Canvas c, Path shape) {
    final b = shape.getBounds();
    c.save();
    c.clipRect(Rect.fromLTRB(b.left, b.bottom - b.height * level, b.right, b.bottom));
    c.drawPath(shape, _fill(Palette.lemon));
    c.restore();
  }

  void _handle(Canvas c, Path p, double outer) {
    c.drawPath(p, Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = outer
      ..strokeCap = StrokeCap.round);
    c.drawPath(p, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = outer - 6
      ..strokeCap = StrokeCap.round);
  }

  @override
  void draw(Canvas c) {
    const grey = Color(0xFFE9E6F2);
    RRect rr(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    switch (vessel) {
      case Vessel.spoon:
        _both(c, rr(56, 25, 60, 10, 5), grey);
        final bowl = Rect.fromCenter(center: const Offset(32, 30), width: 52, height: 36);
        c.drawOval(bowl, _fill(grey));
        c.drawOval(bowl, _stroke);
        c.drawOval(Rect.fromCenter(center: const Offset(32, 30), width: 34, height: 20), _fill(Palette.lemon));
      case Vessel.cup:
        _handle(c, Path()
          ..moveTo(74, 32)
          ..cubicTo(96, 32, 96, 68, 71, 68), 9);
        final body = Path()
          ..moveTo(14, 14)
          ..lineTo(76, 14)
          ..lineTo(70, 94)
          ..lineTo(20, 94)
          ..close();
        c.drawPath(body, _fill(Colors.white));
        _liquid(c, Path()
          ..moveTo(16.5, 40)
          ..lineTo(73.5, 40)
          ..lineTo(70, 94)
          ..lineTo(20, 94)
          ..close());
        c.drawPath(body, _stroke);
        final mark = Paint()
          ..color = _ink
          ..strokeWidth = 2;
        for (final y in [30.0, 50.0, 70.0]) {
          c.drawLine(Offset(22, y), Offset(34, y), mark);
        }
      case Vessel.pint:
        _both(c, rr(14, 20, 72, 96, 14), Colors.white);
        _liquid(c, Path()..addRRect(rr(17, 34, 66, 79, 11)));
        _both(c, rr(20, 5, 60, 18, 5), Palette.coral);
      case Vessel.quart:
        _both(c, rr(44, 3, 12, 12, 0), Palette.sky);
        final gable = Path()
          ..moveTo(18, 40)
          ..lineTo(50, 12)
          ..lineTo(82, 40)
          ..close();
        c.drawPath(gable, _fill(Palette.sky));
        c.drawPath(gable, _stroke);
        _both(c, rr(18, 40, 64, 106, 0), Colors.white);
        _liquid(c, Path()..addRect(const Rect.fromLTWH(19.5, 42, 61, 102.5)));
      case Vessel.gallon:
        _handle(c, Path()
          ..moveTo(82, 26)
          ..lineTo(118, 26)
          ..quadraticBezierTo(134, 26, 134, 42)
          ..lineTo(134, 56), 15);
        _both(c, rr(30, 16, 44, 30, 6), Colors.white);
        _both(c, rr(10, 40, 130, 126, 24), Colors.white);
        _liquid(c, Path()..addRRect(rr(14, 56, 122, 106, 20)));
        _both(c, rr(26, 5, 52, 16, 5), Palette.coral);
    }
  }
}

class VesselView extends StatelessWidget {
  const VesselView(this.vessel, {super.key, required this.height, this.level = 1});
  final double level;
  final Vessel vessel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final vb = VesselPainter.viewBoxOf(vessel);
    return Semantics(
      image: true,
      label: vessel.name,
      child: SizedBox(
        height: height,
        width: height * vb.width / vb.height,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: level),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
          builder: (context, value, _) => CustomPaint(painter: VesselPainter(vessel, level: value)),
        ),
      ),
    );
  }
}

typedef VesselItem = (Vessel vessel, String caption, double height);

Widget _vesselFigure(VesselItem item, {double captionSize = 20, double level = 1}) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        VesselView(item.$1, height: item.$3, level: level),
        if (item.$2.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(item.$2, style: TextStyle(fontSize: captionSize, fontWeight: FontWeight.w800)),
        ],
      ],
    );

/// Small containers poured one by one into a bigger one. As each empties, the
/// big one fills by exactly its share.
class Pouring extends StatelessWidget {
  const Pouring({super.key, this.from, this.count = 0, this.poured, required this.result});
  final VesselItem? from;
  final int count;

  /// How many have been poured in. Null means all of them.
  final int? poured;
  final VesselItem result;

  @override
  Widget build(BuildContext context) {
    final done = poured ?? count;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (count > 0) ...[
          Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < count; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: _vesselFigure(from!, level: poured != null && i < done ? 0 : 1),
              ),
          ]),
          const Icon(Icons.arrow_downward_rounded, size: 40, color: Palette.coral),
        ],
        _vesselFigure(result, level: count == 0 ? 1 : done / count),
      ],
    );
  }
}

class VesselRow extends StatelessWidget {
  const VesselRow(this.items, {super.key});
  final List<VesselItem> items;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 250,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 14,
          runSpacing: 18,
          children: [for (final it in items) _vesselFigure(it)],
        ),
      );
}

// ---------------------------------------------------------------------------
// Temperature

class ThermometerPainter extends ViewBoxPainter {
  const ThermometerPainter({required this.level, this.marks = const []});

  /// Temperature shown by the red line, in °F (0 to 100).
  final double level;
  final List<(double temp, String label, Color color)> marks;

  static double yFor(double t) => 240 - t * 2;

  @override
  Size get viewBox => Size(marks.isEmpty ? 120 : 340, 292);

  @override
  void draw(Canvas c) {
    final tube = RRect.fromRectAndRadius(const Rect.fromLTWH(60, 22, 24, 230), const Radius.circular(12));
    c.drawRRect(tube, _fill(Colors.white));
    c.drawRRect(tube, _stroke);
    c.drawCircle(const Offset(72, 262), 22, _fill(Colors.white));
    c.drawCircle(const Offset(72, 262), 22, _stroke);
    const red = Color(0xFFFF6B6B);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(66, yFor(level), 78, 262), const Radius.circular(6)),
      _fill(red),
    );
    c.drawCircle(const Offset(72, 262), 16, _fill(red));
    final tick = Paint()
      ..color = _ink
      ..strokeWidth = 2;
    for (var t = 0; t <= 100; t += 10) {
      final y = yFor(t.toDouble());
      c.drawLine(Offset(84, y), Offset(t % 20 == 0 ? 96 : 90, y), tick);
      if (t % 20 == 0) drawLabel(c, '$t', 54, y + 5, size: 14, align: TextAlign.right);
    }
    for (final (t, label, color) in marks) {
      final y = yFor(t);
      final p = Paint()
        ..color = color
        ..strokeWidth = 2.5;
      for (double x = 98; x < 140; x += 8) {
        c.drawLine(Offset(x, y), Offset(x + 4, y), p);
      }
      c.drawCircle(Offset(98, y), 4, p);
      drawLabel(c, label, 146, y + 6, size: 22, color: color, align: TextAlign.left);
    }
  }

  @override
  bool shouldRepaint(ThermometerPainter oldDelegate) => oldDelegate.level != level || oldDelegate.marks != marks;
}
