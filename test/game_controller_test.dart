import 'package:biscuit_picnic/content/models.dart';
import 'package:biscuit_picnic/content/narration.dart';
import 'package:biscuit_picnic/game/game_controller.dart';
import 'package:biscuit_picnic/services/sfx.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late FakeNarrator narrator;
  late FakeEars child;
  late FakeSfx sfx;
  late FakeStore store;
  late GameController game;

  setUp(() {
    narrator = FakeNarrator();
    child = FakeEars();
    sfx = FakeSfx();
    store = FakeStore();
    game = makeGame(narrator: narrator, ears: child, sfx: sfx, store: store);
  });
  tearDown(() => game.dispose());

  testWidgets('the story tells itself, then "yes" leads to the map', (tester) async {
    game.start();
    for (var page = 0; page < game.story.length - 1; page++) {
      expect((game.screen, game.storyPage), (GameScreen.story, page));
      narrator.finish();
      await tester.pump(const Duration(seconds: 2));
    }
    narrator.finish();
    expect(game.isListening, isTrue);
    child.say('yes!');
    expect(game.screen, GameScreen.map);
  });

  test('only the first stop is unlocked, and it opens by voice', () {
    skipToMap(game);
    expect([for (var i = 0; i < game.chapters.length; i++) game.isUnlocked(i)], [true, false, false]);
    game.openChapter(1);
    expect(game.screen, GameScreen.map);

    narrator.finish();
    child.say('weather hill'); // Locked.
    expect(game.screen, GameScreen.map);
    game.readAgain();
    narrator.finish();
    child.say('go');
    expect((game.screen, game.chapterIndex), (GameScreen.chapterIntro, 0));
  });

  testWidgets('tapping measures, counts out loud, and then moves on', (tester) async {
    skipToMap(game);
    openNextChapter(game);
    game.next();
    expect(game.slide.taps, 12);

    game.measureTap();
    expect(narrator.last, game.slide.text, reason: 'counting must not talk over the lesson');
    narrator.finish();
    await tester.pump(const Duration(seconds: 5));
    expect(game.screen, GameScreen.lesson, reason: 'waits for the child to finish');

    while (game.measured < 12) {
      game.measureTap();
    }
    expect(narrator.last, 'Twelve!');
    game.measureTap();
    expect(game.measured, 12);
    narrator.finish();
    await tester.pump(const Duration(seconds: 2));
    expect(game.screen, GameScreen.question);
  });

  group('answering', () {
    setUp(() {
      skipToMap(game);
      toFirstQuestion(game);
    });

    test('each box fills in as Biscuit says it, then she listens', () {
      expect(game.revealed, 0);
      narrator.startLine(1);
      expect((game.revealed, game.spokenOption), (1, 0));
      narrator.finish();
      expect((game.revealed, game.spokenOption, game.isListening), (3, null, true));
    });

    test('answering out loud works, right or wrong', () {
      narrator.finish();
      final wrong = wrongOption(game);
      child.say(wrong.label);
      expect(game.wrongPicks, {wrong});
      expect(narrator.last, allOf(contains(wrong.why), contains(wrong.hint!)));

      narrator.finish();
      expect(game.isListening, isTrue, reason: 'listens again after the hint');
      child.say(wrong.label);
      expect(narrator.last, kAlreadyTriedLine);

      narrator.finish();
      child.say(rightOption(game).label);
      expect((game.solved, game.stars), (true, 1));
    });

    test('after two unclear answers Biscuit suggests tapping and stops listening', () {
      narrator.finish();
      child.say('');
      expect(narrator.last, kDidntCatchLine);
      narrator.finish();
      child.say('banana');
      expect(narrator.last, kTapLine);
      narrator.finish();
      expect(game.isListening, isFalse);
    });

    test('tapping interrupts listening', () {
      narrator.finish();
      expect(child.listening, isTrue);
      game.choose(rightOption(game));
      expect(child.listening, isFalse);
      expect(game.solved, isTrue);
    });

    test('a right answer earns one star and locks the question', () {
      game.choose(wrongOption(game));
      expect(game.choose(rightOption(game)), AnswerOutcome.correct);
      expect(game.choose(rightOption(game)), AnswerOutcome.ignored);
      expect(game.stars, 1);
      expect(sfx.played, containsAllInOrder([Sound.oops, Sound.yay]));
    });

    test('cannot skip a question before solving it', () {
      final step = game.stepIndex;
      game.next();
      expect(game.stepIndex, step);
    });

    test('peeking shows the last lesson, then returns with tries kept', () {
      final wrong = wrongOption(game);
      game.choose(wrong);
      final step = game.stepIndex;
      final shuffled = [...game.options];

      game.peekAtLesson();
      expect((game.screen, game.stepIndex), (GameScreen.lesson, step - 1));
      game.next();
      expect((game.screen, game.stepIndex, game.reviewing), (GameScreen.question, step, false));
      expect(game.options, shuffled);
      expect(game.wrongPicks, {wrong});
    });
  });

  test('without a microphone the game says to tap, once, and still works', () {
    game.dispose();
    game = makeGame(narrator: narrator, ears: FakeEars(available: false));
    skipToMap(game);
    toFirstQuestion(game);
    narrator.finish();
    expect(narrator.last, kTapLine);
    game.choose(rightOption(game));
    game.next();
    toQuestion(game);
    narrator.finish();
    expect(narrator.last, isNot(kTapLine));
    expect(game.isListening, isFalse);
  });

  test('every stop leads to the picnic, and replays add no extra stars', () {
    skipToMap(game);
    for (var c = 0; c < game.chapters.length; c++) {
      expect(game.nextChapterIndex, c);
      openNextChapter(game);
      finishChapter(game);
      if (c < game.chapters.length - 1) game.next();
    }
    expect(game.stars, kTotalStars);

    game.openMap(); // Instead of going straight to the picnic.
    expect(narrator.last, kMapDoneLine);
    game.openChapter(0);
    game.next();
    finishChapter(game);
    game.next();
    expect((game.screen, game.stars), (GameScreen.map, kTotalStars));
    game.openPicnic();
    expect(game.screen, GameScreen.finale);
    expect(narrator.last, contains(starsLine(kTotalStars)));
  });

  group('finishing the story', () {
    void playToPicnic() {
      skipToMap(game);
      while (game.screen != GameScreen.finale) {
        openNextChapter(game);
        finishChapter(game);
        game.next();
      }
    }

    test('celebrates with the stars, then starts over with none', () {
      playToPicnic();
      expect(game.stars, kTotalStars);
      game.readAgain();
      expect(narrator.last, contains(starsLine(kTotalStars)));

      game.playAgain();
      expect((game.screen, game.storyPage, game.stars), (GameScreen.story, 0, 0));
      while (game.screen == GameScreen.story) {
        game.next();
      }
      expect([for (var i = 0; i < game.chapters.length; i++) game.isUnlocked(i)], [true, false, false]);
      openNextChapter(game);
      expect(game.stepIndex, 0);
      finishChapter(game);
      expect(game.stars, game.chapters.first.questions.length, reason: 'stars can be earned again');
    });

    test('is saved, even if the app is closed at the picnic', () {
      playToPicnic();
      final later = makeGame(store: store);
      addTearDown(later.dispose);
      expect((later.stars, later.nextChapterIndex), (0, 0));
      later.start();
      expect(later.screen, GameScreen.story);
    });
  });

  test('closing the app keeps the place, stars, and finished stops', () {
    skipToMap(game);
    openNextChapter(game);
    finishChapter(game);
    game.next();
    toFirstQuestion(game);
    game.choose(rightOption(game));
    game.next();
    final (step, stars) = (game.stepIndex, game.stars);

    final later = makeGame(store: store);
    addTearDown(later.dispose);
    later.start();
    expect(later.screen, GameScreen.map, reason: 'skips the story');
    expect((later.stars, later.isCompleted(0), later.nextChapterIndex), (stars, true, 1));
    openNextChapter(later);
    expect(later.stepIndex, step);
  });

  test('with the sound off nothing speaks or listens, and captions show the words', () {
    game.toggleSound();
    expect(narrator.stops, 1);
    skipToMap(game);
    toFirstQuestion(game);
    expect(narrator.spoken, isEmpty);
    expect(sfx.played, isEmpty);
    expect(game.isListening, isFalse);
    expect(game.revealed, 3);
    expect(game.caption, contains(game.question.text));

    game.toggleSound();
    expect(narrator.last, contains(game.question.text));
  });

  test('going to the background stops the voice and closes the microphone', () {
    skipToMap(game);
    toFirstQuestion(game);
    narrator.finish();
    expect(child.listening, isTrue);
    game.pause();
    expect(child.listening, isFalse);
    game.resume();
    expect(narrator.last, contains(game.question.text));
  });

  test('every chapter has a tool picture', () {
    expect([for (final c in game.chapters) c.toolPic], [Pic.ruler, Pic.cup, Pic.thermometer]);
  });
}
