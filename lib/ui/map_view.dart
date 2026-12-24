import 'package:material_ui/material_ui.dart';

import '../content/models.dart';
import 'stage.dart';
import 'theme.dart';
import 'visuals/lesson_visuals.dart';
import 'visuals/pictures.dart';

/// Puddle Hollow: a path winding past the three stops to the picnic.
class MapView extends StatelessWidget {
  const MapView({super.key});

  /// Where each stop sits, as fractions of the map.
  static const _tall = [Offset(.24, .84), Offset(.74, .62), Offset(.27, .38), Offset(.73, .16)];
  static const _wide = [Offset(.12, .62), Offset(.37, .34), Offset(.63, .64), Offset(.88, .36)];

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    return LayoutBuilder(builder: (context, box) {
      final size = box.biggest;
      final wide = size.width > size.height * 1.5;
      final spots = [for (final p in wide ? _wide : _tall) Offset(p.dx * size.width, p.dy * size.height)];
      final d = (size.height * (wide ? .42 : .2)).clamp(56.0, 116.0);
      return ClipRRect(
        borderRadius: BorderRadius.circular(kCardRadius),
        child: Stack(children: [
          Positioned.fill(
            child: Image.asset(Art.mapGround, fit: BoxFit.cover, filterQuality: FilterQuality.medium, excludeFromSemantics: true),
          ),
          Positioned.fill(child: CustomPaint(painter: _LandPainter(spots, d))),
          for (var i = 0; i < game.chapters.length; i++)
            _place(
              spots[i],
              d,
              key: Key('stop-$i'),
              pic: game.chapters[i].toolPic,
              color: Color(game.chapters[i].color),
              label: game.chapters[i].title,
              done: game.isCompleted(i),
              open: game.isUnlocked(i),
              glowing: i == game.nextChapterIndex,
              onTap: () => game.openChapter(i),
            ),
          _place(
            spots.last,
            d,
            key: const Key('picnic'),
            pic: Pic.basket,
            color: const Color(0xFFFFB3C1),
            label: 'The picnic',
            done: false,
            open: game.allDone,
            glowing: game.allDone,
            onTap: game.openPicnic,
          ),
        ]),
      );
    });
  }

  Widget _place(
    Offset at,
    double d, {
    required Key key,
    required Pic pic,
    required Color color,
    required String label,
    required bool done,
    required bool open,
    required bool glowing,
    required VoidCallback onTap,
  }) {
    Widget circle = Container(
      width: d,
      height: d,
      padding: EdgeInsets.all(d * .17),
      decoration: BoxDecoration(
        color: open ? color : const Color(0xFFDDE5DC),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: glowing ? d * .08 : d * .05),
      ),
      child: Opacity(opacity: open ? 1 : .35, child: Picture(pic)),
    );
    if (glowing) circle = Pulse(child: circle);
    return Positioned(
      left: at.dx - d / 2,
      top: at.dy - d / 2,
      child: Semantics(
        key: key,
        button: true,
        enabled: open,
        label: '$label. ${done ? 'Finished!' : open ? 'Tap to play.' : 'Locked.'}',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Stack(clipBehavior: Clip.none, children: [
            circle,
            if (done || !open)
              Positioned(
                right: -d * .06,
                bottom: -d * .04,
                child: CircleAvatar(
                  radius: d * .19,
                  backgroundColor: Colors.white,
                  child: Icon(done ? Icons.star_rounded : Icons.lock_rounded,
                      size: d * (done ? .34 : .22), color: done ? const Color(0xFFF2B01E) : Palette.softInk),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Everything on the grass that has to line up with the stops.
class _LandPainter extends CustomPainter {
  const _LandPainter(this.spots, this.d);
  final List<Offset> spots;
  final double d;

  @override
  void paint(Canvas canvas, Size size) {
    Paint p(Color c) => Paint()..color = c;
    // Weather Hill and Lemonade Lake sit behind their stops.
    canvas.drawOval(
      Rect.fromCenter(center: spots[2] + Offset(0, d * .55), width: d * 2.5, height: d * 1.7),
      p(const Color(0xFF9DDAA0)),
    );
    canvas.drawOval(Rect.fromCenter(center: spots[1] + Offset(d * .1, d * .2), width: d * 2.3, height: d * 1.45), p(const Color(0xFFFFEE9A)));

    final path = Path()..moveTo(spots.first.dx, spots.first.dy);
    for (var i = 1; i < spots.length; i++) {
      final a = spots[i - 1], b = spots[i];
      if (size.width > size.height * 1.5) {
        final mid = (a.dx + b.dx) / 2;
        path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
      } else {
        final mid = (a.dy + b.dy) / 2;
        path.cubicTo(a.dx, mid, b.dx, mid, b.dx, b.dy);
      }
    }
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, line(const Color(0xFFFFF3D9), d * .3));
    for (final m in path.computeMetrics()) {
      for (var at = 0.0; at < m.length; at += d * .26) {
        canvas.drawPath(m.extractPath(at, at + d * .1), line(const Color(0xFFE8CF9F), d * .045));
      }
    }
    for (final t in const [Offset(.55, .93), Offset(.9, .84), Offset(.07, .6), Offset(.52, .1), Offset(.12, .14), Offset(.93, .38)]) {
      drawTree(canvas, t.dx * size.width, t.dy * size.height + 12);
    }
  }

  @override
  bool shouldRepaint(_LandPainter oldDelegate) => oldDelegate.d != d || oldDelegate.spots.first != spots.first;
}
