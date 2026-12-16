import 'package:material_ui/material_ui.dart';

import 'game/game_controller.dart';
import 'services/narrator.dart';
import 'services/sfx.dart';
import 'ui/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = GameController(narrator: DeviceNarrator(), sfx: AssetSfx());
  runApp(BiscuitApp(controller: controller));
}
