import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/game_controller.dart';
import '../../services/mouth.dart';
import '../theme.dart';

/// Everything about Biscuit that moves. The painter draws exactly this.
class BiscuitPose {
  double mouthWidth = 34, mouthOpen = 0, smile = 1;

  /// 1 is wide open, 0 is shut.
  double eyes = 1;

  /// Where she looks, from -1 to 1 each way.
  Offset gaze = Offset.zero;

  /// Up is positive.
  double hop = 0;

  /// Above 1 is tall and thin, below 1 is short and wide.
  double stretch = 1;
  double tilt = 0;

  /// 0 is relaxed; 1 is pricked up to listen.
  double ears = 0;
  double earSwing = 0;
}

/// Mouth sizes for each shape: width, how far open, and how much of a smile.
(double, double, double) _mouthShape(Mouth m) => switch (m) {
      Mouth.rest => (34, 0, 1),
      Mouth.closed => (28, 0, .15),
      Mouth.soft => (32, 9, .6),
      Mouth.ah => (38, 36, .5),
      Mouth.eh => (42, 22, .7),
      Mouth.ee => (54, 13, 1),
      Mouth.oh => (28, 34, 0),
      Mouth.oo => (17, 19, 0),
    };

/// Biscuit: a plain blob with two ears, always at the bottom of the screen.
/// All of her character is in how she moves.
class Biscuit extends StatefulWidget {
  const Biscuit({super.key});

  @override
  State<Biscuit> createState() => _BiscuitState();
}

class _BiscuitState extends State<Biscuit> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier(0);
  final _pose = BiscuitPose();
  final _random = math.Random();
  late GameController _game;
  bool _calmMotion = false;

  double _time = 0, _moodSince = 0, _nextBlink = 2;
  double _earSpeed = 0;
  Mood _mood = Mood.calm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = GameScope.of(context);
    _game = scope.controller;
    _calmMotion = MediaQuery.disableAnimationsOf(context);
    if (scope.animate && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final now = elapsed.inMicroseconds / 1e6;
    final dt = (now - _time).clamp(0.0, .05);
    _time = now;
    if (_game.mood != _mood) {
      _mood = _game.mood;
      _moodSince = now;
    }
    final since = now - _moodSince;

    // Eases a value toward its target; a higher speed is snappier.
    double ease(double from, double to, double speed) => lerpDouble(from, to, 1 - math.exp(-dt * speed))!;

    final mouth = _game.mouth;
    final (width, open, smile) = _mouthShape(mouth);
    final grin = _mood == Mood.happy && mouth == Mouth.rest;
    // Lips snap shut for M, B and P, which are over in a blink.
    final speed = mouth == Mouth.closed ? 70.0 : 26.0;
    _pose
      ..mouthWidth = ease(_pose.mouthWidth, grin ? 50 : width, speed)
      ..mouthOpen = ease(_pose.mouthOpen, grin ? 16 : open, speed)
      ..smile = ease(_pose.smile, smile, mouth == Mouth.closed ? speed : 18);

    if (now > _nextBlink + .16) _nextBlink = now + 1.8 + _random.nextDouble() * 3;
    final blink = now < _nextBlink ? 1.0 : (((now - _nextBlink) / .08) - 1).abs().clamp(.06, 1.0);
    _pose.eyes = blink;

    final target = _lookAt();
    _pose.gaze = Offset(ease(_pose.gaze.dx, target.dx, 9), ease(_pose.gaze.dy, target.dy, 9));

    var hop = 0.0, stretch = 1 + .012 * math.sin(now * 2.1), tilt = .012 * math.sin(now * 1.3), ears = 0.0;
    if (_game.talking) stretch += _pose.mouthOpen * .0009;
    switch (_mood) {
      case Mood.happy when since < 1.65:
        // Three bounces, each lower than the last: squash, stretch, land.
        final beat = since / .55, phase = beat % 1, size = 1 - beat.floor() * .28;
        hop = math.sin(phase * math.pi) * 44 * size;
        stretch = 1 + (phase < .12 || phase > .9 ? -.09 : .06) * size;
        ears = .6;
      case Mood.listening:
        tilt = .075 + .012 * math.sin(now * 2);
        ears = 1;
        stretch += .02;
      case Mood.encouraging:
        tilt = .06 * math.sin(since * 2.6) * math.exp(-since * .25);
      case _:
        break;
    }
    if (_calmMotion) {
      hop = 0;
      tilt = 0;
      stretch = 1;
    }
    final lastHop = _pose.hop;
    _pose
      ..hop = ease(_pose.hop, hop, 40)
      ..stretch = ease(_pose.stretch, stretch, 22)
      ..tilt = ease(_pose.tilt, tilt, 7)
      ..ears = ease(_pose.ears, ears, 10);

    // The ears trail behind the body on a loose spring.
    final push = (_pose.hop - lastHop) * -.9 + math.sin(now * 1.1) * .04;
    _earSpeed += (-_pose.earSwing * 120 - _earSpeed * 9 + (_calmMotion ? 0 : push * 40)) * dt;
    _pose.earSwing = (_pose.earSwing + _earSpeed * dt).clamp(-.3, .3);
    _frame.value++;
  }

  Offset _lookAt() {
    final spoken = _game.spokenOption;
    if (spoken != null) return Offset(-.25, -1 + spoken * .22);
    return switch (_game.screen) {
      GameScreen.lesson || GameScreen.map => const Offset(0, -.8),
      GameScreen.story when _game.story[_game.storyPage].pic != null => Offset(.2 * math.sin(_time * .7), -.6),
      GameScreen.question when _mood == Mood.encouraging => const Offset(0, -.2),
      _ => Offset(.25 * math.sin(_time * .5), 0),
    };
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: BiscuitPainter(_pose, repaint: _frame),
        size: Size.infinite,
      );
}

