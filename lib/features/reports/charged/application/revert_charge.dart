import 'dart:io';

import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/features/reports/shared/data/reports_repository.dart';

/// How POST /core/loan-charge/revert ended. Sent once, never retried
/// (critic 52).
sealed class RevertOutcome {
  const RevertOutcome();
}

final class RevertDone extends RevertOutcome {
  const RevertDone();
}

/// Reverted elsewhere (409 "…was already reverted") or gone (404): the
/// flow closes with the server's text and both tabs reload.
final class RevertGone extends RevertOutcome {
  const RevertGone(this.message);

  final String message;
}

/// Refused with a message: back to the revert sheet with it, reason kept.
final class RevertRefused extends RevertOutcome {
  const RevertRefused(this.message);

  final String message;
}

/// No connection: nothing was sent.
final class RevertOffline extends RevertOutcome {
  const RevertOffline();
}

/// Sent, but no answer came back: it may have been reverted.
final class RevertUnknown extends RevertOutcome {
  const RevertUnknown();
}

/// Failed without a message to show.
final class RevertFailed extends RevertOutcome {
  const RevertFailed();
}

/// Reverts charge [id] with the optional [reason] (trimmed, null when
/// empty). Never throws.
Future<RevertOutcome> revertCharge(
  ReportsRepository repository,
  String id, {
  String? reason,
}) async {
  try {
    await repository.revertCharges(ids: [id], reason: reason);
    return const RevertDone();
  } catch (error) {
    return _outcome(error);
  }
}

RevertOutcome _outcome(Object error) {
  if (_sentWithoutAnswer(error)) return const RevertUnknown();
  if (isOfflineError(error)) return const RevertOffline();
  // A gateway in front of core may give up after core has committed.
  if (error is ServerException &&
      const {502, 503, 504}.contains(error.statusCode)) {
    return const RevertUnknown();
  }
  final message = switch (error) {
    BadRequestException(:final message) ||
    ValidationException(:final message) ||
    ConflictException(:final message) ||
    ForbiddenException(:final message) ||
    NotFoundException(:final message) => message?.trim(),
    _ => null,
  };
  if (message == null || message.isEmpty) return const RevertFailed();
  if (error is ConflictException || error is NotFoundException) {
    return RevertGone(message);
  }
  return RevertRefused(message);
}

/// The request left the phone but no readable answer came back (timeouts,
/// a connection dropped mid-request): the charge may be reverted. Only a
/// connection that never opened counts as offline (M4 rule).
bool _sentWithoutAnswer(Object error) {
  final cause = switch (error) {
    TimeoutException(:final cause) => cause,
    NetworkException(:final cause) => cause,
    _ => null,
  };
  if (error is NetworkException && cause is! DioException) return true;
  if (cause is! DioException) return false;
  return switch (cause.type) {
    DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout => true,
    DioExceptionType.connectionError => cause.error is HttpException,
    DioExceptionType.badResponse || DioExceptionType.unknown =>
      cause.response == null
          ? cause.error is SocketException || cause.error is HttpException
          : (cause.response!.statusCode ?? 0) < 300,
    _ => false,
  };
}
