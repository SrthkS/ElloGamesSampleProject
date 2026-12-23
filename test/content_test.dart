import 'package:biscuit_picnic/content/content.dart';
import 'package:biscuit_picnic/content/models.dart';
import 'package:biscuit_picnic/services/answer_match.dart';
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
        expect(c.steps.first, isA<LessonSlide>(), reason: c.id);
        // Never a long lecture: at most two slides in a row.
        for (var i = 2; i < c.steps.length; i++) {
          expect(c.steps.sublist(i - 2, i + 1).every((s) => s is LessonSlide), isFalse, reason: '${c.id} step $i');
        }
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

  test('tapping measures out the exact conversion', () {
    int taps(LessonVisual v) => [for (final c in kChapters) ...c.lesson].firstWhere((s) => s.visual == v).taps;
    expect(taps(LessonVisual.foot), 12);
    expect(taps(LessonVisual.yard), 3);
    expect(taps(LessonVisual.pint), 2);
    expect(taps(LessonVisual.quart), 2);
    expect(taps(LessonVisual.gallon), 4);
  });

  test('conversions are taught before they are asked', () {
    for (final (fact, question) in [
      ('12 inches make 1 foot', 'How many inches make 1 foot'),
      ('2 cups make 1 pint', 'How many cups fill up 1 pint'),
      ('4 quarts make 1 gallon', 'How many quarts fill up 1 gallon'),
      ('32 °F, water freezes', 'does water freeze'),
    ]) {
      final steps = kChapters.expand((c) => c.steps).toList();
      expect(
        steps.indexWhere((s) => s is LessonSlide && s.text.contains(fact)),
        lessThan(steps.indexWhere((s) => s is Question && s.text.contains(question))),
        reason: question,
      );
    }
  });

  test('every answer can be picked by saying it', () {
    for (final q in questions) {
      final labels = [for (final o in q.options) o.label];
      for (var i = 0; i < labels.length; i++) {
        expect(matchChoice(labels[i], labels), i, reason: '${q.text} / ${labels[i]}');
      }
    }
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
