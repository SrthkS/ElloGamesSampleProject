import 'dart:math';

import 'package:flutter/foundation.dart';

import '../content/content.dart';
import '../content/models.dart';
import '../services/narrator.dart';
import '../services/sfx.dart';

enum GameScreen { title, story, map, chapterIntro, lesson, question, chapterDone, finale }

/// What happened when the child tapped an answer.
enum AnswerOutcome { correct, wrong, ignored }

/// All game state and rules, with no UI code, so the whole flow can be
/// unit-tested. Widgets read from it and call its methods.
class GameController extends ChangeNotifier {
  GameController({
    required this.narrator,
    required this.sfx,
    Random? random,
    this.chapters = kChapters,
    this.story = kStory,
  }) : _random = random ?? Random();

  final Narrator narrator;
  final Sfx sfx;
  final List<Chapter> chapters;
  final List<StoryPage> story;
  final Random _random;

  GameScreen screen = GameScreen.title;
  int stars = 0;

  /// Goes up each time there is something to celebrate (confetti).
  int celebrations = 0;
  final Set<String> completed = {};
  bool soundOn = true;

  int storyPage = 0;
  int chapterIndex = 0;
  int lessonIndex = 0;
  int questionIndex = 0;

  /// True while a child peeks at the lesson in the middle of a question.
  bool reviewing = false;

  /// The current question's options, shuffled once per question.
  List<AnswerOption> options = const [];
  final Set<AnswerOption> wrongPicks = {};
  AnswerOption? lastPick;
  bool solved = false;

  /// "Yay!" or "Good try!", shown above the explanation.
  String feedbackTitle = '';

  Chapter get chapter => chapters[chapterIndex];
  LessonSlide get slide => chapter.lesson[lessonIndex];
  Question get question => chapter.questions[questionIndex];
  bool get isLastLessonSlide => lessonIndex == chapter.lesson.length - 1;
  bool get isLastQuestion => questionIndex == chapter.questions.length - 1;

  /// The first chapter not finished yet, or null when all are done.
  int? get nextChapterIndex {
    final i = chapters.indexWhere((c) => !completed.contains(c.id));
    return i == -1 ? null : i;
  }

  bool isCompleted(int i) => completed.contains(chapters[i].id);
  bool isUnlocked(int i) => isCompleted(i) || i == nextChapterIndex;

  // ---------- Narration ----------

  static const letters = ['A', 'B', 'C', 'D'];

  String get mapMessage => completed.isEmpty
      ? "Let's follow the path! Tap the glowing spot to start."
      : "Great job! Let's hop to the next spot on the path.";

  String get chapterIntroText => 'Yay, you found my ${chapter.tool}! ${chapter.intro}';

  String get chapterDoneText => nextChapterIndex == null
      ? 'You finished ${chapter.title}! You found ALL of Biscuit\'s tools. Now it\'s picnic time!'
      : 'You finished ${chapter.title}! Biscuit put the ${chapter.tool} back in her Magic Measuring Bag. Let\'s keep going!';

  String get finaleText =>
      'Hooray! Thanks to you, Biscuit measured the path with her ruler, poured the lemonade with her measuring cups, '
      'and checked the weather with her thermometer. You earned $stars stars! You\'re a Measuring Master!';

  String get questionNarration =>
      '${question.text} ... ${[for (var i = 0; i < options.length; i++) '${letters[i]}: ${options[i].label}.'].join(' ')}';

  /// What the "Read it again" button reads on the current screen.
  String get screenNarration => switch (screen) {
        GameScreen.title => 'Biscuit\'s Measuring Picnic. Tap Let\'s Play to begin!',
        GameScreen.story => story[storyPage].text,
        GameScreen.map => mapMessage,
        GameScreen.chapterIntro => chapterIntroText,
        GameScreen.lesson => slide.text,
        GameScreen.question => questionNarration,
        GameScreen.chapterDone => chapterDoneText,
        GameScreen.finale => finaleText,
      };

  void _say(String text) {
    if (soundOn) narrator.speak(text);
  }

  void _sound(Sound s) {
    if (soundOn) sfx.play(s);
  }

  void readAgain() => _say(screenNarration);

  void toggleSound() {
    soundOn = !soundOn;
    if (!soundOn) narrator.stop();
    notifyListeners();
  }

  void _go(GameScreen next, {bool narrate = true}) {
    screen = next;
    notifyListeners();
    if (narrate) _say(screenNarration);
  }

  // ---------- Flow ----------

  void start() {
    _sound(Sound.tap);
    storyPage = 0;
    _go(GameScreen.story);
  }

  void nextStoryPage() {
    _sound(Sound.tap);
    if (storyPage < story.length - 1) {
      storyPage++;
      _go(GameScreen.story);
    } else {
      openMap();
    }
  }

  void openMap() {
    reviewing = false;
    if (nextChapterIndex == null) {
      _go(GameScreen.finale);
    } else {
      _go(GameScreen.map);
    }
  }

  void openChapter(int i) {
    if (!isUnlocked(i)) return;
    _sound(Sound.tap);
    chapterIndex = i;
    questionIndex = 0;
    _go(GameScreen.chapterIntro);
  }

  void startLesson() {
    _sound(Sound.tap);
    reviewing = false;
    lessonIndex = 0;
    _go(GameScreen.lesson);
  }

  void nextSlide() {
    _sound(Sound.tap);
    if (!isLastLessonSlide) {
      lessonIndex++;
      _go(GameScreen.lesson);
    } else if (reviewing) {
      // Back to the same question, keeping the answers already tried.
      reviewing = false;
      _go(GameScreen.question);
    } else {
      _showNewQuestion();
    }
  }

  void previousSlide() {
    if (lessonIndex == 0) return;
    _sound(Sound.tap);
    lessonIndex--;
    _go(GameScreen.lesson);
  }

  void peekAtLesson() {
    _sound(Sound.tap);
    reviewing = true;
    lessonIndex = 0;
    _go(GameScreen.lesson);
  }

  void _showNewQuestion() {
    options = [...question.options]..shuffle(_random);
    wrongPicks.clear();
    lastPick = null;
    solved = false;
    feedbackTitle = '';
    _go(GameScreen.question);
  }

  AnswerOutcome choose(AnswerOption option) {
    if (screen != GameScreen.question || solved || wrongPicks.contains(option)) {
      return AnswerOutcome.ignored;
    }
    lastPick = option;
    if (option.correct) {
      solved = true;
      stars++;
      celebrations++;
      feedbackTitle = kPraise[_random.nextInt(kPraise.length)];
      _sound(Sound.yay);
      notifyListeners();
      _say('$feedbackTitle ${option.why}');
      return AnswerOutcome.correct;
    }
    wrongPicks.add(option);
    feedbackTitle = kNudge[_random.nextInt(kNudge.length)];
    _sound(Sound.oops);
    notifyListeners();
    _say('$feedbackTitle ${option.why} Here\'s a hint: ${option.hint} Try again!');
    return AnswerOutcome.wrong;
  }

  void nextQuestion() {
    if (!solved) return;
    _sound(Sound.tap);
    if (isLastQuestion) {
      completed.add(chapter.id);
      celebrations++;
      _sound(Sound.star);
      _go(GameScreen.chapterDone);
    } else {
      questionIndex++;
      _showNewQuestion();
    }
  }

  void playAgain() {
    _sound(Sound.tap);
    stars = 0;
    completed.clear();
    chapterIndex = 0;
    questionIndex = 0;
    lessonIndex = 0;
    storyPage = 0;
    reviewing = false;
    _go(GameScreen.title, narrate: false);
  }
}
