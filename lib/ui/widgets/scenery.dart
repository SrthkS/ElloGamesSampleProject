import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../visuals/pictures.dart';

/// The scene behind everything. It stands on the bottom edge, like Biscuit,
/// and fades from one place to the next over [color].
class Scenery extends StatefulWidget {
  const Scenery({super.key, required this.place, required this.color, required this.fade});
  final Backdrop place;

  /// Shown until the scene has loaded.
  final Color color;
  final Duration fade;

  @override
  State<Scenery> createState() => _SceneryState();
}

class _SceneryState extends State<Scenery> {
  bool? _wide;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    final wide = size.width > size.height;
    if (wide == _wide) return;
    final first = _wide == null;
    _wide = wide;
    // Load the art ahead of time, so nothing pops in while Biscuit talks.
    for (final asset in [
      for (final place in Backdrop.values) Art.backdrop(place, wide: wide),
      if (first) ...[for (final pic in Pic.values) Art.pic(pic), Art.mapGround, Art.picnicScene],
    ]) {
      precacheImage(AssetImage(asset), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asset = Art.backdrop(widget.place, wide: _wide!);
    return AnimatedContainer(
      duration: widget.fade,
      color: widget.color,
      child: AnimatedSwitcher(
        duration: widget.fade,
        layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: Image.asset(
          asset,
          key: ValueKey(asset),
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
