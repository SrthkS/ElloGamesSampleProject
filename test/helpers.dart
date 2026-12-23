import 'dart:math';

import 'package:biscuit_picnic/content/models.dart';
import 'package:biscuit_picnic/game/game_controller.dart';
import 'package:biscuit_picnic/services/ears.dart';
import 'package:biscuit_picnic/services/mouth.dart';
import 'package:biscuit_picnic/services/narrator.dart';
import 'package:biscuit_picnic/services/progress.dart';
import 'package:biscuit_picnic/services/sfx.dart';

/// Remembers what was said. Nothing finishes until the test says so.
class FakeNarrator implements Narrator {
  final spoken = <String>[];
  final lines = <String>{};
  int stops = 0;
  int _count = 0;
  void Function(int)? _onLine;
  void Function()? _onDone;

  String get last => spoken.isEmpty ? '' : spoken.last;

  @override
  Mouth mouth = Mouth.rest;

  @override
  Future<void> speak(List<String> lines, {void Function(int index)? onLine, void Function()? onDone}) async {
    this.lines.addAll(lines);
    spoken.add(lines.join(' '));
    _count = lines.length;
    _onLine = onLine;
    _onDone = onDone;
  }

  void startLine(int i) => _onLine?.call(i);

  /// Finishes everything being said.
  void finish() {
    for (var i = 0; i < _count; i++) {
      _onLine?.call(i);
    }
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<void> stop() async {
    stops++;
    _onDone = null;
  }
}

/// A child who answers out loud when the test says so.
class FakeEars implements Ears {
  FakeEars({this.available = true});
  final bool available;
  void Function(String)? _onHeard;

  bool get listening => _onHeard != null;

  @override
  void listen({
    required List<String> phrases,
    required void Function(String heard) onHeard,
    required void Function() onUnavailable,
  }) {
    if (!available) return onUnavailable();
    _onHeard = onHeard;
  }

  void say(String words) {
    final heard = _onHeard;
    _onHeard = null;
    heard?.call(words);
  }

  @override
  void stop() => _onHeard = null;
}

class FakeStore implements ProgressStore {
  Progress saved = const Progress();

  @override
  Future<Progress> load() async => saved;

  @override
  Future<void> save(Progress progress) async => saved = Progress.decode(progress.encode());
}

class FakeSfx implements Sfx {
  final played = <Sound>[];

  @override
  void play(Sound sound) => played.add(sound);
}

GameController makeGame({FakeNarrator? narrator, FakeSfx? sfx, FakeEars? ears, FakeStore? store, int seed = 1}) =>
    GameController(
      narrator: narrator ?? FakeNarrator(),
      sfx: sfx ?? FakeSfx(),
      ears: ears ?? FakeEars(),
      store: store ?? FakeStore(),
      progress: store?.saved ?? const Progress(),
      random: Random(seed),
    );

/// Moves a fresh game from the title screen to the map.
void skipToMap(GameController game) {
  game.start();
  while (game.screen == GameScreen.story) {
    game.next();
  }
}

void openNextChapter(GameController game) {
  game.openChapter(game.nextChapterIndex!);
  game.next();
}

/// From the map: opens the next chapter and walks to its first question.
void toFirstQuestion(GameController game) {
  openNextChapter(game);
  toQuestion(game);
}

void toQuestion(GameController game) {
  while (game.screen == GameScreen.lesson) {
    game.next();
  }
}

/// Plays the open chapter to its end, always answering right.
void finishChapter(GameController game) {
  while (game.screen != GameScreen.chapterDone) {
    if (game.screen == GameScreen.question) game.choose(game.question.correctOption);
    game.next();
  }
}

AnswerOption wrongOption(GameController g) => g.options.firstWhere((o) => !o.correct && !g.wrongPicks.contains(o));
AnswerOption rightOption(GameController g) => g.options.firstWhere((o) => o.correct);
