import 'package:biscuit_picnic/content/models.dart';
import 'package:biscuit_picnic/game/game_controller.dart';
import 'package:biscuit_picnic/services/sfx.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

AnswerOption wrongOption(GameController g) => g.options.firstWhere((o) => !o.correct);
AnswerOption rightOption(GameController g) => g.options.firstWhere((o) => o.correct);

void main() {
  test('story leads to the map, and only the first stop is unlocked', () {
    final narrator = FakeNarrator();
    final game = makeGame(narrator: narrator);
    expect(game.screen, GameScreen.title);

    game.start();
    expect(game.screen, GameScreen.story);
    expect(narrator.last, game.story.first.text);

    skipToMap(game);
    expect(game.screen, GameScreen.map);
    expect([for (var i = 0; i < game.chapters.length; i++) game.isUnlocked(i)], [true, false, false]);

    game.openChapter(1); // locked: nothing happens
    expect(game.screen, GameScreen.map);
  });

  test('a chapter opens with its lesson, which can go back and forward', () {
    final game = makeGame();
    skipToMap(game);
    game.openChapter(0);
    game.startLesson();
    expect((game.screen, game.lessonIndex), (GameScreen.lesson, 0));

    game.previousSlide(); // already on the first slide
    expect(game.lessonIndex, 0);
    game.nextSlide();
    game.previousSlide();
    expect(game.lessonIndex, 0);

    while (game.screen == GameScreen.lesson) {
      game.nextSlide();
    }
    expect(game.screen, GameScreen.question);
    expect(game.questionIndex, 0);
  });

  group('answering', () {
    late GameController game;
    late FakeNarrator narrator;
    late FakeSfx sfx;

    setUp(() {
      narrator = FakeNarrator();
      sfx = FakeSfx();
      game = makeGame(narrator: narrator, sfx: sfx);
      skipToMap(game);
      openNextChapterQuestions(game);
    });

    test('options are the question\'s own options, shuffled', () {
      expect(game.options.toSet(), game.question.options.toSet());
    });

    test('a wrong answer explains, hints, and lets the child try again', () {
      final wrong = wrongOption(game);
      expect(game.choose(wrong), AnswerOutcome.wrong);

      expect(game.solved, isFalse);
      expect(game.stars, 0);
      expect(game.wrongPicks, {wrong});
      expect(narrator.last, allOf(contains(wrong.why), contains(wrong.hint!)));
      expect(sfx.played.last, Sound.oops);

      expect(game.choose(wrong), AnswerOutcome.ignored, reason: 'same wrong answer twice');
      game.nextQuestion(); // cannot skip ahead before solving
      expect(game.questionIndex, 0);
    });

    test('a right answer earns one star and locks the question', () {
      game.choose(wrongOption(game));
      expect(game.choose(rightOption(game)), AnswerOutcome.correct);

      expect(game.solved, isTrue);
      expect(game.stars, 1);
      expect(narrator.last, contains(rightOption(game).why));
      expect(game.choose(rightOption(game)), AnswerOutcome.ignored);
      expect(game.stars, 1);

      game.nextQuestion();
      expect((game.questionIndex, game.solved), (1, false));
      expect(game.wrongPicks, isEmpty);
    });

    test('peeking at the lesson returns to the same question with its tries kept', () {
      final wrong = wrongOption(game);
      game.choose(wrong);
      final shuffled = [...game.options];

      game.peekAtLesson();
      expect((game.screen, game.lessonIndex, game.reviewing), (GameScreen.lesson, 0, true));
      while (game.screen == GameScreen.lesson) {
        game.nextSlide();
      }

      expect(game.screen, GameScreen.question);
      expect(game.questionIndex, 0);
      expect(game.options, shuffled);
      expect(game.wrongPicks, {wrong});
      expect(game.reviewing, isFalse);
    });
  });

  test('finishing every chapter unlocks the next, then the picnic; play again resets', () {
    final game = makeGame();
    skipToMap(game);
    var answered = 0;

    for (var c = 0; c < game.chapters.length; c++) {
      expect(game.nextChapterIndex, c);
      openNextChapterQuestions(game);
      while (game.screen == GameScreen.question) {
        game.choose(rightOption(game));
        answered++;
        game.nextQuestion();
      }
      expect(game.screen, GameScreen.chapterDone);
      expect(game.isCompleted(c), isTrue);
      game.openMap();
    }

    expect(game.screen, GameScreen.finale);
    expect(game.stars, answered);
    expect(game.finaleText, contains('$answered stars'));

    game.playAgain();
    expect((game.screen, game.stars), (GameScreen.title, 0));
    expect(game.completed, isEmpty);
  });

  test('turning sound off stops speech and silences sound effects', () {
    final narrator = FakeNarrator();
    final sfx = FakeSfx();
    final game = makeGame(narrator: narrator, sfx: sfx);

    game.toggleSound();
    expect(narrator.stops, 1);
    game.start();
    game.readAgain();
    expect(narrator.spoken, isEmpty);
    expect(sfx.played, isEmpty);

    game.toggleSound();
    game.readAgain();
    expect(narrator.spoken, [game.story.first.text]);
  });
}
