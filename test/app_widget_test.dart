import 'package:biscuit_picnic/content/models.dart';
import 'package:biscuit_picnic/game/game_controller.dart';
import 'package:biscuit_picnic/ui/app.dart';
import 'package:biscuit_picnic/ui/theme.dart';
import 'package:biscuit_picnic/ui/visuals/lesson_visuals.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Runs on a phone-sized screen (iPhone 14: 390×844 points at 3x).
Future<GameController> pumpGame(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final game = makeGame();
  await tester.pumpWidget(BiscuitApp(controller: game, animate: false));
  return game;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> toQuestions(WidgetTester tester, GameController game) async {
  await tapKey(tester, 'stop-${game.nextChapterIndex}');
  await tapKey(tester, 'go');
  while (game.screen == GameScreen.lesson) {
    await tapKey(tester, 'next');
  }
}

int correctIndex(GameController g) => g.options.indexWhere((o) => o.correct);

void main() {
  testWidgets('title, story, and map', (tester) async {
    final game = await pumpGame(tester);
    expect(find.text('Measuring Picnic'), findsOneWidget);

    await tapKey(tester, 'start');
    expect(find.textContaining('Puddle Hollow', findRichText: true), findsOneWidget);
    while (game.screen == GameScreen.story) {
      await tapKey(tester, 'next');
    }

    expect(find.text('Puddle Hollow Map'), findsOneWidget);
    expect(find.text('Ruler Road'), findsOneWidget);

    await tapKey(tester, 'stop-2'); // locked
    expect(game.screen, GameScreen.map);
  });

  testWidgets('lesson slides teach before the first question', (tester) async {
    final game = await pumpGame(tester);
    skipToMap(game);
    await tester.pumpAndSettle();

    await tapKey(tester, 'stop-0');
    await tapKey(tester, 'go');
    expect(find.text('The Inch'), findsOneWidget);
    expect(find.byKey(const Key('back')), findsNothing);

    await tapKey(tester, 'next');
    expect(find.text('The Foot'), findsOneWidget);
    await tapKey(tester, 'back');
    expect(find.text('The Inch'), findsOneWidget);
  });

  testWidgets('wrong answer shows the hint; right answer shows praise and a star', (tester) async {
    final game = await pumpGame(tester);
    skipToMap(game);
    await tester.pumpAndSettle();
    await toQuestions(tester, game);

    final wrongIdx = correctIndex(game) == 0 ? 1 : 0;
    final wrong = game.options[wrongIdx];
    await tapKey(tester, 'choice-$wrongIdx');
    expect(find.text(wrong.why), findsOneWidget);
    expect(find.text('💡 ${wrong.hint}'), findsOneWidget);
    expect(find.byKey(const Key('next')), findsNothing);

    final right = game.options[correctIndex(game)];
    await tapKey(tester, 'choice-${correctIndex(game)}');
    expect(find.text(right.why), findsOneWidget);
    expect(find.text('⭐ 1'), findsOneWidget);
    expect(find.text('Next question  ➜'), findsOneWidget);
  });

  testWidgets('a full playthrough reaches the picnic', (tester) async {
    final game = await pumpGame(tester);
    await tapKey(tester, 'start');
    while (game.screen == GameScreen.story) {
      await tapKey(tester, 'next');
    }
    while (game.screen != GameScreen.finale) {
      await toQuestions(tester, game);
      while (game.screen == GameScreen.question) {
        await tapKey(tester, 'choice-${correctIndex(game)}');
        await tapKey(tester, 'next');
      }
      await tapKey(tester, 'go');
    }

    expect(find.text('Picnic Time!'), findsOneWidget);
    expect(find.text('⭐ 12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every lesson diagram draws without errors', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: GameScope(
        controller: makeGame(),
        animate: false,
        child: Scaffold(
          body: SingleChildScrollView(child: Column(children: [for (final v in LessonVisual.values) LessonDiagram(v)])),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  });
}
