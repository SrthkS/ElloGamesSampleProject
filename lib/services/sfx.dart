import 'package:audioplayers/audioplayers.dart';

enum Sound { tap, yay, oops, star }

/// Plays short sound effects. An interface so tests can swap in a fake.
abstract class Sfx {
  void play(Sound sound);
}

/// Plays the bundled WAV files in assets/sfx/.
class AssetSfx implements Sfx {
  final Map<Sound, AudioPlayer> _players = {};

  @override
  void play(Sound sound) {
    try {
      final player = _players.putIfAbsent(sound, () => AudioPlayer()..setReleaseMode(ReleaseMode.stop));
      player.stop().then((_) => player.play(AssetSource('sfx/${sound.name}.wav'))).catchError((_) {});
    } catch (_) {
      // Sound effects are optional; never let them break the game.
    }
  }
}
