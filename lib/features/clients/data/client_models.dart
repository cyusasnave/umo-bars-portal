import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';

/// A business's client (`ClientResponse` of GET /core/client). core omits
/// null fields, and the portal stores "" for untouched optional ones: both
/// come out as null here, so the app reads either as "Not added".
@immutable
class Client {
  Client({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.tin,
    this.systemGenerated = false,
  }) : searchKey = [name, ?phone, ?email, ?tin].map(_searchable).join('\n');

  factory Client.fromJson(JsonMap json) => Client(
    id: _text(json['id']) ?? '',
    name: _text(json['name']) ?? '',
    phone: _text(json['phone']),
    email: _text(json['email']),
    address: _text(json['address']),
    tin: _text(json['tin']),
    // Jackson drops the "is" of isSystemGenerated(); older builds may not.
    systemGenerated: _flag(
      json['systemGenerated'] ?? json['isSystemGenerated'],
    ),
  );

  final String id;
  final String name;

  /// As stored (trimmed): "0788452145" or "+250788452145".
  final String? phone;
  final String? email;
  final String? address;
  final String? tin;

  /// Made by the system (every business's "Walk In Customer"): listed like
  /// any client, never edited or deleted.
  final bool systemGenerated;

  /// Name, phone, email and TIN, lower-cased without whitespace, one per
  /// line, for the list's search. A query has no whitespace, so it never
  /// matches across two fields.
  final String searchKey;

  static String _searchable(String value) =>
      value.toLowerCase().replaceAll(_whitespace, '');

  static final _whitespace = RegExp(r'\s');

  static String? _text(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static bool _flag(Object? value) =>
      value == true || value?.toString().toLowerCase() == 'true';

  @override
  bool operator ==(Object other) =>
      other is Client &&
      other.id == id &&
      other.name == name &&
      other.phone == phone &&
      other.email == email &&
      other.address == address &&
      other.tin == tin &&
      other.systemGenerated == systemGenerated;

  @override
  int get hashCode =>
      Object.hash(id, name, phone, email, address, tin, systemGenerated);
}

/// The body of POST /core/client and PUT /core/client/{id}. PUT replaces all
/// five fields, so every key is always sent, null when empty.
@immutable
class ClientInput {
  const ClientInput({
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.tin,
  });

  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? tin;

  JsonMap toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'tin': tin,
  };

  /// What the list shows when a save answered without a readable client.
  Client toClient(String id, {bool systemGenerated = false}) => Client(
    id: id,
    name: name,
    phone: phone,
    email: email,
    address: address,
    tin: tin,
    systemGenerated: systemGenerated,
  );
}
