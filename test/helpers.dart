import 'dart:math';

import 'package:biscuit_picnic/game/game_controller.dart';
import 'package:biscuit_picnic/services/narrator.dart';
import 'package:biscuit_picnic/services/sfx.dart';

class FakeNarrator implements Narrator {
  final spoken = <String>[];
  int stops = 0;

  String get last => spoken.isEmpty ? '' : spoken.last;

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async => stops++;
}

class FakeSfx implements Sfx {
  final played = <Sound>[];

  @override
  void play(Sound sound) => played.add(sound);
}

GameController makeGame({FakeNarrator? narrator, FakeSfx? sfx, int seed = 1}) =>
    GameController(narrator: narrator ?? FakeNarrator(), sfx: sfx ?? FakeSfx(), random: Random(seed));

/// Moves a fresh game from the title screen to the map.
void skipToMap(GameController game) {
  game.start();
  while (game.screen == GameScreen.story) {
    game.nextStoryPage();
  }
}

/// From the map: opens the next chapter and walks through its whole lesson.
void openNextChapterQuestions(GameController game) {
  game.openChapter(game.nextChapterIndex!);
  game.startLesson();
  while (game.screen == GameScreen.lesson) {
    game.nextSlide();
  }
}
