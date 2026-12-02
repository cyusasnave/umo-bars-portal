import 'package:umo_bars_portal/core/utils/ids.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';

export 'package:umo_bars_portal/core/utils/phone.dart'
    show ClientPhoneProblem, checkClientPhone;
export 'package:umo_bars_portal/core/utils/text.dart' show optionalText;

/// A–Z by name, ignoring case and accents (Canvas 3 Clients, like the
/// board's localeCompare): Éric sorts among the E names, not after Z.
List<Client> sortClients(Iterable<Client> clients) {
  final keyed = [
    for (final client in clients)
      (
        key: _sortKey(client.name),
        lower: client.name.toLowerCase(),
        client: client,
      ),
  ];
  keyed.sort((a, b) {
    final byKey = a.key.compareTo(b.key);
    if (byKey != 0) return byKey;
    // "Eric" and "Éric" keep a stable order.
    final byLower = a.lower.compareTo(b.lower);
    if (byLower != 0) return byLower;
    final exact = a.client.name.compareTo(b.client.name);
    return exact != 0 ? exact : a.client.id.compareTo(b.client.id);
  });
  return [for (final entry in keyed) entry.client];
}

String _sortKey(String name) {
  final key = StringBuffer();
  for (final unit in name.toLowerCase().codeUnits) {
    // Combining accents of a decomposed name ("E" + U+0301).
    if (unit >= 0x300 && unit <= 0x36f) continue;
    final char = String.fromCharCode(unit);
    final at = _accented.indexOf(char);
    key.write(at >= 0 ? _plain[at] : _ligatures[char] ?? char);
  }
  return key.toString();
}

// Each accented letter folds to the letter at the same index in _plain.
const _accented = 'àáâãäåāăąçćčďđèéêëēėęěìíîïīįñńňòóôõöøōőřšśťùúûüūůűųýÿžźż';
const _plain = 'aaaaaaaaacccddeeeeeeeeiiiiiinnnoooooooorsstuuuuuuuuyyzzz';
const _ligatures = {'æ': 'ae', 'œ': 'oe', 'ß': 'ss'};

/// A New client form sends the same id on every try, so a retry after a
/// lost answer gets the created client back instead of "already exists".
const newClientId = newRecordId;

/// The board's search: a client matches when its name, phone, email or TIN,
/// lower-cased and without whitespace, contains the query treated the same
/// way. Keeps [clients]' order.
List<Client> filterClients(List<Client> clients, String query) {
  final q = query.toLowerCase().replaceAll(RegExp(r'\s'), '');
  if (q.isEmpty) return clients;
  return clients.where((c) => c.searchKey.contains(q)).toList();
}

/// Spaces and hyphens removed; what the form sends and checks.
const clientPhoneDigits = contactPhoneDigits;

/// "0788 452 145" for a stored 10-digit number, else as stored.
const displayClientPhone = displayContactPhone;

/// The list's masked phone ("078•••2145", "+250•••2145").
String maskClientPhone(String phone) => maskPhoneTail(phone);

final _email = RegExp(r'^\S+@\S+\.\S+$');

/// Empty is fine (the email is optional).
bool isValidClientEmail(String raw) {
  final value = raw.trim();
  return value.isEmpty || _email.hasMatch(value);
}

/// The Phone number field's formatter (digits, +, spaces and hyphens; a
/// local number grouped 4-3-3).
typedef ClientPhoneInputFormatter = ContactPhoneInputFormatter;
