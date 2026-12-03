import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';

/// The portal's employee phone rule: digits, an optional leading +, spaces
/// and hyphens.
final employeePhonePattern = RegExp(r'^[+]?[\d\s-]+$');

/// auth's limits on names (150) and the username (45).
const kEmployeeNameMax = 150;
const kEmployeeUsernameMax = 45;

/// The portal's sanitising: spaces and hyphens removed.
String stripPhoneSeparators(String raw) =>
    raw.trim().replaceAll(RegExp(r'[\s-]'), '');

/// What the employee form saves as `username`: the number exactly as the
/// app's sign-in reads it, so "+250 788 123 456" is saved as "0788123456"
/// and the employee can sign in on the app (owner, 2/12, answer 7). No
/// country code is ever added.
String employeeUsername(String raw) => normalizePhoneDigits(raw);

/// The invented, unique email the portal sends with a new employee.
String employeeEmail(String username) => '$username@gmail.com';

enum EmployeePhoneProblem {
  /// "Phone number is required."
  empty,

  /// "Phone number can only contain digits, +, spaces and hyphens."
  invalidCharacters,
}

/// Null when [raw] (trimmed) can be saved.
EmployeePhoneProblem? checkEmployeePhone(String raw) {
  final value = raw.trim();
  if (stripPhoneSeparators(value).isEmpty) return EmployeePhoneProblem.empty;
  if (!employeePhonePattern.hasMatch(value) ||
      employeeUsername(value).isEmpty) {
    return EmployeePhoneProblem.invalidCharacters;
  }
  return null;
}

String? employeePhoneErrorText(AppLocalizations l10n, String raw) =>
    switch (checkEmployeePhone(raw)) {
      null => null,
      EmployeePhoneProblem.empty => l10n.empErrPhoneEmpty,
      EmployeePhoneProblem.invalidCharacters => l10n.empErrPhoneChars,
    };
