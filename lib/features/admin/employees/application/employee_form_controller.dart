import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/employee_rules.dart';

/// The employee form's fields, top to bottom (the order failed saves point
/// to).
enum EmpField { firstName, lastName, phone, roles }

@immutable
class _Values {
  const _Values({
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
    this.roleIds = const {},
  });

  final String firstName;
  final String lastName;
  final String phone;
  final Set<String> roleIds;
}

/// Keeps the phone to auth's 45-character username once spaces and hyphens
/// are removed; anything else is kept as typed, so the field can say what
/// is wrong.
final employeePhoneLengthFormatter = TextInputFormatter.withFunction(
  (oldValue, newValue) =>
      stripPhoneSeparators(newValue.text).length > kEmployeeUsernameMax
      ? oldValue
      : newValue,
);

/// The state of New employee / Update employee: the typed values, the
/// picked role ids and what the form started from.
///
/// Update starts from the list row ([seed]) and then from GET
/// /auth/user/{id} ([applyDetail]), which replaces each value the user
/// hasn't changed yet and supplies the current email the PATCH needs.
class EmployeeFormController extends ChangeNotifier {
  EmployeeFormController({this.employeeId}) {
    for (final field in [firstName, lastName, phone]) {
      field.addListener(_typed);
    }
  }

  final String? employeeId;

  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final phone = TextEditingController();

  bool get isEdit => employeeId != null;

  Set<String> _roleIds = {};
  _Values _base = const _Values();

  /// The username as stored, kept when the phone field is left untouched.
  String? _storedUsername;
  String _lastPhone = '';

  /// The fresh read on Update; its email goes back unchanged.
  EmployeeDetail? detail;

  /// Values are on screen (always for New; after the seed or the read on
  /// Update).
  bool get ready => !isEdit || _seeded;
  bool _seeded = false;

  /// The server's refusal of the phone ("Username already taken"), shown
  /// under the field until it is edited.
  String? get serverPhoneError => _serverPhoneError;
  String? _serverPhoneError;
  set serverPhoneError(String? value) {
    _serverPhoneError = value;
    notifyListeners();
  }

  Set<String> get roleIds => _roleIds;

  _Values get _current => _Values(
    firstName: firstName.text,
    lastName: lastName.text,
    phone: phone.text,
    roleIds: _roleIds,
  );

  bool get dirty {
    final now = _current;
    return now.firstName != _base.firstName ||
        now.lastName != _base.lastName ||
        now.phone != _base.phone ||
        !setEquals(now.roleIds, _base.roleIds);
  }

  void _typed() {
    if (phone.text != _lastPhone) {
      _lastPhone = phone.text;
      _serverPhoneError = null;
    }
    notifyListeners();
  }

  /// The list row, at once (only the first one counts).
  void seed(Employee employee) {
    if (_seeded) return;
    _apply(
      _Values(
        firstName: employee.firstName,
        lastName: employee.lastName,
        phone: displayContactPhone(employee.phone),
        roleIds: employee.roleIds,
      ),
      username: employee.phone,
    );
  }

  /// The fresh read: each value the user hasn't changed takes the server's.
  void applyDetail(EmployeeDetail fresh) {
    detail = fresh;
    _apply(
      _Values(
        firstName: fresh.firstName,
        lastName: fresh.lastName,
        phone: displayContactPhone(fresh.phone),
        roleIds: fresh.roleIds.toSet(),
      ),
      username: fresh.phone,
    );
  }

  void _apply(_Values next, {required String username}) {
    final now = _current;
    final first = !_seeded;
    void set(TextEditingController field, String was, String base, String v) {
      if (first || was == base) field.text = v;
    }

    set(firstName, now.firstName, _base.firstName, next.firstName);
    set(lastName, now.lastName, _base.lastName, next.lastName);
    set(phone, now.phone, _base.phone, next.phone);
    if (first || setEquals(now.roleIds, _base.roleIds)) {
      _roleIds = {...next.roleIds};
    }
    _base = next;
    _storedUsername = username;
    _lastPhone = phone.text;
    _seeded = true;
    notifyListeners();
  }

  void toggleRole(String id) {
    _roleIds = _roleIds.contains(id)
        ? ({..._roleIds}..remove(id))
        : {..._roleIds, id};
    notifyListeners();
  }

  /// The picked roles the editor can see, in [visible]'s order. Roles the
  /// list hides are dropped on save, as on the portal (owner, 2/12, answer
  /// 5).
  List<String> visibleRoleIds(List<AdminRole>? visible) => [
    for (final role in visible ?? const <AdminRole>[])
      if (_roleIds.contains(role.id)) role.id,
  ];

  /// What goes out as `username`: the stored one while the field is left as
  /// it was, otherwise the typed number as the app's sign-in reads it
  /// ("+250 788…" → "0788…", owner, 2/12, answer 7).
  String get username {
    final stored = _storedUsername;
    if (stored != null && phone.text == _base.phone) return stored;
    return employeeUsername(phone.text);
  }

  Map<EmpField, String> errors(
    AppLocalizations l10n,
    List<AdminRole>? visibleRoles,
  ) => {
    if (firstName.text.trim().isEmpty) EmpField.firstName: l10n.empErrFirstName,
    if (lastName.text.trim().isEmpty) EmpField.lastName: l10n.empErrLastName,
    EmpField.phone:
        ?(employeePhoneErrorText(l10n, phone.text) ?? _serverPhoneError),
    if (visibleRoleIds(visibleRoles).isEmpty) EmpField.roles: l10n.empErrRoles,
  };

  EmployeeInput input(List<AdminRole> visibleRoles) => EmployeeInput(
    firstName: firstName.text.trim(),
    lastName: lastName.text.trim(),
    username: username,
    roleIds: visibleRoleIds(visibleRoles),
  );

  @override
  void dispose() {
    for (final field in [firstName, lastName, phone]) {
      field
        ..removeListener(_typed)
        ..dispose();
    }
    super.dispose();
  }
}
