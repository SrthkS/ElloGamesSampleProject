import 'dart:async';
import 'dart:io';

import 'package:biscuit_picnic/content/narration.dart';
import 'package:biscuit_picnic/game/game_controller.dart';
import 'package:biscuit_picnic/services/mouth.dart';
import 'package:biscuit_picnic/services/narrator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

class FakeClipPlayer implements ClipPlayer {
  final played = <String>[];
  final _complete = StreamController<void>.broadcast(sync: true);

  void finishClip() => _complete.add(null);

  @override
  Future<void> play(String asset) async => played.add(asset);

  @override
  Future<void> stop() async {}

  @override
  Stream<void> get onComplete => _complete.stream;
}

void main() {
  const clips = VoiceClips(
    {'Yay!': 'yay.mp3', 'It is big.': 'big.mp3', 'Hello.': 'hello.mp3'},
    {'hello.mp3': (text: 'Hello.', ms: [0, 0, 60000, 60000, 60000, 60000])},
  );
  late FakeClipPlayer player;
  late FakeNarrator fallback;
  late RecordedNarrator narrator;

  setUp(() {
    player = FakeClipPlayer();
    fallback = FakeNarrator();
    narrator = RecordedNarrator(player: player, fallback: fallback, clips: Future.value(clips));
  });

  test('plays clips one after another, then goes quiet', () async {
    await narrator.speak(['Yay!', '**It** is big.']);
    expect(player.played, ['voice/yay.mp3']);
    player.finishClip();
    expect(player.played, ['voice/yay.mp3', 'voice/big.mp3']);
    player.finishClip();
    expect(player.played, hasLength(2));
    expect(fallback.spoken, isEmpty);
  });

  test('a new message replaces the old one, even when they arrive together', () async {
    await Future.wait([narrator.speak(['Yay!', 'It is big.']), narrator.speak(['Hello.'])]);
    expect(player.played, ['voice/hello.mp3']);
    player.finishClip();
    expect(player.played, hasLength(1));
  });

  test('reports each line as it starts, and the end once', () async {
    final events = <Object>[];
    await narrator.speak(['Yay!', 'Hello.'], onLine: events.add, onDone: () => events.add('done'));
    expect(events, [0]);
    player.finishClip();
    expect(events, [0, 1]);
    player.finishClip();
    player.finishClip();
    expect(events, [0, 1, 'done']);
  });

  test('a replaced message never reports its end', () async {
    var done = false;
    await narrator.speak(['Yay!'], onDone: () => done = true);
    await narrator.speak(['Hello.']);
    player.finishClip();
    expect(done, isFalse);
  });

  test('the mouth follows the recorded timing and rests afterwards', () async {
    await narrator.speak(['Hello.']);
    // "He" is timed at the very start and "llo" a minute later.
    expect(narrator.mouth, Mouth.eh);
    player.finishClip();
    expect(narrator.mouth, Mouth.rest);
  });

  test('stop drops the clips still waiting', () async {
    await narrator.speak(['Yay!', 'It is big.']);
    await narrator.stop();
    player.finishClip();
    expect(player.played, ['voice/yay.mp3']);
  });

  test('uses the device voice for the whole message when a line is not recorded', () async {
    await narrator.speak(['Yay!', 'Brand new line.']);
    expect(player.played, isEmpty);
    expect(fallback.spoken, ['Yay! Brand new line.']);
  });

  test('uses the device voice when the recordings cannot be loaded', () async {
    final broken = RecordedNarrator(player: player, fallback: fallback, clips: Future.error('missing'));
    await broken.speak(['Yay!']);
    expect(fallback.spoken, ['Yay!']);
  });

  test('every line is recorded, with timing that keeps the lip-sync visible', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final voice = await loadVoiceClips();
    final fix = 'Run tool/generate_voice.dart to record new or changed lines.';
    expect(allNarrationLines().difference(voice.files.keys.toSet()), isEmpty, reason: fix);
    for (final MapEntry(key: line, value: file) in voice.files.entries) {
      expect(File('assets/voice/$file').existsSync(), isTrue, reason: '$file is missing. $fix');
      final timing = voice.timings[file]!;
      expect(timing.text, line);
      expect(timing.ms, hasLength(line.length));
      final cues = mouthCues(line, timing.ms);
      for (var i = 0; i + 1 < cues.length; i++) {
        if (cues[i].mouth != Mouth.closed) continue;
        expect(cues[i + 1].ms - cues[i].ms, greaterThanOrEqualTo(32), reason: '"$line", cue $i');
      }
    }
  });

  test('everything the game says is on the recording list', () {
    final spoken = FakeNarrator();
    for (var seed = 0; seed < 30; seed++) {
      final child = FakeEars();
      final game = makeGame(narrator: spoken, ears: child, seed: seed)..readAgain();
      skipToMap(game);
      while (!game.allDone) {
        openNextChapter(game);
        while (game.screen != GameScreen.chapterDone) {
          if (game.screen == GameScreen.lesson) {
            spoken.finish();
            while (game.measured < game.slide.taps) {
              game.measureTap();
              spoken.finish();
            }
          } else {
            spoken.finish();
            child.say('banana');
            spoken.finish();
            child.say('banana');
            for (final wrong in game.options.where((o) => !o.correct)) {
              game.choose(wrong);
            }
            spoken.finish();
            child.say(game.options.firstWhere((o) => !o.correct).label);
            game.choose(game.question.correctOption);
          }
          game.next();
        }
        game.next();
      }
      expect(game.screen, GameScreen.finale);
      game.openMap();
      game.dispose();
    }
    expect(spoken.lines.map(speechText).toSet().difference(allNarrationLines()), isEmpty);
  });
}
