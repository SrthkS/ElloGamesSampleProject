import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'game/game_controller.dart';
import 'services/ears.dart';
import 'services/narrator.dart';
import 'services/progress.dart';
import 'services/sfx.dart';
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Let sound effects and the voice play together; by default, on Android,
  // each new sound pauses the one before it.
  AudioPlayer.global
      .setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build())
      .catchError((_) {});
  final narrator = RecordedNarrator(player: AssetClipPlayer(), fallback: DeviceNarrator(), clips: loadVoiceClips());
  final store = DeviceProgressStore();
  final controller = GameController(
    narrator: narrator,
    sfx: AssetSfx(),
    ears: DeviceEars(),
    store: store,
    progress: await store.load(),
  );
  runApp(BiscuitApp(controller: controller));
  // Browsers block sound until the first tap, so only the app says hello.
  if (!kIsWeb) controller.readAgain();
}
