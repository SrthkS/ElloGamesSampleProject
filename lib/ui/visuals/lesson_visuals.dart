import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../theme.dart';

/// The picture for a lesson slide. Diagrams are drawn in code so counts are
/// exact: the foot ruler has 12 inch marks, and the gallon sits beside 4 quarts.
class LessonDiagram extends StatelessWidget {
  const LessonDiagram(this.visual, {super.key});
  final LessonVisual visual;

  @override
  Widget build(BuildContext context) {
    return switch (visual) {
      LessonVisual.inch => const _Painted(InchPainter(), 'A ladybug is 1 inch long on a ruler'),
      LessonVisual.foot => const _Painted(FootPainter(), 'A ruler with 12 inches makes 1 foot'),
      LessonVisual.yard => const _Painted(YardPainter(), 'Three 1-foot rulers make 1 yard'),
      LessonVisual.mile => const _Painted(MilePainter(), 'A long road to a house 1 mile away'),
      LessonVisual.distanceLadder => const SizeLadder(steps: [
          ('🐞', 'inch', 'tiny'),
          ('📏', 'foot', '12 inches'),
          ('👣', 'yard', '3 feet'),
          ('🛣️', 'mile', 'a long trip'),
        ]),
      LessonVisual.teaspoon => const Equation(result: (Vessel.spoon, '1 teaspoon', 80)),
      LessonVisual.cup => const Equation(
          items: [(Vessel.spoon, 'teaspoon', 34)],
          operator: '➜',
          result: (Vessel.cup, '1 cup', 130),
        ),
      LessonVisual.pint => const Equation(
          items: [(Vessel.cup, '1 cup', 66), (Vessel.cup, '1 cup', 66)],
          result: (Vessel.pint, '1 pint', 96),
        ),
      LessonVisual.quart => const Equation(
          items: [(Vessel.pint, '1 pint', 72), (Vessel.pint, '1 pint', 72)],
          result: (Vessel.quart, '1 quart', 120),
        ),
      LessonVisual.gallon => const Equation(
          items: [(Vessel.quart, '1', 50), (Vessel.quart, '2', 50), (Vessel.quart, '3', 50), (Vessel.quart, '4', 50)],
          result: (Vessel.gallon, '1 gallon', 92),
        ),
      LessonVisual.volumeLadder => const VesselRow([
          (Vessel.spoon, 'teaspoon', 22),
          (Vessel.cup, 'cup', 46),
          (Vessel.pint, 'pint', 60),
          (Vessel.quart, 'quart', 78),
          (Vessel.gallon, 'gallon', 96),
        ]),
      LessonVisual.thermometer => const _Painted(
          ThermometerPainter(level: 60, marks: [
            (92, '⬆️ hotter', Palette.coralShadow),
            (12, '⬇️ colder', Palette.skyDeep),
          ]),
          'A thermometer at 60 degrees. Hotter is up, colder is down.',
        ),
      LessonVisual.hotCold => const Wrap(
          alignment: WrapAlignment.center,
          spacing: 28,
          runSpacing: 12,
          children: [
            _Caption(_Painted(ThermometerPainter(level: 20), 'Thermometer at 20 degrees', height: 200), '❄️ 20 °F, cold!'),
            _Caption(_Painted(ThermometerPainter(level: 90), 'Thermometer at 90 degrees', height: 200), '☀️ 90 °F, hot!'),
          ],
        ),
      LessonVisual.temperatureLandmarks => const _Painted(
          ThermometerPainter(level: 70, marks: [
            (90, '🏖️ 90 °F beach day', Palette.coralShadow),
            (70, '🌷 70 °F just right', Palette.mintShadow),
            (50, '🧥 50 °F jacket', Palette.lilac),
            (32, '🧊 32 °F ice!', Palette.skyDeep),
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
    if (height != null) return SizedBox(height: height, width: height! * ratio, child: paint);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 300),
      child: AspectRatio(aspectRatio: ratio, child: paint),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.child, this.caption);
  final Widget child;
  final String caption;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        child,
        const SizedBox(height: 6),
        Text(caption, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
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

void drawLadybug(Canvas canvas, double x1, double x2, double cy) {
  final w = x2 - x1, rx = w * 0.4, ry = w * 0.32, cx = x2 - rx;
  canvas.drawCircle(Offset(x1 + w * 0.15, cy), w * 0.15, _fill(_ink));
  final body = Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2);
  canvas.drawOval(body, _fill(const Color(0xFFFF5C5C)));
  canvas.drawOval(body, _stroke);
  canvas.drawLine(Offset(cx - rx, cy), Offset(cx + rx, cy), _stroke);
  for (final (a, b) in const [(-.45, -.45), (.35, -.5), (-.45, .45), (.35, .5), (.75, -.1)]) {
    canvas.drawCircle(Offset(cx + a * rx, cy + b * ry), w * 0.06, _fill(_ink));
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
    drawLadybug(canvas, 20, 110, 38);
    drawRuler(canvas, 3, 90, x: 20, y: 72);
    drawBracket(canvas, 20, 110, 150, '1 inch', below: true);
  }
}

class FootPainter extends ViewBoxPainter {
  const FootPainter();
  @override
  Size get viewBox => const Size(320, 136);
  @override
  void draw(Canvas canvas) {
    drawBracket(canvas, 14, 302, 40, '1 foot = 12 inches');
    drawRuler(canvas, 12, 24, x: 14, y: 52);
  }
}

class YardPainter extends ViewBoxPainter {
  const YardPainter();
  @override
  Size get viewBox => const Size(320, 140);
  @override
  void draw(Canvas canvas) {
    drawBracket(canvas, 14, 302, 40, '1 yard = 3 feet');
    for (var i = 0; i < 3; i++) {
      drawRuler(canvas, 12, 8, x: 14 + i * 96.0, y: 52, labels: false);
      drawLabel(canvas, '1 foot', 14 + i * 96.0 + 48, 124, size: 16);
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
    drawLabel(canvas, '🐰', 10, 180, size: 34, align: TextAlign.left);
    drawLabel(canvas, '🏡', 262, 88, size: 40, align: TextAlign.left);
    drawLabel(canvas, '🌳', 84, 116, size: 26, align: TextAlign.left);
    drawLabel(canvas, '🌳', 224, 160, size: 26, align: TextAlign.left);
    drawLabel(canvas, '🌼', 150, 104, size: 20, align: TextAlign.left);
    drawLabel(canvas, '1 mile ≈ 20 minutes of walking', 160, 40, size: 20, color: Palette.skyDeep);
  }
}

class SizeLadder extends StatelessWidget {
  const SizeLadder({super.key, required this.steps});
  final List<(String emoji, String name, String note)> steps;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 6,
      runSpacing: 10,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const Padding(
            padding: EdgeInsets.only(bottom: 34),
            child: Text('➜', style: TextStyle(fontSize: 22, color: Palette.coral)),
          ),
          Column(mainAxisSize: MainAxisSize.min, children: [
            ExcludeSemantics(child: Text(steps[i].$1, style: TextStyle(fontSize: 26.0 + i * 9))),
            Text(steps[i].$2, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            Text(steps[i].$3, style: const TextStyle(fontSize: 14, color: Palette.softInk)),
          ]),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Volume

enum Vessel { spoon, cup, pint, quart, gallon }

class VesselPainter extends ViewBoxPainter {
  const VesselPainter(this.vessel);
  final Vessel vessel;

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
  bool shouldRepaint(VesselPainter oldDelegate) => oldDelegate.vessel != vessel;

  void _both(Canvas c, RRect r, Color fill) {
    c.drawRRect(r, _fill(fill));
    c.drawRRect(r, _stroke);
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
        c.drawPath(Path()
          ..moveTo(16.5, 40)
          ..lineTo(73.5, 40)
          ..lineTo(70, 94)
          ..lineTo(20, 94)
          ..close(), _fill(Palette.lemon));
        c.drawPath(body, _stroke);
        final mark = Paint()
          ..color = _ink
          ..strokeWidth = 2;
        for (final y in [30.0, 50.0, 70.0]) {
          c.drawLine(Offset(22, y), Offset(34, y), mark);
        }
      case Vessel.pint:
        _both(c, rr(14, 20, 72, 96, 14), Colors.white);
        c.drawRRect(rr(17, 38, 66, 75, 11), _fill(Palette.lemon));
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
        _both(c, rr(18, 40, 64, 106, 0), Palette.lemon);
        c.drawCircle(const Offset(50, 90), 17, _fill(Colors.white));
        c.drawCircle(const Offset(50, 90), 17, _stroke);
        drawLabel(c, '🍋', 50, 99, size: 20);
      case Vessel.gallon:
        _handle(c, Path()
          ..moveTo(82, 26)
          ..lineTo(118, 26)
          ..quadraticBezierTo(134, 26, 134, 42)
          ..lineTo(134, 56), 15);
        _both(c, rr(30, 16, 44, 30, 6), Colors.white);
        _both(c, rr(10, 40, 130, 126, 24), Colors.white);
        c.drawRRect(rr(14, 66, 122, 96, 20), _fill(Palette.lemon));
        _both(c, rr(26, 5, 52, 16, 5), Palette.coral);
    }
  }
}

class VesselView extends StatelessWidget {
  const VesselView(this.vessel, {super.key, required this.height});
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
        child: CustomPaint(painter: VesselPainter(vessel)),
      ),
    );
  }
}

typedef VesselItem = (Vessel vessel, String caption, double height);

Widget _vesselFigure(VesselItem item, {double captionSize = 17}) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        VesselView(item.$1, height: item.$3),
        const SizedBox(height: 6),
        Text(item.$2, style: TextStyle(fontSize: captionSize, fontWeight: FontWeight.w800)),
      ],
    );

/// "cup + cup = pint", laid out with containers side by side.
class Equation extends StatelessWidget {
  const Equation({super.key, this.items = const [], required this.result, this.operator = '+'});
  final List<VesselItem> items;
  final VesselItem result;
  final String operator;

  @override
  Widget build(BuildContext context) {
    Widget op(String s) => Padding(
          padding: const EdgeInsets.only(bottom: 30),
          child: Text(s, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Palette.coral)),
        );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < items.length; i++) ...[if (i > 0) op(operator), _vesselFigure(items[i])],
        if (items.isNotEmpty) op(operator == '+' ? '=' : operator),
        _vesselFigure(result),
      ],
    );
  }
}

class VesselRow extends StatelessWidget {
  const VesselRow(this.items, {super.key});
  final List<VesselItem> items;

  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [for (final it in items) _vesselFigure(it, captionSize: 15)],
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
      drawLabel(c, label, 146, y + 6, size: 17, color: color, align: TextAlign.left);
    }
  }

  @override
  bool shouldRepaint(ThermometerPainter oldDelegate) => oldDelegate.level != level || oldDelegate.marks != marks;
}
