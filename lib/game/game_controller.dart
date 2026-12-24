import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../content/content.dart';
import '../content/models.dart';
import '../content/narration.dart';
import '../services/answer_match.dart';
import '../services/ears.dart';
import '../services/mouth.dart';
import '../services/narrator.dart';
import '../services/progress.dart';
import '../services/sfx.dart';

enum GameScreen { title, story, map, chapterIntro, lesson, question, chapterDone, finale }

/// What happened when the child chose an answer.
enum AnswerOutcome { correct, wrong, ignored }

/// How Biscuit is feeling. Talking is separate: see [GameController.mouth].
enum Mood { calm, listening, happy, encouraging }

/// All game state and rules, with no UI code, so the whole flow can be
/// unit-tested. Widgets read from it and call its methods.
///
/// The game runs itself by voice: Biscuit speaks, then either moves on or
/// listens. Everything can also be done by tapping, and with the sound off
/// the child moves on by tapping only.
class GameController extends ChangeNotifier {
  GameController({
    required this.narrator,
    required this.sfx,
    required this.ears,
    required this.store,
    Progress progress = const Progress(),
    Random? random,
    this.chapters = kChapters,
    this.story = kStory,
  })  : _random = random ?? Random(),
        completed = {...progress.completed},
        _earned = {...progress.earned},
        _steps = {...progress.steps};

  final Narrator narrator;
  final Sfx sfx;
  final Ears ears;
  final ProgressStore store;
  final List<Chapter> chapters;
  final List<StoryPage> story;
  final Random _random;

  GameScreen screen = GameScreen.title;
  final Set<String> completed;
  final Set<String> _earned;
  final Map<String, int> _steps;

  /// One per question, so replaying a stop doesn't inflate the count.
  int get stars => _earned.length;

  /// Goes up each time there is something to celebrate (confetti).
  int celebrations = 0;
  bool soundOn = true;
  Mood mood = Mood.calm;

  int storyPage = 0;
  int chapterIndex = 0;
  int stepIndex = 0;

  /// True while a child peeks at the lesson in the middle of a question.
  bool reviewing = false;
  int _questionStep = 0;

  /// Taps so far on a "tap to measure" slide.
  int measured = 0;

  /// The current question's options, shuffled once per question.
  List<AnswerOption> options = const [];
  final Set<AnswerOption> wrongPicks = {};
  bool solved = false;

  /// How many answer boxes have been filled in. Each one appears as Biscuit
  /// says it.
  int revealed = 0;

  /// The option Biscuit is saying now, or null.
  int? spokenOption;

  /// What is being said, shown on screen only when the sound is off.
  String caption = '';

  bool talking = false;
  bool _counting = false;
  bool _micWorks = true;
  bool _saidTapToo = false;
  int _misses = 0;

  /// Goes up with every line, so replies meant for an older one are dropped.
  int _turn = 0;
  Timer? _next;

  Chapter get chapter => chapters[chapterIndex];
  ChapterStep get step => chapter.steps[stepIndex];
  LessonSlide get slide => step as LessonSlide;
  Question get question => step as Question;
  bool get isListening => mood == Mood.listening;
  Mouth get mouth => narrator.mouth;
  bool get _onLastStoryPage => storyPage == story.length - 1;

  /// The first chapter not finished yet, or null when all are done.
  int? get nextChapterIndex {
    final i = chapters.indexWhere((c) => !completed.contains(c.id));
    return i == -1 ? null : i;
  }

  bool get allDone => nextChapterIndex == null;
  bool isCompleted(int i) => completed.contains(chapters[i].id);
  bool isUnlocked(int i) => isCompleted(i) || i == nextChapterIndex;

  /// Whether the arrow button should be offered.
  bool get canGoNext => switch (screen) {
        GameScreen.story || GameScreen.chapterIntro || GameScreen.lesson || GameScreen.chapterDone => true,
        GameScreen.question => solved,
        _ => false,
      };

  bool get canGoBack => screen == GameScreen.lesson && !reviewing && stepIndex > 0 && chapter.steps[stepIndex - 1] is LessonSlide;

  // ---------- Talking and listening ----------

  /// What Biscuit says on arriving at the current screen, line by line.
  List<String> get screenNarration => switch (screen) {
        GameScreen.title => [kTitleLine],
        GameScreen.story => [story[storyPage].text],
        GameScreen.map => [allDone ? kMapDoneLine : (completed.isEmpty ? kMapStartLine : kMapNextLine)],
        GameScreen.chapterIntro => [chapterIntroLine(chapter)],
        GameScreen.lesson => [slide.text],
        GameScreen.question => [question.text, for (final o in options) optionLine(o), kAskLine],
        GameScreen.chapterDone => [chapterDoneLine(chapter)],
        GameScreen.finale => [kFinaleOpening, starsLine(stars), kFinaleClosing],
      };

