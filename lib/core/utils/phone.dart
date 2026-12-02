import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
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

/// `0788123456` → `0788 •••456` (first 4, then the last 3). Usernames and
/// emails are shown as they are.
String maskPhone(String phone) {
  if (phone.trim().isEmpty || looksLikeUsername(phone)) return phone.trim();
  final digits = normalizePhoneDigits(phone);
  if (digits.length < 8) return formatPhoneDigits(digits);
  return '${digits.substring(0, 4)} •••${digits.substring(digits.length - 3)}';
}

/// `0788123456` → `0788 123 456` for display; usernames unchanged.
String displayPhone(String phone) => looksLikeUsername(phone)
    ? phone.trim()
    : formatPhoneDigits(normalizePhoneDigits(phone));

/// The masked number in tabular figures, read digit-group by group.
class MaskedPhone extends StatelessWidget {
  const MaskedPhone(this.phone, {super.key, this.style});

  final String phone;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text(
      maskPhone(phone),
      style: (style ?? const TextStyle()).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// The Clients list mask: `0788452145` → `078•••2145`, `+250788452145` →
/// `+250•••2145`; numbers shorter than 8 characters as stored. Spaces and
/// hyphens are ignored. Screen readers get [phoneTail] instead of bullets.
String maskPhoneTail(String phone) {
  final value = phone.trim().replaceAll(RegExp(r'[\s\-]'), '');
  if (value.length < 8) return phone.trim();
  final head = value.startsWith('+') ? 4 : 3;
  return '${value.substring(0, head)}•••${value.substring(value.length - 4)}';
}

/// The last 4 digits, for "phone ending 2145"; null without 4 digits.
String? phoneTail(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  return digits.length < 4 ? null : digits.substring(digits.length - 4);
}

// ---- Contact phones (clients and suppliers): stored as typed, without
// spaces or hyphens; no Rwandan-mobile rule. ----

/// Spaces and hyphens removed: what client and supplier forms send and
/// check.
String contactPhoneDigits(String raw) =>
    raw.trim().replaceAll(RegExp(r'[\s-]'), '');

/// A stored 10-digit number grouped 4-3-3 ("0788 452 145"); anything else
/// ("+250788452145", short numbers) as stored.
String displayContactPhone(String phone) {
  final value = phone.trim();
  return RegExp(r'^\d{10}$').hasMatch(value) ? formatPhoneDigits(value) : value;
}

enum ClientPhoneProblem {
  /// "Enter a phone number, like 0788 123 456."
  empty,

  /// "Use digits only, like 0788 123 456."
  notDigits,

  /// "Enter all 10 digits, like 0788 123 456."
  short,
}

/// The Clients rule (Canvas 3), in order: something typed, digits with an
/// optional leading +, at least 10 characters. Null when the number is fine.
ClientPhoneProblem? checkClientPhone(String raw) {
  final digits = contactPhoneDigits(raw);
  if (digits.isEmpty) return ClientPhoneProblem.empty;
  if (!RegExp(r'^\+?\d+$').hasMatch(digits)) {
    return ClientPhoneProblem.notDigits;
  }
  if (digits.length < 10) return ClientPhoneProblem.short;
  return null;
}

enum SupplierPhoneProblem {
  /// "Phone is required."
  empty,

  /// "Enter a phone number with digits only, like 0788 123 456."
  invalid,
}

final _supplierPhone = RegExp(r'^[+0-9][0-9 \-]{8,}$');

/// The Suppliers rule (Canvas 4): a `+` or a digit, then at least 8 digits,
/// spaces or hyphens. Null when the number is fine. Save sends
/// [contactPhoneDigits] (at most 20 characters, the column's size).
SupplierPhoneProblem? checkSupplierPhone(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return SupplierPhoneProblem.empty;
  return _supplierPhone.hasMatch(value) ? null : SupplierPhoneProblem.invalid;
}

/// A contact's Phone field: keeps digits, `+`, spaces and hyphens. A plain
/// local number (digits only, at most 10) is grouped 4-3-3 as it is typed;
/// anything else stays as typed. Deleting a space deletes the digit before
/// it.
class ContactPhoneInputFormatter extends TextInputFormatter {
  const ContactPhoneInputFormatter();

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
