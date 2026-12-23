import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';

abstract final class Palette {
  static const cream = Color(0xFFFFF8EC);
  static const ink = Color(0xFF3B3355);
  static const softInk = Color(0xFF6E6690);
  static const sky = Color(0xFF7EC8F2);
  static const skyDeep = Color(0xFF3E9BD6);
  static const skyShadow = Color(0xFF2B78AC);
  static const coral = Color(0xFFFF8A80);
  static const coralShadow = Color(0xFFE0645A);
  static const sun = Color(0xFFFFD25E);
  static const lemon = Color(0xFFFFE066);
  static const mint = Color(0xFF7FD8B4);
  static const mintDeep = Color(0xFF3FB487);
  static const mintShadow = Color(0xFF2C8C67);
  static const line = Color(0xFFE6E0F5);
  static const lilac = Color(0xFF8A6BC9);
  static const card = Colors.white;
}

/// Flat backgrounds away from the three stops, which bring their own color.
const kHomeColor = Color(0xFF8FD3F4);
const kPicnicColor = Color(0xFF9BE0AC);

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: Palette.coral, surface: Palette.cream),
      scaffoldBackgroundColor: Palette.cream,
      textTheme: const TextTheme().apply(bodyColor: Palette.ink, displayColor: Palette.ink),
    );

/// Gives every screen the controller, and whether to animate. Widgets that
/// read it rebuild whenever the game changes. Tests turn animation off so
/// frames settle; the device's reduce-motion setting does too.
class GameScope extends InheritedNotifier<GameController> {
  const GameScope({super.key, required GameController controller, required this.animate, required super.child})
      : super(notifier: controller);

  GameController get controller => notifier!;
  final bool animate;

  static GameScope of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<GameScope>()!;

  static bool animationsOn(BuildContext context) =>
      of(context).animate && !MediaQuery.of(context).disableAnimations;

  @override
  bool updateShouldNotify(GameScope oldWidget) => super.updateShouldNotify(oldWidget) || animate != oldWidget.animate;
}

const kCardRadius = 32.0;
