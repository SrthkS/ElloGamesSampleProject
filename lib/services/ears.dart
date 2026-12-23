import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Listens for one short answer at a time. An interface so tests can swap in
/// a fake child.
abstract class Ears {
  /// Calls [onHeard] once with what was said ('' for silence), or
  /// [onUnavailable] if there is no microphone or speech recognition.
  /// [phrases] are the answers to expect.
  void listen({
    required List<String> phrases,
    required void Function(String heard) onHeard,
    required void Function() onUnavailable,
  });

  /// Stops listening without reporting anything.
  void stop();
}

/// The device's own speech recognition.
///
/// On phones it only runs on the device, so a child's voice is never sent
/// anywhere; a phone that can't do that falls back to tapping. Browsers may
/// use an online service, so the web version is for testing.
class DeviceEars implements Ears {
  final _speech = SpeechToText();
  int _session = 0;
  Timer? _settle;
  String _heard = '';
  void Function(String)? _onHeard;
  void Function()? _onUnavailable;

  /// How long to wait after the last word before taking it as the answer.
  static const _pause = Duration(milliseconds: 1100);
  static const _tooLong = Duration(seconds: 9);

  @override
  void listen({
    required List<String> phrases,
    required void Function(String heard) onHeard,
    required void Function() onUnavailable,
  }) {
    stop();
    _heard = '';
    _onHeard = onHeard;
    _onUnavailable = onUnavailable;
    _start(_session, phrases);
  }

  Future<void> _start(int session, List<String> phrases) async {
    try {
      final ready = await _speech.initialize(
        onError: (e) => _noAnswer.contains(e.errorMsg) ? _finish() : _unavailable(),
        onStatus: (s) {
          if (s == SpeechToText.doneStatus) _finish();
        },
      );
      if (session != _session) return;
      if (!ready) return _unavailable();
      _settle = Timer(_tooLong, _finish);
      await _speech.listen(
        onResult: (r) {
          if (session != _session) return;
          _heard = r.recognizedWords;
          if (r.finalResult) return _finish();
          _settle?.cancel();
          _settle = Timer(_pause, _finish);
        },
        listenOptions: SpeechListenOptions(
          onDevice: !kIsWeb,
          localeId: kIsWeb ? 'en-US' : 'en_US',
          contextualPhrases: phrases,
        ),
      );
    } catch (_) {
      if (session == _session) _unavailable();
    }
  }

  /// Errors that only mean nobody said anything clear.
  static const _noAnswer = {
    'no-speech', 'aborted', 'error_no_match', 'error_speech_timeout', 'error_retry', 'error_busy', //
  };

  void _finish() {
    final report = _onHeard;
    final heard = _heard;
    stop();
    report?.call(heard);
  }

  void _unavailable() {
    final report = _onUnavailable;
    stop();
    report?.call();
  }

  @override
  void stop() {
    final wasListening = _onHeard != null;
    _session++;
    _settle?.cancel();
    _onHeard = null;
    _onUnavailable = null;
    if (wasListening) _speech.cancel().catchError((_) {});
  }
}
