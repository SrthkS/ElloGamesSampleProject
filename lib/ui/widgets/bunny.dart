import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

enum BunnyMood { bounce, cheer, think }

/// Biscuit, the game's original bunny character, drawn in code.
class Bunny extends StatefulWidget {
  const Bunny({super.key, this.mood = BunnyMood.bounce, this.size = 170});
  final BunnyMood mood;
  final double size;

  @override
  State<Bunny> createState() => _BunnyState();
}

class _BunnyState extends State<Bunny> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: _duration);

  Duration get _duration => switch (widget.mood) {
        BunnyMood.bounce => const Duration(milliseconds: 1600),
        BunnyMood.cheer => const Duration(milliseconds: 600),
        BunnyMood.think => const Duration(milliseconds: 1800),
      };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!GameScope.animationsOn(context)) {
      _c.stop();
    } else if (widget.mood == BunnyMood.cheer) {
      _c.repeat(count: 3);
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.size,
        height: widget.size * 225 / 200,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final wave = math.sin(_c.value * 2 * math.pi);
            final t = Matrix4.identity();
            switch (widget.mood) {
              case BunnyMood.bounce:
                t.translateByDouble(0, -4 - 4 * wave, 0, 1);
              case BunnyMood.cheer:
                t.translateByDouble(0, -22 * math.sin(_c.value * math.pi), 0, 1);
              case BunnyMood.think:
                t.rotateZ(0.07 * wave);
            }
            return Transform(transform: t, alignment: Alignment.bottomCenter, child: child);
          },
          child: CustomPaint(painter: BunnyPainter(thinking: widget.mood == BunnyMood.think)),
        ),
      ),
    );
  }
}

class BunnyPainter extends CustomPainter {
  BunnyPainter({this.thinking = false});
  final bool thinking;

  static const _outline = Color(0xFFE8DDF5);
  static const _pink = Color(0xFFFFC9D3);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    final fill = Paint()..color = Colors.white;
    final line = Paint()
      ..color = _outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final pink = Paint()..color = _pink;
    final ink = Paint()..color = Palette.ink;
    final coral = Paint()..color = Palette.coral;

    void oval(double cx, double cy, double rx, double ry, Paint p, {double rot = 0}) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rot * math.pi / 180);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2), p);
      canvas.restore();
    }

    // Shadow
    oval(100, 218, 58, 7, Paint()..color = const Color(0x1F3B3355));
    // Ears
    for (final (x, rot) in [(70.0, -10.0), (130.0, 12.0)]) {
      oval(x, 48, 18, 46, fill, rot: rot);
      oval(x, 48, 18, 46, line, rot: rot);
      oval(x, 52, 8, 32, pink, rot: rot);
    }
    // Body
    oval(100, 182, 50, 38, fill);
    oval(100, 182, 50, 38, line);
    oval(100, 188, 28, 22, Paint()..color = const Color(0xFFFFF3E6));
    // Scarf
    canvas.drawPath(
      Path()
        ..moveTo(58, 150)
        ..quadraticBezierTo(100, 172, 142, 150)
        ..lineTo(138, 164)
        ..quadraticBezierTo(100, 182, 62, 164)
        ..close(),
      coral,
    );
    canvas.save();
    canvas.translate(127, 170);
    canvas.rotate(-12 * math.pi / 180);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-7, -14, 14, 30), const Radius.circular(6)), coral);
    canvas.restore();
    // Head
    canvas.drawCircle(const Offset(100, 112), 50, fill);
    canvas.drawCircle(const Offset(100, 112), 50, line);
    // Eyes
    oval(80, 106, 7, 9, ink);
    oval(120, 106, 7, 9, ink);
    canvas.drawCircle(const Offset(82.5, 102.5), 2.6, fill);
    canvas.drawCircle(const Offset(122.5, 102.5), 2.6, fill);
    // Cheeks
    oval(68, 124, 9, 6, pink);
    oval(132, 124, 9, 6, pink);
    // Nose
    canvas.drawPath(Path()
      ..moveTo(95, 118)
      ..lineTo(105, 118)
      ..lineTo(100, 124)
      ..close(), coral);
    // Mouth
    final mouth = Paint()
      ..color = Palette.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    if (thinking) {
      canvas.drawPath(Path()
        ..moveTo(88, 132)
        ..quadraticBezierTo(100, 128, 112, 132), mouth);
    } else {
      final smile = Path()
        ..moveTo(86, 128)
        ..quadraticBezierTo(100, 144, 114, 128);
      canvas.drawPath(smile, coral);
      canvas.drawPath(smile, mouth);
    }
    // Paws
    for (final x in [64.0, 136.0]) {
      oval(x, 176, 12, 10, fill);
      oval(x, 176, 12, 10, line);
    }
  }

  @override
  bool shouldRepaint(BunnyPainter old) => old.thinking != thinking;
}