class BiscuitPainter extends CustomPainter {
  BiscuitPainter(this.pose, {super.repaint});
  final BiscuitPose pose;

  static const _pink = Color(0xFFFFC4CF);
  static const _shade = Color(0xFFEFE8F7);

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn in a 260 x 330 box standing on the bottom edge.
    final scale = math.min(size.width / 260, size.height / 330);
    canvas.translate(size.width / 2, size.height);
    canvas.scale(scale);
    canvas.translate(0, -pose.hop);
    canvas.rotate(pose.tilt);
    canvas.scale(1 / pose.stretch, pose.stretch);

    Paint fill(Color c) => Paint()..color = c;
    final ink = fill(Palette.ink);

    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(side * 44, -206);
      canvas.rotate(side * lerpDouble(.2, .03, pose.ears)! + side * pose.earSwing);
      final long = 104 + pose.ears * 12;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(-23, -long, 23, 40), const Radius.circular(23)),
        fill(Colors.white),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTRB(-11, -long + 14, 11, 20), const Radius.circular(11)),
        fill(_pink),
      );
      canvas.restore();
    }

    // The body carries on below the edge, so hopping never shows a gap.
    final body = Path()
      ..moveTo(-104, 90)
      ..lineTo(-104, -96)
      ..cubicTo(-104, -186, -58, -226, 0, -226)
      ..cubicTo(58, -226, 104, -186, 104, -96)
      ..lineTo(104, 90)
      ..close();
    canvas.drawPath(body, fill(Colors.white));
    canvas.save();
    canvas.clipPath(body);
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, 26), width: 150, height: 120), fill(_shade));
    canvas.restore();

    // Face, shifted a little with her gaze so the head seems to turn.
    canvas.translate(pose.gaze.dx * 9, pose.gaze.dy * 9);
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(side * 64, -112), width: 30, height: 19), fill(_pink));
      canvas.save();
      canvas.translate(side * 40, -142);
      canvas.scale(1, pose.eyes);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 23, height: 31), ink);
      canvas.drawCircle(Offset(4 + pose.gaze.dx * 3, -7 + pose.gaze.dy * 3), 5, fill(Colors.white));
      canvas.restore();
    }
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -122), width: 17, height: 11), fill(Palette.coral));
    _paintMouth(canvas);
  }

  void _paintMouth(Canvas canvas) {
    final w = pose.mouthWidth / 2, open = pose.mouthOpen;
    const top = -106.0;
    // One outline does it all: a smile when shut, a round hole for "oh".
    final corner = top + 2 + open * .32 * (1 - pose.smile);
    final upper = top + pose.smile * 7 * (open < 6 ? 1 : .3) - (1 - pose.smile) * open * .12;
    final lower = math.max(upper, top + open * 1.32 + pose.smile * 5);
    final mouth = Path()
      ..moveTo(-w, corner)
      ..cubicTo(-w * .6, upper, w * .6, upper, w, corner)
      ..cubicTo(w * .98, lower, -w * .98, lower, -w, corner)
      ..close();
    if (open > 3) {
      canvas.drawPath(mouth, Paint()..color = const Color(0xFF7A2E4A));
      canvas.save();
      canvas.clipPath(mouth);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, top + open * 1.05 + 4), width: w * 1.5, height: math.max(8, open * .6)),
        Paint()..color = Palette.coral,
      );
      canvas.restore();
    }
    canvas.drawPath(
      mouth,
      Paint()
        ..color = Palette.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(BiscuitPainter oldDelegate) => oldDelegate.pose != pose;
}
