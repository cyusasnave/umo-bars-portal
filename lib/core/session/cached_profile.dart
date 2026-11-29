import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cached_profile.g.dart';

/// Who last signed in on this phone, so Unlock can greet them offline and
/// Sign in can prefill the number. Written at every sign-in.
class CachedProfile {
  const CachedProfile({
    required this.phone,
    this.fullName,
    this.userId,
    this.businessName,
  });

  factory CachedProfile.fromJson(Map<String, dynamic> json) => CachedProfile(
    phone: json['phone']?.toString() ?? '',
    fullName: _optional(json['fullName']),
    userId: _optional(json['userId']),
    businessName: _optional(json['businessName']),
  );

  /// The username exactly as it was sent at sign-in.
  final String phone;
  final String? fullName;
  final String? userId;

  /// `activeBusiness.name` from the last configuration load.
  final String? businessName;

  String get firstName {
    final parts = _nameParts;
    return parts.isEmpty ? '' : parts.first;
  }

  /// Two letters: first and last name ("AN"), or the first two of one name.
  String get initials {
    final parts = _nameParts;
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length < 2 ? word.length : 2).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  bool get hasIdentity => userId != null && userId!.isNotEmpty;

  List<String> get _nameParts => (fullName ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList(growable: false);

  CachedProfile phoneOnly() => CachedProfile(phone: phone);

  CachedProfile copyWith({String? businessName}) => CachedProfile(
    phone: phone,
    fullName: fullName,
    userId: userId,
    businessName: businessName ?? this.businessName,
  );

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'fullName': fullName,
    'userId': userId,
    'businessName': businessName,
  };

  static String? _optional(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}

class CachedProfileStore {
  CachedProfileStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'cached_profile';

  final FlutterSecureStorage _storage;

  Future<CachedProfile?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return null;
      final json = jsonDecode(raw);
      return json is Map<String, dynamic> ? CachedProfile.fromJson(json) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(CachedProfile profile) =>
      _storage.write(key: _key, value: jsonEncode(profile.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}

@Riverpod(keepAlive: true)
CachedProfileStore cachedProfileStore(Ref ref) => CachedProfileStore();
