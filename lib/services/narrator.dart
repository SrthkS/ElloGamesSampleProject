import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../content/narration.dart';
import 'mouth.dart';

/// Reads lines aloud, one after another. Kept behind an interface so the game
/// logic can be tested without any audio.
abstract class Narrator {
  /// Speaks [lines] in order, replacing anything still being said. [onLine]
  /// is called as each line starts, and [onDone] after the last one. Neither
  /// is called again once another [speak] or [stop] takes over.
  Future<void> speak(List<String> lines, {void Function(int index)? onLine, void Function()? onDone});
  Future<void> stop();

  /// The mouth shape for the sound being made right now.
  Mouth get mouth;
}

/// How long a line should take, with room to spare. If a voice never reports
/// that it finished, the game carries on after this.
Duration _patience(String text) => Duration(milliseconds: 4000 + estimateCharMs('$text ').last * 2);

/// The device's built-in text-to-speech voice.
class DeviceNarrator implements Narrator {
  DeviceNarrator() {
    // A slower, slightly higher voice is easier for young children to follow.
    // Browsers count 1.0 as normal speed; phones count 0.5.
    _tts
      ..setLanguage('en-US')
      ..setSpeechRate(kIsWeb ? 0.9 : 0.42)
      ..setPitch(1.2)
      ..setStartHandler(() {
        _started = true;
        _track.start(_line);
      })
      ..setProgressHandler((_, start, _, _) => _track.syncTo(start))
      ..setCompletionHandler(_ended)
      ..setCancelHandler(_ended)
      ..setErrorHandler((_) => _ended());
  }

  final FlutterTts _tts = FlutterTts();
  final _track = MouthTrack();
  String _line = '';

  /// Whether the current line is audible, so a late "finished" from the line
  /// before it isn't mistaken for this one.
  bool _started = false;
  Completer<void>? _finished;
  int _request = 0;

  @override
  Mouth get mouth => _track.now;

  void _ended() {
    if (!_started) return;
    _started = false;
    _track.stop();
    if (_finished?.isCompleted == false) _finished!.complete();
  }

  @override
  Future<void> speak(List<String> lines, {void Function(int index)? onLine, void Function()? onDone}) async {
    final request = ++_request;
    await _silence();
    for (var i = 0; i < lines.length; i++) {
      if (request != _request) return;
      onLine?.call(i);
      _line = speechText(lines[i]);
      final finished = _finished = Completer<void>();
      try {
        await _tts.speak(_line);
      } catch (_) {
        // Speech is a nice-to-have; the game must keep working without it.
      }
      await finished.future.timeout(_patience(_line), onTimeout: () {});
    }
    if (request == _request) onDone?.call();
  }

  @override
  Future<void> stop() {
    _request++;
    return _silence();
  }

  Future<void> _silence() async {
    final wasSpeaking = _started;
    final finished = _finished;
    _track.stop();
    try {
      await _tts.stop();
    } catch (_) {}
    // Browsers ignore a new line until the old one has reported its end.
    if (wasSpeaking && finished != null && !finished.isCompleted) {
      await finished.future.timeout(const Duration(milliseconds: 250), onTimeout: () {});
    }
    _started = false;
    if (finished?.isCompleted == false) finished!.complete();
  }
}

/// Plays one audio clip at a time.
abstract class ClipPlayer {
  Future<void> play(String asset);
  Future<void> stop();
  Stream<void> get onComplete;
}

class AssetClipPlayer implements ClipPlayer {
  final AudioPlayer _player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);

  @override
  Future<void> play(String asset) => _player.play(AssetSource(asset));

  @override
  Future<void> stop() => _player.stop();

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;
}

/// When each character of a recorded line is spoken.
typedef ClipTiming = ({String text, List<int> ms});

/// The recorded lines, and their timing for the lip-sync.
class VoiceClips {
  const VoiceClips(this.files, [this.timings = const {}]);

  /// What is said -> its file in assets/voice/.
  final Map<String, String> files;
  final Map<String, ClipTiming> timings;
}

Future<VoiceClips> loadVoiceClips() async {
  Future<Map<String, dynamic>> read(String name) async =>
      jsonDecode(await rootBundle.loadString('assets/voice/$name.json')) as Map<String, dynamic>;

  final files = ((await read('manifest'))['clips'] as Map).cast<String, String>();
  try {
    final timings = await read('timings');
    return VoiceClips(files, {
      for (final MapEntry(:key, :value) in timings.entries)
        key: (text: (value as Map)['text'] as String, ms: (value['ms'] as List).cast<int>()),
    });
  } catch (_) {
    return VoiceClips(files); // The mouth falls back to estimated timing.
  }
}

/// Plays the recorded voice. If any line has no recording (say, its text was
/// just edited), [fallback] reads the whole message so voices never mix.
class RecordedNarrator implements Narrator {
  RecordedNarrator({required this.player, required this.fallback, required Future<VoiceClips> clips})
      : _clips = clips.catchError((_) => const VoiceClips({})) {
    player.onComplete.listen((_) => _next());
  }

  final ClipPlayer player;
  final Narrator fallback;
  final Future<VoiceClips> _clips;
  final _track = MouthTrack();

  VoiceClips _loaded = const VoiceClips({});
  List<String> _lines = const [];
  int _index = 0;
  bool _usingFallback = false;
  void Function(int)? _onLine;
  void Function()? _onDone;
  Timer? _watchdog;

  /// Goes up with every request, so an older one still waiting gives up.
  int _request = 0;

  @override
  Mouth get mouth => _usingFallback ? fallback.mouth : _track.now;

  @override
  Future<void> speak(List<String> lines, {void Function(int index)? onLine, void Function()? onDone}) async {
    final request = ++_request;
    await _silence();
    _loaded = await _clips;
    if (request != _request) return;

    final spoken = [for (final line in lines) speechText(line)];
    _usingFallback = !spoken.every(_loaded.files.containsKey);
    if (_usingFallback) return fallback.speak(lines, onLine: onLine, onDone: onDone);
    _lines = spoken;
    _index = 0;
    _onLine = onLine;
    _onDone = onDone;
    await _next();
  }

  @override
  Future<void> stop() {
    _request++;
    return _silence();
  }

  Future<void> _silence() async {
    _watchdog?.cancel();
    _lines = const [];
    _onLine = null;
    _onDone = null;
    _track.stop();
    try {
      await player.stop();
    } catch (_) {}
    await fallback.stop();
  }

  Future<void> _next() async {
    _watchdog?.cancel();
    _track.stop();
    if (_index >= _lines.length) {
      final done = _onDone;
      _onDone = null;
      done?.call();
      return;
    }
    final request = _request;
    final index = _index++;
    final line = _lines[index];
    _onLine?.call(index);
    if (request != _request) return;
    final file = _loaded.files[line]!;
    _watchdog = Timer(_patience(line), _next);
    try {
      await player.play('voice/$file');
    } catch (_) {
      return; // Can't play it: the watchdog moves the game along.
    }
    if (request != _request) return;
    final timing = _loaded.timings[file];
    _track.start(timing?.text ?? line, charMs: timing?.ms);
  }
}
