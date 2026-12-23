import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Falling paper confetti that plays each time [burst] changes.
class Confetti extends StatefulWidget {
  const Confetti({super.key, required this.burst, this.count = 28});
  final int burst;
  final int count;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  static const _colors = [Palette.sun, Palette.coral, Palette.mint, Palette.lilac, Palette.skyDeep, Colors.white];
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  final _random = Random();
  List<(double x, double speed, double spin, Color color)> _pieces = const [];

  @override
  void didUpdateWidget(Confetti old) {
    super.didUpdateWidget(old);
    if (widget.burst != old.burst && widget.burst > 0 && GameScope.animationsOn(context)) {
      _pieces = [
        for (var i = 0; i < widget.count; i++)
          (_random.nextDouble(), 0.6 + _random.nextDouble() * 0.6, _random.nextDouble() * 6, _colors[_random.nextInt(_colors.length)]),
      ];
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            if (!_c.isAnimating) return const SizedBox.shrink();
            return LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  for (final (x, speed, spin, color) in _pieces)
                    Positioned(
                      left: x * (box.maxWidth - 30),
                      top: -40 + (box.maxHeight + 80) * (_c.value * speed).clamp(0.0, 1.0),
                      child: Transform.rotate(
                        angle: spin * _c.value * pi,
                        child: Container(
                          width: 12,
                          height: 20,
                          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
