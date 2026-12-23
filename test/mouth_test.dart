import 'package:biscuit_picnic/services/mouth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<Mouth> shapes(String word) => [for (final m in wordMouths(word)) m.mouth];
  List<Mouth> vowels(String word) => shapes(word)..removeWhere((m) => m == Mouth.soft || m == Mouth.closed);

  test('vowels make their own shape', () {
    expect(vowels('cat'), [Mouth.ah]);
    expect(vowels('ten'), [Mouth.eh]);
    expect(vowels('feet'), [Mouth.ee]);
    expect(vowels('hot'), [Mouth.oh]);
    expect(vowels('spoon'), [Mouth.oo]);
  });

  test('a silent E makes the vowel long and has no shape of its own', () {
    expect(vowels('mile'), [Mouth.ah, Mouth.ee]);
    expect(vowels('cake'), [Mouth.eh, Mouth.ee]);
  });

  test('lips close for M, B and P', () {
    expect(shapes('map').first, Mouth.closed);
    expect(shapes('map').last, Mouth.closed);
  });

  test('tricky words and numbers follow their sound, not their spelling', () {
    expect(vowels('two'), [Mouth.oo]);
    expect(vowels('2'), vowels('two'));
    expect(vowels('12'), vowels('twelve'));
  });

  test('cues stay in order and the mouth rests at the end', () {
    const line = "Hooray! Let's measure 12 inches.";
    final cues = mouthCues(line, estimateCharMs(line));
    for (var i = 1; i < cues.length; i++) {
      expect(cues[i].ms, greaterThanOrEqualTo(cues[i - 1].ms));
    }
    expect(cues.last.mouth, Mouth.rest);
    expect(shapeAt(cues, 1 << 30), Mouth.rest);
  });
}
