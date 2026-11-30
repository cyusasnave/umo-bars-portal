import 'dart:io';

import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';

/// True only when the phone got no answer: timeouts and connection errors
/// without a response. Decode failures and unexpected statuses also arrive as
/// [NetworkException] from the mapper; they are server answers, not "offline".
bool isOfflineError(Object? error) {
  return switch (error) {
    TimeoutException() => true,
    NetworkException(:final cause) => _noResponse(cause),
    DioException() => _noResponse(error),
    SocketException() => true,
    _ => false,
  };
}

bool _noResponse(Object? cause) {
  if (cause is SocketException) return true;
  if (cause is! DioException || cause.response != null) return false;
  return switch (cause.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => true,
    DioExceptionType.unknown => cause.error is SocketException,
    _ => false,
  };
}
