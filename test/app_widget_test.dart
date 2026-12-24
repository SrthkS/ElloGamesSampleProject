import 'package:biscuit_picnic/content/content.dart';
import 'package:biscuit_picnic/content/models.dart';
import 'package:biscuit_picnic/content/narration.dart';
import 'package:biscuit_picnic/game/game_controller.dart';
import 'package:biscuit_picnic/services/mouth.dart';
import 'package:biscuit_picnic/ui/app.dart';
import 'package:biscuit_picnic/ui/stage.dart';
import 'package:biscuit_picnic/ui/visuals/lesson_visuals.dart';
import 'package:biscuit_picnic/ui/visuals/pictures.dart';
import 'package:biscuit_picnic/ui/widgets/biscuit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const phone = Size(390, 844), smallPhone = Size(320, 568), sideways = Size(844, 390), tablet = Size(1024, 1366);

Future<GameController> pumpGame(WidgetTester tester, {Size size = phone, bool animate = false}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final game = makeGame();
  addTearDown(game.dispose);
  await tester.pumpWidget(BiscuitApp(controller: game, animate: animate));
  return game;
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// Plays the whole game by tapping, calling [each] on every screen.
Future<void> playThrough(WidgetTester tester, GameController game, void Function() each) async {
  await tapKey(tester, 'start');
  while (game.screen != GameScreen.finale) {
    each();
    switch (game.screen) {
      case GameScreen.map:
        await tapKey(tester, 'stop-${game.nextChapterIndex}');
      case GameScreen.question:
        final wrong = game.options.indexWhere((o) => !o.correct);
        await tapKey(tester, 'choice-$wrong');
        await tapKey(tester, 'choice-${game.options.indexWhere((o) => o.correct)}');
        await tapKey(tester, 'next');
      default:
        await tapKey(tester, 'next');
    }
  }
  each();
}

void main() {
  for (final (name, size) in [('phone', phone), ('small phone', smallPhone), ('sideways', sideways), ('tablet', tablet)]) {
    testWidgets('a full playthrough fits on a $name, with Biscuit always there', (tester) async {
      final game = await pumpGame(tester, size: size);
      await playThrough(tester, game, () {
        final biscuit = tester.getRect(find.byType(Biscuit));
        expect(biscuit.bottom, size.height, reason: game.screen.name);
        expect(tester.takeException(), isNull, reason: game.screen.name);
      });
      expect(find.byType(PicnicScene), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });
  }

  testWidgets('the answer boxes take exactly the place of the story picture', (tester) async {
    final game = await pumpGame(tester);
    await tapKey(tester, 'start');
    expect(find.byType(StageCard), findsNothing, reason: 'the first page has nothing on top');
    await tapKey(tester, 'next');
    final story = tester.getRect(find.byType(StageCard));

    skipToMap(game);
    toFirstQuestion(game);
    await tester.pumpAndSettle();
    final first = tester.getRect(find.byKey(const Key('choice-0')));
    final last = tester.getRect(find.byKey(const Key('choice-2')));
    expect(first.topLeft, story.topLeft);
    expect(last.bottomRight, story.bottomRight);
  });

  for (final (name, size) in [('phone', phone), ('small phone', smallPhone), ('tablet', tablet), ('wide window', const Size(1366, 768))]) {
    testWidgets('the center is a square on a $name', (tester) async {
      final game = await pumpGame(tester, size: size);
      await playThrough(tester, game, () {
        final stage = tester.getSize(find.byType(Stage));
        expect(stage.width, moreOrLessEquals(stage.height), reason: game.screen.name);
      });
    });
  }

  testWidgets('from the picnic, the only way on is a new story with no stars', (tester) async {
    final game = await pumpGame(tester);
    await playThrough(tester, game, () {});
    expect(game.stars, kTotalStars);
    expect(find.byKey(const Key('mapButton')).hitTestable(), findsNothing);
    await tapKey(tester, 'playAgain');
    expect((game.screen, game.stars), (GameScreen.story, 0));
  });

  testWidgets('the words only appear when the sound is off', (tester) async {
    final game = await pumpGame(tester);
    await tapKey(tester, 'start');
    expect(find.byKey(const Key('caption')), findsNothing);
    await tapKey(tester, 'soundButton');
    expect(find.textContaining('Puddle Hollow'), findsOneWidget);
    expect(game.soundOn, isFalse);
  });

  testWidgets('sound off still fits on a small phone', (tester) async {
    final game = await pumpGame(tester, size: smallPhone);
    game.toggleSound();
    await tester.pumpAndSettle();
    await playThrough(tester, game, () => expect(tester.takeException(), isNull, reason: game.screen.name));
  });

  testWidgets('Biscuit animates through every mood without errors', (tester) async {
    final game = await pumpGame(tester, animate: true);
    skipToMap(game);
    toFirstQuestion(game);
    for (final mood in Mood.values) {
      game.mood = mood;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets("Biscuit's lips meet for M, B and P in every mood", (tester) async {
    final game = await pumpGame(tester, animate: true);
    final narrator = game.narrator as FakeNarrator;
    double open() => tester
        .widgetList<CustomPaint>(find.descendant(of: find.byType(Biscuit), matching: find.byType(CustomPaint)))
        .map((w) => w.painter)
        .whereType<BiscuitPainter>()
        .single
        .pose
        .mouthOpen;
    Future<void> hold(Mouth mouth, int frames) async {
      narrator.mouth = mouth;
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    for (final mood in Mood.values) {
      game.mood = mood;
      await hold(Mouth.ah, 20);
      expect(open(), greaterThan(30), reason: '$mood');
      await hold(Mouth.closed, 3);
      expect(open(), lessThan(3), reason: '$mood');
    }
  });

  testWidgets('every picture and background is in the app', (tester) async {
    await tester.runAsync(() async {
      for (final asset in [
        for (final p in Pic.values) Art.pic(p),
        for (final b in Backdrop.values) ...[Art.backdrop(b, wide: false), Art.backdrop(b, wide: true)],
        Art.mapGround,
        Art.picnicScene,
      ]) {
        final image = await decodeImageFromList((await rootBundle.load(asset)).buffer.asUint8List());
        expect(image.width, greaterThan(400), reason: asset);
        image.dispose();
      }
    });
    for (final chapter in kChapters) {
      expect(Backdrop.values.map((b) => b.name), contains(chapter.id));
    }
  });

  testWidgets('every drawing paints without errors', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SingleChildScrollView(
        child: Column(children: [
          for (final v in LessonVisual.values) FittedBox(child: LessonDiagram(v)),
          for (final p in Pic.values) SizedBox.square(dimension: 80, child: Picture(p)),
        ]),
      ),
    ));
    expect(tester.takeException(), isNull);
  });
}
