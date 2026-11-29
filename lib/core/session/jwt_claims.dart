import 'dart:convert';

/// The claims the portal reads from the access token.
class JwtClaims {
  const JwtClaims({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.authorities,
    required this.timezone,
    required this.expiresAt,
  });

  static JwtClaims? parse(String? token) {
    final payload = _payload(token);
    if (payload == null) return null;
    final exp = payload['exp'];
    final authorities = payload['authorities'];
    String? text(String key) {
      final value = payload[key]?.toString().trim();
      return value == null || value.isEmpty ? null : value;
    }

    return JwtClaims(
      userId: text('id') ?? text('userId') ?? text('sub') ?? '',
      fullName: text('fullName') ?? '',
      email: text('email'),
      authorities: authorities is List
          ? authorities.map((a) => '$a').toList(growable: false)
          : const [],
      timezone: text('timezone'),
      expiresAt: exp is num
          ? DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true)
          : null,
    );
  }

  final String userId;
  final String fullName;
  final String? email;
  final List<String> authorities;
  final String? timezone;
  final DateTime? expiresAt;

  bool expiresWithin(Duration window) =>
      expiresAt == null ||
      DateTime.now().toUtc().add(window).isAfter(expiresAt!);

  static Map<String, dynamic>? _payload(String? token) {
    if (token == null) return null;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final decoded = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final payload = jsonDecode(decoded);
      return payload is Map<String, dynamic> ? payload : null;
    } catch (_) {
      return null;
    }
  }
}