  /// Stops everything in progress: speech, listening, and moving on.
  void _hush() {
    _turn++;
    _next?.cancel();
    ears.stop();
    talking = false;
    _counting = false;
    spokenOption = null;
    if (mood == Mood.listening) mood = Mood.calm;
  }

  void _say(List<String> lines, {Mood mood = Mood.calm, void Function(int line)? onLine, VoidCallback? onDone}) {
    _hush();
    this.mood = mood;
    caption = lines.map(speechText).join(' ');
    if (soundOn) {
      final turn = _turn;
      talking = true;
      narrator.speak(
        lines,
        onLine: (i) {
          if (turn != _turn || onLine == null) return;
          onLine(i);
          notifyListeners();
        },
        onDone: () {
          if (turn != _turn) return;
          talking = false;
          _counting = false;
          spokenOption = null;
          if (this.mood != Mood.happy) this.mood = Mood.calm;
          onDone?.call();
          notifyListeners();
        },
      );
    }
    notifyListeners();
  }

  void _sound(Sound s) {
    if (soundOn) sfx.play(s);
  }

  /// Moves on by itself after a short pause.
  void _soon(VoidCallback action, [int ms = 900]) {
    final turn = _turn;
    _next?.cancel();
    _next = Timer(Duration(milliseconds: ms), () {
      if (turn == _turn) action();
    });
  }

  void _listen(List<String> phrases, void Function(String heard) onHeard, {VoidCallback? onNoMic}) {
    if (!_micWorks) {
      onNoMic?.call();
      return;
    }
    mood = Mood.listening;
    notifyListeners();
    final turn = _turn;
    void done(VoidCallback then) {
      if (turn != _turn) return;
      mood = Mood.calm;
      then();
      notifyListeners();
    }

    ears.listen(
      phrases: phrases,
      onHeard: (heard) => done(() => onHeard(heard)),
      onUnavailable: () {
        _micWorks = false;
        done(() => onNoMic?.call());
      },
    );
  }

  /// Says the current screen's lines, then does whatever comes next there.
  void _narrate() {
    switch (screen) {
      case GameScreen.question:
        if (!soundOn) revealed = options.length;
        if (solved) return _say([question.correctOption.why], onDone: () => _soon(next));
        _misses = 0;
        _say(
          screenNarration,
          onLine: (i) {
            spokenOption = i >= 1 && i <= options.length ? i - 1 : null;
            revealed = max(revealed, min(i, options.length));
          },
          onDone: _listenForAnswer,
        );
      case GameScreen.lesson:
        _say(screenNarration, onDone: _maybeLeaveSlide);
      case GameScreen.story when _onLastStoryPage:
        _say(screenNarration, onDone: () => _listen(const ['yes'], (heard) {
              if (saysYes(heard)) next();
            }));
      case GameScreen.map:
        _say(screenNarration, onDone: () => _listen(['go', for (final c in chapters) c.title], _heardOnMap));
      case GameScreen.story || GameScreen.chapterIntro || GameScreen.chapterDone:
        _say(screenNarration, onDone: () => _soon(next));
      case GameScreen.title || GameScreen.finale:
        _say(screenNarration);
    }
  }

  void _heardOnMap(String heard) {
    final named = matchChoice(heard, [for (final c in chapters) c.title]);
    final to = named ?? (saysYes(heard) ? nextChapterIndex : null);
    if (to != null) openChapter(to);
  }

  void _listenForAnswer() => _listen([for (final o in options) o.label], _heardAnswer, onNoMic: () {
        if (_saidTapToo) return;
        _saidTapToo = true;
        _say([kTapLine]);
      });

  void _heardAnswer(String heard) {
    if (saysRepeat(heard)) return _narrate();
    final i = matchChoice(heard, [for (final o in options) o.label]);
    if (i != null) {
      if (choose(options[i]) == AnswerOutcome.ignored) _say([kAlreadyTriedLine], onDone: _listenForAnswer);
    } else if (++_misses == 1) {
      _say([kDidntCatchLine], onDone: _listenForAnswer);
    } else {
      // Don't keep a shy child on the spot: wait for a tap instead.
      _say([kTapLine]);
    }
  }

  /// Tapping Biscuit repeats the screen, and listens again.
  void readAgain() => _narrate();

  void toggleSound() {
    soundOn = !soundOn;
    if (soundOn) {
      _narrate();
    } else {
      _hush();
      narrator.stop();
      revealed = options.length;
      notifyListeners();
    }
  }

  /// The app went to the background: go quiet and close the microphone.
  void pause() {
    _hush();
    narrator.stop();
    notifyListeners();
  }

  void resume() {
    if (soundOn && screen != GameScreen.title) _narrate();
  }

  void _go(GameScreen to) {
    screen = to;
    _narrate();
  }

  void _save() => store.save(Progress(completed: {...completed}, earned: {..._earned}, steps: {..._steps}));

