final _firstLetter = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Two letters for an avatar or a business tile. Businesses take the first
/// two words ('Kigali Heights Lounge' → 'KH'); people pass [lastWord] for the
/// first and last name ('Jean Paul Niyonzima' → 'JN'). One word gives its
/// first two letters.
String initialsOf(String? name, {bool lastWord = false}) {
  final words = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .map((w) => _firstLetter.firstMatch(w) == null ? '' : w)
      .where((w) => w.isNotEmpty)
      .toList(growable: false);
  if (words.isEmpty) return '';
  String lead(String word) => _firstLetter.firstMatch(word)!.group(0)!;
  if (words.length == 1) {
    final letters = _firstLetter
        .allMatches(words.first)
        .take(2)
        .map((m) => m.group(0)!)
        .join();
    return letters.toUpperCase();
  }
  final second = lastWord ? words.last : words[1];
  return '${lead(words.first)}${lead(second)}'.toUpperCase();
}

/// The client avatar rule (Canvas 3 Clients): the first letters of the first
/// two words, splitting on spaces and hyphens ('Jean-Paul Habineza' → 'JP');
/// one word gives one letter ('Mutesi' → 'M').
String clientInitials(String? name) => (name ?? '')
    .trim()
    .split(RegExp(r'[\s-]+'))
    .map((w) => _firstLetter.firstMatch(w)?.group(0))
    .nonNulls
    .take(2)
    .join()
    .toUpperCase();
