import 'package:flutter_tts/flutter_tts.dart';

/// Reads text aloud. Kept behind an interface so the game logic can be tested
/// without a speech engine, and so a recorded-voice version can replace it.
abstract class Narrator {
  Future<void> speak(String text);
  Future<void> stop();
}

final _emoji = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2190}-\u{21FF}\u{2300}-\u{23FF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{20E3}]',
  unicode: true,
);

/// Turns on-screen text into words that a speech engine reads naturally:
/// drops `**bold**` markers and emoji, and says °F and ≈ as words.
String speechText(String text) => text
    .replaceAll('**', '')
    .replaceAll(_emoji, '')
    .replaceAll(RegExp(r'\s*°F'), ' degrees Fahrenheit')
    .replaceAll('≈', ' about ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The device's built-in text-to-speech voice.
class DeviceNarrator implements Narrator {
  DeviceNarrator() {
    // A slower, slightly higher voice is easier for young children to follow.
    _tts
      ..setLanguage('en-US')
      ..setSpeechRate(0.42)
      ..setPitch(1.2);
  }

  final FlutterTts _tts = FlutterTts();

  @override
  Future<void> speak(String text) async {
    try {
      await _tts.stop();
      await _tts.speak(speechText(text));
    } catch (_) {
      // Speech is a nice-to-have; the game must keep working without it.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
