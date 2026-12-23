import 'package:biscuit_picnic/services/answer_match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const inches = ['3 inches', '12 inches', '100 inches'];
  const degrees = ['32 °F', '100 °F', '70 °F'];
  const units = ['Miles', 'Gallons', 'Inches'];

  test('numbers match as words, digits, or part of a sentence', () {
    expect(matchChoice('twelve', inches), 1);
    expect(matchChoice('12', inches), 1);
    expect(matchChoice("I think it's twelve inches!", inches), 1);
    expect(matchChoice('a hundred', inches), 2);
    expect(matchChoice('thirty two degrees', degrees), 0);
    expect(matchChoice('32°F', degrees), 0);
    expect(matchChoice('one hundred', degrees), 1);
  });

  test('a short number is understood even when heard as another word', () {
    const cups = ['4 cups', '2 cups', '10 cups'];
    expect(matchChoice('to', cups), 1);
    expect(matchChoice('for', cups), 0);
    expect(matchChoice('I want to pour cups', cups), isNull);
  });

  test('words match with or without plurals and extra words', () {
    expect(matchChoice('mile', units), 0);
    expect(matchChoice('um the inches one', units), 2);
    expect(matchChoice('foot', ['1 foot', '1 mile', '1 inch']), 0);
    expect(matchChoice('hot or cold', ['How long something is', 'How hot or cold it is', 'How much juice we have']), 1);
  });

  test('places on the screen work too', () {
    expect(matchChoice('the top one', units), 0);
    expect(matchChoice('the last one', units), 2);
  });

  test('unclear answers pick nothing', () {
    for (final heard in ['', 'banana', 'miles or inches', 'not miles', 'inches']) {
      expect(matchChoice(heard, heard == 'inches' ? inches : units), isNull, reason: heard);
    }
  });

  test('yes and repeat', () {
    expect(saysYes('Yes!'), isTrue);
    expect(saysYes("okay let's go"), isTrue);
    expect(saysYes('no'), isFalse);
    expect(saysRepeat('say it again'), isTrue);
    expect(saysRepeat('miles'), isFalse);
  });
}
