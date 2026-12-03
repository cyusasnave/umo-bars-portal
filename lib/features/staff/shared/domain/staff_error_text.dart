import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';

/// What to show for a failed staff write (critic 29). The services return
/// raw SQL text for constraint errors: those map to short copy, other SQL
/// or Java text to "Something went wrong. Try again.", and a readable server
/// message (a 400, 403, 409 or 422 whose body carried one) is shown as it
/// is. A 5xx, 404 or a mapper default ("This was already changed.") gets
/// the generic line.
///
/// [foreignKey]: the copy for a foreign-key refusal (deleting an
/// application that has versions: `l10n.staffAppDeleteBlocked`).
/// [offline]: the copy when there is no connection (defaults to
/// `l10n.formOfflineNotSaved`).
String staffErrorText(
  AppLocalizations l10n,
  Object? error, {
  String? foreignKey,
  String? offline,
}) {
  if (isOfflineError(error)) return offline ?? l10n.formOfflineNotSaved;
  final message = error is ApiException ? error.message?.trim() : null;
  if (message == null || message.isEmpty) return l10n.staffSomethingWrong;
  final lower = message.toLowerCase();
  if (lower.contains('uk_application_code')) return l10n.staffAppCodeTaken;
  if (lower.contains('application_url') && lower.contains('platform')) {
    return l10n.staffAppPlatformTaken;
  }
  if (lower.contains('uk_scope_name')) return l10n.staffPermTypesDuplicate;
  if (lower.contains('value too long')) return l10n.staffValueTooLong;
  if (lower.contains('foreign key')) {
    return foreignKey ?? l10n.staffSomethingWrong;
  }
  if (looksTechnical(message) || !_fromBody(error)) {
    return l10n.staffSomethingWrong;
  }
  return switch (error) {
    BadRequestException() ||
    ConflictException() ||
    ValidationException() ||
    ForbiddenException() => message,
    _ => l10n.staffSomethingWrong,
  };
}

/// Whether the server's body carried the message (not the mapper's English
/// fallback).
bool _fromBody(Object? error) {
  final cause = error is ApiException ? error.cause : null;
  if (cause is! DioException) return false;
  final data = cause.response?.data;
  final message = data is Map ? data['message'] : null;
  return message is String && message.trim().isNotEmpty;
}

/// Database or Java text no one should read.
bool looksTechnical(String message) {
  final lower = message.toLowerCase();
  const markers = [
    'constraint',
    'duplicate key',
    'sql',
    'error:',
    'exception',
    'org.',
    'java.',
    'jakarta.',
    'hibernate',
    'could not execute',
    'jdbc',
    'detail:',
  ];
  return markers.any(lower.contains);
}
