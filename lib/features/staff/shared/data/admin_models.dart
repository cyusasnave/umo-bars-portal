import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/staff/shared/data/staff_json.dart';

export 'package:umo_bars_portal/core/session/user_config.dart' show Business;

/// A user from GET /administration/user (allowance and policy pickers). No
/// fullName: [label] is first + last name, else the username.
@immutable
class StaffUser {
  const StaffUser({
    required this.id,
    this.firstName,
    this.lastName,
    this.username,
    this.email,
    this.phone,
  });

  factory StaffUser.fromJson(JsonMap json) => StaffUser(
    id: StaffJson.id(json['id']),
    firstName: StaffJson.text(json['firstName']),
    lastName: StaffJson.text(json['lastName']),
    username: StaffJson.text(json['username']),
    email: StaffJson.text(json['email']),
    phone: StaffJson.text(json['phoneNumber'] ?? json['phone']),
  );

  final String id;
  final String? firstName;
  final String? lastName;
  final String? username;
  final String? email;
  final String? phone;

  String get label {
    final full = [firstName, lastName].whereType<String>().join(' ').trim();
    if (full.isNotEmpty) return full;
    return username ?? email ?? id;
  }
}
