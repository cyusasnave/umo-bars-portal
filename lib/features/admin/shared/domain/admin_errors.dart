import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';

/// The 5xx answers Administration recognises. auth, authz and admin answer
/// unexpected failures with a 500 carrying raw SQL or Java text, which is
/// never shown (critic 14, 21, 22).
enum AdminServerError {
  /// "User created but business assignment failed: …": the account exists
  /// in no business and its phone is taken (empCreatePartial).
  partialCreate,

  /// `uk_role_name`: a role with this exact name exists (roleNameTaken).
  roleNameTaken,

  /// `fk_role_user_role`: some account, even a deleted one, holds the role
  /// (roleInUse).
  roleInUse,

  /// Any other `duplicate key`: in practice the business PUT's TIN or email
  /// used by another business (admBizDuplicate).
  duplicateKey,
}

AdminServerError? adminServerError(Object? error) {
  if (error is! ServerException) return null;
  final message = (error.message ?? '').toLowerCase();
  if (message.contains('user created but business assignment failed')) {
    return AdminServerError.partialCreate;
  }
  if (message.contains('uk_role_name')) return AdminServerError.roleNameTaken;
  if (message.contains('fk_role_user_role') || message.contains('role_user')) {
    return AdminServerError.roleInUse;
  }
  if (message.contains('duplicate key')) return AdminServerError.duplicateKey;
  return null;
}

String adminServerErrorText(AppLocalizations l10n, AdminServerError error) =>
    switch (error) {
      AdminServerError.partialCreate => l10n.empCreatePartial,
      AdminServerError.roleNameTaken => l10n.roleNameTaken,
      AdminServerError.roleInUse => l10n.roleInUse,
      AdminServerError.duplicateKey => l10n.admBizDuplicate,
    };

/// What to show for a failed Administration call:
/// - a recognised 5xx → its own sentence ([AdminServerError]);
/// - any other 5xx, a cancel, a session or connection problem → [fallback]
///   (check `isOfflineError` first where the screen has offline copy);
/// - a 4xx whose body has a message ("Username already taken", "Account is
///   already locked") → the server's words, as the portal shows them.
String adminErrorText(
  AppLocalizations l10n,
  Object? error, {
  required String fallback,
}) {
  final known = adminServerError(error);
  if (known != null) return adminServerErrorText(l10n, known);
  final server = _bodyMessage(error);
  if (server != null &&
      (error is BadRequestException ||
          error is NotFoundException ||
          error is ConflictException ||
          error is ForbiddenException ||
          error is ValidationException)) {
    return server;
  }
  return fallback;
}

/// The body's own `message`; the mapper's English default for an answer
/// without one is never shown.
String? _bodyMessage(Object? error) {
  if (error is! ApiException) return null;
  final cause = error.cause;
  if (cause is! DioException) return null;
  final data = cause.response?.data;
  if (data is! Map) return null;
  final message = data['message'];
  return message is String && message.trim().isNotEmpty ? message.trim() : null;
}

/// 404: the employee or role was removed elsewhere (empGone / roleGone), or
/// a stale permission (refetch and settle).
bool isAdminGone(Object? error) => error is NotFoundException;

/// [isAdminGone] for an employee: lock and unlock answer a removed account
/// with a 500 "User not found" (auth maps no 404 there).
bool isEmployeeGone(Object? error) =>
    isAdminGone(error) ||
    (error is ServerException &&
        (error.message ?? '').trim().toLowerCase() == 'user not found');
