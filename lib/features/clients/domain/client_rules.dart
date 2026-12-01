import 'dart:math';

import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';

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

final _random = Random.secure();

/// A random (version 4) UUID. A New client form sends the same one on every
/// try, so a retry after a lost answer gets the created client back instead
/// of "already exists".
String newClientId() {
  final bytes = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')]
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// The board's search: a client matches when its name, phone, email or TIN,
/// lower-cased and without whitespace, contains the query treated the same
/// way. Keeps [clients]' order.
List<Client> filterClients(List<Client> clients, String query) {
  final q = query.toLowerCase().replaceAll(RegExp(r'\s'), '');
  if (q.isEmpty) return clients;
  return clients.where((c) => c.searchKey.contains(q)).toList();
}

/// Spaces and hyphens removed; what the form sends and checks.
String clientPhoneDigits(String raw) =>
    raw.trim().replaceAll(RegExp(r'[\s-]'), '');

/// A stored 10-digit number grouped 4-3-3 ("0788 452 145"); anything else
/// ("+250788452145", short numbers) as stored.
String displayClientPhone(String phone) {
  final value = phone.trim();
  return RegExp(r'^\d{10}$').hasMatch(value) ? formatPhoneDigits(value) : value;
}

/// The list's masked phone ("078•••2145", "+250•••2145").
String maskClientPhone(String phone) => maskPhoneTail(phone);

enum ClientPhoneProblem {
  /// "Enter a phone number, like 0788 123 456."
  empty,

  /// "Use digits only, like 0788 123 456."
  notDigits,

  /// "Enter all 10 digits, like 0788 123 456."
  short,
}

/// The canvas rule, in order: something typed, digits with an optional
/// leading +, at least 10 characters. Null when the number is fine.
ClientPhoneProblem? checkClientPhone(String raw) {
  final digits = clientPhoneDigits(raw);
  if (digits.isEmpty) return ClientPhoneProblem.empty;
  if (!RegExp(r'^\+?\d+$').hasMatch(digits)) {
    return ClientPhoneProblem.notDigits;
  }
  if (digits.length < 10) return ClientPhoneProblem.short;
  return null;
}

final _email = RegExp(r'^\S+@\S+\.\S+$');

/// Empty is fine (the email is optional).
bool isValidClientEmail(String raw) {
  final value = raw.trim();
  return value.isEmpty || _email.hasMatch(value);
}

/// Null for an empty or blank field (sent as null, read as "Not added").
String? optionalText(String raw) {
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

/// The Phone number field: keeps digits, `+`, spaces and hyphens. A plain
/// local number (digits only, at most 10) is grouped 4-3-3 as it is typed;
/// anything else stays as typed. Deleting a space deletes the digit before
/// it.
class ClientPhoneInputFormatter extends TextInputFormatter {
  const ClientPhoneInputFormatter();

  static final _notAllowed = RegExp(r'[^\d+\s-]');
  static final _localDigits = RegExp(r'^\d{0,10}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, newValue.text.length)
        : newValue.text.length;
    final before = newValue.text
        .substring(0, caret)
        .replaceAll(_notAllowed, '');
    final text = newValue.text.replaceAll(_notAllowed, '');

    var compact = text.replaceAll(' ', '');
    if (!_localDigits.hasMatch(compact)) {
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: before.length),
      );
    }

    var digitsBefore = before.replaceAll(' ', '').length;
    final oldCompact = oldValue.text.replaceAll(' ', '');
    if (compact == oldCompact &&
        newValue.text.length < oldValue.text.length &&
        digitsBefore > 0) {
      compact =
          compact.substring(0, digitsBefore - 1) +
          compact.substring(digitsBefore);
      digitsBefore--;
    }

    final grouped = formatPhoneDigits(compact);
    var offset = 0;
    for (var seen = 0; offset < grouped.length && seen < digitsBefore;) {
      if (grouped[offset] != ' ') seen++;
      offset++;
    }
    return TextEditingValue(
      text: grouped,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
