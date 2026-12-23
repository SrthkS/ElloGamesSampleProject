/// Numbers as words, shared by the lip-sync and the voice answers.
library;

const _small = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', //
  'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen',
];
const _tens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];

/// 0 to 199 in words, e.g. 32 -> "thirty two".
String numberWords(int n) {
  if (n >= 100) return n == 100 ? 'one hundred' : 'one hundred ${numberWords(n - 100)}';
  if (n < 20) return _small[n];
  return n % 10 == 0 ? _tens[n ~/ 10] : '${_tens[n ~/ 10]} ${_small[n % 10]}';
}

/// The value of a single number word, or null.
int? numberValue(String word) {
  final small = _small.indexOf(word);
  if (small >= 0) return small;
  final ten = word.isEmpty ? -1 : _tens.indexOf(word);
  return ten >= 0 ? ten * 10 : null;
}