  // ---------- Flow ----------

  /// Starts the story, or goes straight to the map if some of the game has
  /// already been played.
  void start() {
    _sound(Sound.tap);
    storyPage = 0;
    _go(completed.isEmpty && _steps.isEmpty ? GameScreen.story : GameScreen.map);
  }

  /// The arrow button, and what happens when Biscuit finishes talking.
  void next() {
    if (!canGoNext) return;
    _sound(Sound.tap);
    switch (screen) {
      case GameScreen.story:
        if (_onLastStoryPage) return openMap();
        storyPage++;
        _narrate();
      case GameScreen.chapterIntro:
        _enterStep(_steps[chapter.id] ?? 0);
      case GameScreen.lesson when reviewing:
        // Back to the same question, keeping the answers already tried.
        reviewing = false;
        stepIndex = _questionStep;
        _go(GameScreen.question);
      case GameScreen.lesson || GameScreen.question:
        stepIndex + 1 < chapter.steps.length ? _enterStep(stepIndex + 1) : _finishChapter();
      case GameScreen.chapterDone:
        chapterIndex == chapters.length - 1 ? _finale() : openMap();
      case GameScreen.title || GameScreen.map || GameScreen.finale:
        break;
    }
  }

  void back() {
    if (!canGoBack) return;
    _sound(Sound.tap);
    _enterStep(stepIndex - 1);
  }

  void openMap() {
    reviewing = false;
    _go(GameScreen.map);
  }

  void openChapter(int i) {
    if (!isUnlocked(i)) return;
    _sound(Sound.tap);
    chapterIndex = i;
    _go(GameScreen.chapterIntro);
  }

  void openPicnic() {
    if (allDone) _finale();
  }

  /// The story is over, so the saved game is wiped right away: closing the app
  /// at the picnic also begins a new game next time. The stars stay on screen
  /// for the celebration, until [playAgain].
  void _finale() {
    store.save(const Progress());
    celebrations++;
    _go(GameScreen.finale);
    mood = Mood.happy;
    notifyListeners();
  }

  void _enterStep(int i) {
    stepIndex = i.clamp(0, chapter.steps.length - 1);
    measured = 0;
    _steps[chapter.id] = stepIndex;
    _save();
    if (step is LessonSlide) return _go(GameScreen.lesson);
    options = [...question.options]..shuffle(_random);
    wrongPicks.clear();
    solved = false;
    revealed = 0;
    _go(GameScreen.question);
  }

  void _finishChapter() {
    completed.add(chapter.id);
    _steps.remove(chapter.id);
    _save();
    celebrations++;
    _sound(Sound.star);
    _go(GameScreen.chapterDone);
    mood = Mood.happy;
    notifyListeners();
  }

  /// One tap on a "tap to measure" slide: pours a cup or counts an inch.
  void measureTap() {
    if (screen != GameScreen.lesson || measured >= slide.taps) return;
    measured++;
    final done = measured == slide.taps;
    _sound(done ? Sound.yay : Sound.tap);
    // Count out loud, but never talk over the lesson itself.
    if (!talking || _counting) {
      _say([countLine(measured)], mood: done ? Mood.happy : Mood.calm, onDone: _maybeLeaveSlide);
      _counting = talking;
    }
    notifyListeners();
  }

  void _maybeLeaveSlide() {
    if (measured >= slide.taps) _soon(next, 1300);
  }

  /// Opens the slide just before this question, then comes back.
  void peekAtLesson() {
    if (screen != GameScreen.question || solved) return;
    _sound(Sound.tap);
    reviewing = true;
    _questionStep = stepIndex;
    stepIndex = chapter.steps.lastIndexWhere((s) => s is LessonSlide, stepIndex);
    measured = 0;
    _go(GameScreen.lesson);
  }

  AnswerOutcome choose(AnswerOption option) {
    if (screen != GameScreen.question || solved || wrongPicks.contains(option)) return AnswerOutcome.ignored;
    revealed = options.length;
    if (option.correct) {
      solved = true;
      _earned.add('${chapter.id}-$stepIndex');
      _save();
      celebrations++;
      _sound(Sound.yay);
      _say([kPraise[_random.nextInt(kPraise.length)], option.why], mood: Mood.happy, onDone: () => _soon(next));
      return AnswerOutcome.correct;
    }
    wrongPicks.add(option);
    _misses = 0;
    _sound(Sound.oops);
    _say(
      [kNudge[_random.nextInt(kNudge.length)], wrongAnswerLine(option)],
      mood: Mood.encouraging,
      onDone: _listenForAnswer,
    );
    return AnswerOutcome.wrong;
  }

  void playAgain() {
    _sound(Sound.tap);
    completed.clear();
    _earned.clear();
    _steps.clear();
    _save();
    storyPage = 0;
    _go(GameScreen.story);
  }

  @override
  void dispose() {
    _hush();
    super.dispose();
  }
}
