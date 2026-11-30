import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';

/// Which call failed: the same HTTP status means different things on the
/// sign-in form, a code screen or registration (DESIGN rule 3).
enum AuthErrorContext {
  /// POST /auth/login. 401 → wrong password; "lock" → account locked.
  signIn,

  /// POST /auth/validate-otp and activate-account. 400/401 → wrong code.
  otp,

  /// A PATCH that consumes a code already validated (set/reset password,
  /// passcode reset, unlock). Only "expired" is about the code; other refusals
  /// keep the server message so it can sit under the field.
  codeConsumer,

  /// POST /auth/register/user. A taken number → duplicate.
  register,

  /// POST /auth/passcode/verify. A 4xx refusal → wrong passcode.
  passcode,

  /// Anything else: network or the server message.
  general,
}

sealed class AuthFailure implements Exception {
  const AuthFailure([this.message]);

  /// The server's own message (already in the app language via
  /// Accept-Language), when it sent one.
  final String? message;

  @override
  String toString() => '$runtimeType(${message ?? ''})';
}

/// No response at all, or a timeout: the canvas "No connection" state.
final class NetworkFailure extends AuthFailure {
  const NetworkFailure();
}

final class WrongPasswordFailure extends AuthFailure {
  const WrongPasswordFailure([super.message]);
}

final class AccountLockedFailure extends AuthFailure {
  const AccountLockedFailure([super.message]);
}

final class WrongPasscodeFailure extends AuthFailure {
  const WrongPasscodeFailure([super.message]);
}

final class CodeWrongFailure extends AuthFailure {
  const CodeWrongFailure([super.message]);
}

final class CodeExpiredFailure extends AuthFailure {
  const CodeExpiredFailure([super.message]);
}

final class DuplicateNumberFailure extends AuthFailure {
  const DuplicateNumberFailure([super.message]);
}

final class OtherFailure extends AuthFailure {
  const OtherFailure([super.message, this.status]);

  /// The HTTP status, so a screen can tell a 400 refusal from a 5xx.
  final int? status;
}

AuthFailure classifyAuthError(
  Object error, [
  AuthErrorContext context = AuthErrorContext.general,
]) {
  if (error is AuthFailure) return error;
  if (_isOffline(error)) return const NetworkFailure();

  final message = _serverMessage(error);
  final status = _status(error);
  final lower = message?.toLowerCase() ?? '';

  switch (context) {
    case AuthErrorContext.signIn:
      if (_bodyFlag(error, 'accountLocked') || lower.contains('lock')) {
        return AccountLockedFailure(message);
      }
      if (status == 401) return WrongPasswordFailure(message);
    case AuthErrorContext.otp:
      if (lower.contains('expired')) return CodeExpiredFailure(message);
      if (status == 400 || status == 401) return CodeWrongFailure(message);
    case AuthErrorContext.codeConsumer:
      if (lower.contains('expired')) return CodeExpiredFailure(message);
    case AuthErrorContext.register:
      if (status == 409 ||
          lower.contains('already') ||
          lower.contains('exist') ||
          lower.contains('taken')) {
        return DuplicateNumberFailure(message);
      }
    case AuthErrorContext.passcode:
      if (status == 400 || status == 401 || status == 403 || status == 422) {
        return WrongPasscodeFailure(message);
      }
    case AuthErrorContext.general:
      break;
  }
  return OtherFailure(message, status);
}

extension AuthFailureX on AuthFailure {
  bool get isNetwork => this is NetworkFailure;
}

bool _isOffline(Object error) {
  if (error is TimeoutException) return true;
  if (error is NetworkException) {
    final cause = error.cause;
    // The mapper also uses NetworkException for unexpected statuses; those
    // came back from the server, so they are not "offline".
    return cause is! DioException || cause.response == null;
  }
  return false;
}

int? _status(Object error) => switch (error) {
  BadRequestException() => 400,
  UnauthorizedException() => 401,
  ForbiddenException() => 403,
  NotFoundException() => 404,
  ConflictException() => 409,
  ValidationException() => 422,
  ServerException(:final statusCode) => statusCode,
  ApiException(:final cause) when cause is DioException =>
    cause.response?.statusCode,
  _ => null,
};

bool _bodyFlag(Object error, String key) {
  final cause = error is ApiException ? error.cause : null;
  final body = cause is DioException ? cause.response?.data : null;
  if (body is! Map) return false;
  final data = body['data'];
  return body[key] == true || (data is Map && data[key] == true);
}

/// Only what the server said: the mapper's English fallbacks are left out so
/// screens can show the canvas copy instead.
String? _serverMessage(Object error) {
  final cause = error is ApiException ? error.cause : null;
  final body = cause is DioException ? cause.response?.data : null;
  final message = switch (body) {
    Map map => map['message'],
    String text => text,
    _ => null,
  };
  if (message is! String) return null;
  final text = message.trim();
  return text.isEmpty || text.startsWith('<') ? null : text;
}
