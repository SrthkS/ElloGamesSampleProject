/// Plain data types for the game's story, lessons, and questions.
///
/// Text fields may contain `**bold**` markers. The UI renders them in bold,
/// and the narrator reads them as plain words.
library;

class StoryPage {
  const StoryPage({required this.emoji, required this.text});
  final String emoji;
  final String text;
}

class AnswerOption {
  const AnswerOption({
    required this.label,
    required this.emoji,
    required this.why,
    this.correct = false,
    this.hint,
  });

  final String label;
  final String emoji;

  /// Why this option is right, or why it is wrong.
  final String why;
  final bool correct;

  /// A nudge toward the right answer (wrong options only).
  final String? hint;
}

class Question {
  const Question({required this.art, required this.text, required this.options});
  final String art;
  final String text;
  final List<AnswerOption> options;

  AnswerOption get correctOption => options.firstWhere((o) => o.correct);
}

/// Which drawing a lesson slide shows. The UI maps each one to a widget, so
/// content stays free of Flutter imports and easy to test.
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

class LessonSlide {
  const LessonSlide({required this.title, required this.text, required this.visual});
  final String title;
  final String text;
  final LessonVisual visual;
}

class Chapter {
  const Chapter({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.tool,
    required this.intro,
    required this.lesson,
    required this.questions,
  });

  final String id;
  final String title;
  final String subtitle;
  final String emoji;

  /// ARGB color for this chapter's badge on the map.
  final int color;

  /// The measuring tool Biscuit finds in this chapter.
  final String tool;
  final String intro;
  final List<LessonSlide> lesson;
  final List<Question> questions;
}
