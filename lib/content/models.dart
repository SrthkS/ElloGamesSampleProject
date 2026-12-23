/// Plain data types for the game's story, lessons, and questions.
///
/// The game is played by voice, so most text here is only ever spoken. It is
/// shown on screen as a caption when the sound is off.
library;

/// Which small drawing to show. The UI maps each one to a painter, so content
/// stays free of Flutter imports and easy to test.
enum Pic {
  ruler,
  road,
  cup,
  spoon,
  gallon,
  bottleCap,
  thermometer,
  swimsuit,
  sunglasses,
  coat,
  basket,
  spilledBag,
  bag,
  tools,
}

class StoryPage {
  const StoryPage(this.text, {this.pic});
  final String text;

  /// The picture above Biscuit, or null to leave the space empty.
  final Pic? pic;
}

class AnswerOption {
  const AnswerOption({
    required this.label,
    required this.caption,
    this.pic,
    required this.why,
    this.correct = false,
    this.hint,
  });

  /// What Biscuit says, and what the child can say back.
  final String label;

  /// The one or two words (or the number) shown in the box.
  final String caption;
  final Pic? pic;

  /// Why this option is right, or why it is wrong.
  final String why;
  final bool correct;

  /// A nudge toward the right answer (wrong options only).
  final String? hint;
}

/// One screen inside a stop: either a lesson slide or a question.
sealed class ChapterStep {
  const ChapterStep();
}

class Question extends ChapterStep {
  const Question({required this.text, required this.options});
  final String text;
  final List<AnswerOption> options;

  AnswerOption get correctOption => options.firstWhere((o) => o.correct);
}

/// Which diagram a lesson slide shows.
enum LessonVisual {
  inch,
  foot,
  yard,
  mile,
  distanceLadder,
  teaspoon,
  cup,
  pint,
  quart,
  gallon,
  volumeLadder,
  thermometer,
  hotCold,
  temperatureLandmarks,
}

class LessonSlide extends ChapterStep {
  const LessonSlide({required this.text, required this.visual, this.taps = 0});
  final String text;
  final LessonVisual visual;

  /// How many times the child taps to measure (pour a cup, count an inch).
  /// Zero means there is nothing to tap.
  final int taps;
}

class Chapter {
  const Chapter({
    required this.id,
    required this.title,
    required this.color,
    required this.tool,
    required this.toolPic,
    required this.intro,
    required this.steps,
  });

  final String id;
  final String title;

  /// ARGB background color for this stop.
  final int color;

  /// The measuring tool Biscuit finds in this chapter.
  final String tool;
  final Pic toolPic;
  final String intro;

  /// Lessons and questions in playing order. A question only comes after the
  /// slides that teach its answer.
  final List<ChapterStep> steps;

  Iterable<LessonSlide> get lesson => steps.whereType<LessonSlide>();
  Iterable<Question> get questions => steps.whereType<Question>();
}
