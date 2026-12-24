import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';

/// Where every piece of art lives.
abstract final class Art {
  static const _dir = 'assets/art';
  static const mapGround = '$_dir/map_ground.jpg';
  static const picnicScene = '$_dir/picnic_scene.jpg';

  static String pic(Pic pic) => '$_dir/${switch (pic) {
        Pic.bottleCap => 'bottle_cap',
        Pic.spilledBag => 'spilled_bag',
        _ => pic.name,
      }}.png';

  static String backdrop(Backdrop place, {required bool wide}) => '$_dir/bg_${place.name}_${wide ? 'wide' : 'tall'}.jpg';
}

/// The scenes behind the game. Each has a tall and a wide version.
enum Backdrop { home, distance, volume, temperature, picnic }

/// A picture of one thing, in a square box.
class Picture extends StatelessWidget {
  const Picture(this.pic, {super.key});
  final Pic pic;

  @override
  Widget build(BuildContext context) => FittedBox(
        child: Image.asset(
          Art.pic(pic),
          width: 100,
          height: 100,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      );
}

/// All of Biscuit's friends at the picnic.
class PicnicScene extends StatelessWidget {
  const PicnicScene({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          Art.picnicScene,
          width: 375,
          height: 300,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          semanticLabel: "Biscuit's friends Turtle, Fox, Bear and Hedgehog around the picnic basket",
        ),
      );
}
