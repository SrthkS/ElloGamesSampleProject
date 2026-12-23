/// Works out which choice a child said. Pure Dart, so it is easy to test.
library;

import '../content/numbers.dart';

/// How speech recognition often spells a number said on its own.
const _soundsLike = {'to': 2, 'too': 2, 'for': 4, 'won': 1, 'tree': 3, 'free': 3};
const _fillers = {'a', 'an', 'the', 'it', 'is', 'just', 'we', 'have', 'or'};

/// Lowercase words with plurals trimmed and numbers as digits:
/// "Thirty-two degrees" -> [32, degree].
List<String> speechTokens(String text) {
  final words = text.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim().split(' ')..remove('');
  final out = <String>[];
  int? number;
  void flush() {
    if (number != null) out.add('$number');
    number = null;
  }

  for (final word in words) {
    final value = int.tryParse(word) ?? numberValue(word) ?? (words.length <= 2 ? _soundsLike[word] : null);
    if (value != null) {
      // "Thirty" then "two" is 32; "one" then "two" is two numbers.
      final joins = number != null && value > 0 && value < 10 && number! >= 20 && number! % 10 == 0;
      if (joins) {
        number = number! + value;
      } else {
        flush();
        number = value;
      }
    } else if (word == 'hundred') {
      number = (number ?? 1) * 100;
    } else {
      flush();
      out.add(_singular(word));
    }
  }
  flush();
  return out;
}

String _singular(String w) {
  if (w == 'feet') return 'foot';
  if (w.endsWith('ches')) return w.substring(0, w.length - 2);
  return w.length > 3 && w.endsWith('s') && !w.endsWith('ss') ? w.substring(0, w.length - 1) : w;
}

/// The index of the choice the child said, or null if it's unclear. Only
/// words that belong to a single choice count, so "the big inches one" works
/// but "cups" doesn't pick between "2 cups" and "4 cups".
int? matchChoice(String heard, List<String> labels) {
  final said = speechTokens(heard).toSet();
  if (said.contains('not')) return null;
  final tokens = [for (final label in labels) speechTokens(label).toSet().difference(_fillers)];
  final hits = [
    for (var i = 0; i < labels.length; i++)
      if (tokens[i].any((t) => said.contains(t) && tokens.where((o) => o.contains(t)).length == 1)) i,
  ];
  if (hits.length == 1) return hits.single;
  if (hits.length > 1) return null;

  const places = [{'first', 'top'}, {'second', 'middle'}, {'third', 'last', 'bottom'}];
  final spots = [
    for (var i = 0; i < labels.length && i < places.length; i++)
      if (said.intersection(places[i]).isNotEmpty) i,
  ];
  return spots.length == 1 ? spots.single : null;
}

bool _saysAny(String heard, Set<String> words) => speechTokens(heard).toSet().intersection(words).isNotEmpty;

bool saysYes(String heard) =>
    !_saysAny(heard, {'no', 'nope', 'not'}) &&
    _saysAny(heard, {'yes', 'yeah', 'yep', 'yup', 'yay', 'sure', 'ok', 'okay', 'go', 'ready', 'help', 'play'});

bool saysRepeat(String heard) => _saysAny(heard, {'again', 'repeat', 'what', 'pardon'});
