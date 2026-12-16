import 'package:biscuit_picnic/content/content.dart';
import 'package:biscuit_picnic/content/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final questions = [for (final c in kChapters) ...c.questions];
  final lessonText = [for (final c in kChapters) ...c.lesson.map((s) => s.text.replaceAll('**', ''))].join(' ');

  group('questions', () {
    test('each has 3 options with unique labels and exactly one correct answer', () {
      for (final q in questions) {
        expect(q.options, hasLength(3), reason: q.text);
        expect(q.options.map((o) => o.label).toSet(), hasLength(3), reason: q.text);
        expect(q.options.where((o) => o.correct), hasLength(1), reason: q.text);
      }
    });

    test('every wrong answer explains why and gives a hint; every answer has a reason', () {
      for (final q in questions) {
        for (final o in q.options) {
          expect(o.why.trim(), isNotEmpty, reason: '${q.text} / ${o.label}');
          if (!o.correct) expect(o.hint?.trim(), isNotEmpty, reason: '${q.text} / ${o.label}');
        }
      }
    });
  });

  group('lessons', () {
    test('every chapter teaches before it quizzes', () {
      for (final c in kChapters) {
        expect(c.lesson, isNotEmpty, reason: c.id);
        expect(c.questions, isNotEmpty, reason: c.id);
      }
      expect(kChapters.map((c) => c.id).toSet(), hasLength(kChapters.length));
    });

    test('every diagram is used by some slide', () {
      final used = {for (final c in kChapters) ...c.lesson.map((s) => s.visual)};
      expect(used, containsAll(LessonVisual.values));
    });

    test('teach the correct imperial conversions', () {
      for (final fact in [
        '12 inches make 1 foot',
        '3 feet make 1 yard',
        '2 cups make 1 pint',
        '2 pints make 1 quart',
        '4 quarts make 1 gallon',
        '32 °F, water freezes',
      ]) {
        expect(lessonText, contains(fact));
      }
    });
  });

  test('quiz answers agree with what the lessons teach', () {
    String answerTo(String questionPart) =>
        questions.firstWhere((q) => q.text.contains(questionPart)).correctOption.label;

    expect(answerTo('How many inches make 1 foot'), '12 inches');
    expect(answerTo('How many cups fill up 1 pint'), '2 cups');
    expect(answerTo('How many quarts fill up 1 gallon'), '4 quarts');
    expect(answerTo('does water freeze'), '32 °F');
  });
}
