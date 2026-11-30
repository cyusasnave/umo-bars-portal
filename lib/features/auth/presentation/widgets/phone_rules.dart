import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';

/// Rwandan mobile numbers: 10 digits starting 072, 073, 078 or 079.
final rwandaPhonePattern = RegExp(r'^07[2389]\d{7}$');

final _usernameMarker = RegExp(r'[A-Za-z@]');

/// A letter or `@` means a username or email (staff and admin accounts): no
/// phone rules apply to it.
bool looksLikeUsername(String raw) => _usernameMarker.hasMatch(raw);

/// Strips spaces, dashes and other separators and turns a leading `+250` /
/// `250` into `0`. Returns digits only.
String normalizePhoneDigits(String raw) {
  var value = raw.trim().replaceAll(RegExp(r'[\s\-().]'), '');
  if (value.startsWith('+250')) {
    value = '0${value.substring(4)}';
  } else if (value.startsWith('250') && value.length > 3) {
    value = '0${value.substring(3)}';
  }
  return value.replaceAll(RegExp(r'\D'), '');
}

/// What goes to the server as `emailOrUsername` / `username`.
String normalizeUsername(String raw) =>
    looksLikeUsername(raw) ? raw.trim() : normalizePhoneDigits(raw);

bool isValidRwandaPhone(String raw) =>
    rwandaPhonePattern.hasMatch(normalizePhoneDigits(raw));

/// `0788123456` → `0788 123 456` (groups 4-3-3 as digits arrive).
String formatPhoneDigits(String digits) {
  final d = digits.length > 10 ? digits.substring(0, 10) : digits;
  if (d.length <= 4) return d;
  if (d.length <= 7) return '${d.substring(0, 4)} ${d.substring(4)}';
  return '${d.substring(0, 4)} ${d.substring(4, 7)} ${d.substring(7)}';
}

enum PhoneCheckKind {
  empty,

  /// Two or more digits that don't start with 07.
  wrongPrefix,

  /// Starts right but has fewer than 10 digits.
  incomplete,

  /// 10 digits starting 07 but not 072/073/078/079.
  wrongOperator,
  valid,

  /// Contains a letter or `@`: not checked as a phone.
  username,
}

class PhoneCheck {
  const PhoneCheck(this.kind, {this.digitsLeft = 0});

  final PhoneCheckKind kind;

  /// For [PhoneCheckKind.incomplete].
  final int digitsLeft;

  bool get isValid =>
      kind == PhoneCheckKind.valid || kind == PhoneCheckKind.username;
}

PhoneCheck checkPhone(String raw, {bool allowUsername = false}) {
  if (allowUsername && looksLikeUsername(raw)) {
    return raw.trim().isEmpty
        ? const PhoneCheck(PhoneCheckKind.empty)
        : const PhoneCheck(PhoneCheckKind.username);
  }
  final digits = normalizePhoneDigits(raw);
  if (digits.isEmpty) return const PhoneCheck(PhoneCheckKind.empty);
  if (digits.length >= 2 && !digits.startsWith('07')) {
    return const PhoneCheck(PhoneCheckKind.wrongPrefix);
  }
  if (digits.length < 10) {
    return PhoneCheck(
      PhoneCheckKind.incomplete,
      digitsLeft: 10 - digits.length,
    );
  }
  return rwandaPhonePattern.hasMatch(digits)
      ? const PhoneCheck(PhoneCheckKind.valid)
      : const PhoneCheck(PhoneCheckKind.wrongOperator);
}

/// The error under the field after submit, or null when the number is fine.
String? phoneErrorText(
  AppLocalizations l10n,
  String raw, {
  bool allowUsername = false,
}) {
  final check = checkPhone(raw, allowUsername: allowUsername);
  return switch (check.kind) {
    PhoneCheckKind.valid || PhoneCheckKind.username => null,
    PhoneCheckKind.wrongPrefix => l10n.authPhoneErrorPrefix,
    _ => l10n.authPhoneErrorIncomplete,
  };
}

/// Live guidance while typing: "Enter 3 more digits." → "Looks right".
/// Returns [emptyHint] (or null) before anything is typed.
String? phoneGuidanceText(
  AppLocalizations l10n,
  String raw, {
  String? emptyHint,
  bool allowUsername = false,
}) {
  final check = checkPhone(raw, allowUsername: allowUsername);
  return switch (check.kind) {
    PhoneCheckKind.empty => emptyHint,
    PhoneCheckKind.wrongPrefix => l10n.authPhoneErrorPrefix,
    PhoneCheckKind.incomplete => l10n.authPhoneDigitsLeft(check.digitsLeft),
    PhoneCheckKind.wrongOperator => l10n.authPhoneWrongOperator,
    PhoneCheckKind.valid => l10n.authPhoneLooksRight,
    PhoneCheckKind.username => null,
  };
}

/// Keeps the phone field to 10 digits shown as `0788 123 456`. With
/// [allowUsername], text containing a letter or `@` is left as typed.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter({this.allowUsername = false});

  final bool allowUsername;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (allowUsername && looksLikeUsername(newValue.text)) return newValue;

    var digits = normalizePhoneDigits(newValue.text);
    // Deleting a space should delete the digit before it.
    final oldDigits = normalizePhoneDigits(oldValue.text);
    if (digits == oldDigits &&
        newValue.text.length < oldValue.text.length &&
        digits.isNotEmpty) {
      digits = digits.substring(0, digits.length - 1);
    }
    if (digits.length > 10) digits = digits.substring(0, 10);
    final text = formatPhoneDigits(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
