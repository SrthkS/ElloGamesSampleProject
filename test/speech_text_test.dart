import 'package:biscuit_picnic/content/narration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('drops bold markers and emoji', () {
    expect(speechText('🍋 **2 cups make 1 pint.** ✨'), '2 cups make 1 pint.');
  });

  test('reads °F and ≈ as words', () {
    expect(speechText('At **32 °F**, water freezes.'), 'At 32 degrees Fahrenheit, water freezes.');
    expect(speechText('1 mile ≈ 20 minutes'), '1 mile about 20 minutes');
  });

  test('collapses leftover whitespace', () {
    expect(speechText('  Yay!   🎉  You got it!  '), 'Yay! You got it!');
  });
}
