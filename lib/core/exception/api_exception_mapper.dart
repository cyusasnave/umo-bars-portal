import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';

class ApiExceptionMapper implements ExceptionMapper<ApiException> {
  const ApiExceptionMapper({this.errorMessageProperty = 'message'});

  final String errorMessageProperty;

  @override
  ApiException mapDioException(
    DioException error,
    StackTrace stackTrace,
    NetworkRequest request,
  ) {
    if (error.type == DioExceptionType.cancel) {
      return CancelledException(
        message: 'Request was cancelled.',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return TimeoutException(
        message: 'The request timed out.',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return NetworkException(
        message: 'Unable to connect to the server.',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    final response = error.response;
    final statusCode = response?.statusCode;
    final message = _extractMessage(response?.data);

    if (statusCode != null) {
      switch (statusCode) {
        case 400:
          return BadRequestException(
            message: message ?? 'The request was invalid.',
            cause: error,
            stackTrace: stackTrace,
          );

        case 401:
          return UnauthorizedException(
            message: message ?? 'Authentication is required.',
            cause: error,
            stackTrace: stackTrace,
          );

        case 403:
          return ForbiddenException(
            message:
                message ?? 'You are not authorized to perform this action.',
            cause: error,
            stackTrace: stackTrace,
          );

        case 404:
          return NotFoundException(
            message: message ?? 'The requested resource was not found.',
            cause: error,
            stackTrace: stackTrace,
          );

        case 409:
          return ConflictException(
            message: message ?? 'This was already changed.',
            cause: error,
            stackTrace: stackTrace,
          );

        case 422:
          return _mapValidationException(error, stackTrace);

        case >= 500:
          return ServerException(
            statusCode: statusCode,
            message: message ?? 'An internal server error occurred.',
            cause: error,
            stackTrace: stackTrace,
          );
      }
    }

    if (response != null) {
      return NetworkException(
        message: message ?? 'An unexpected API error occurred.',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    return NetworkException(
      message: error.message ?? 'A network error occurred.',
      cause: error,
      stackTrace: stackTrace,
    );
  }

  @override
  ApiException mapException(
    Object error,
    StackTrace stackTrace,
    NetworkRequest request,
  ) {
    return NetworkException(
      message: error.toString(),
      cause: error,
      stackTrace: stackTrace,
    );
  }

  ApiException _mapValidationException(
    DioException error,
    StackTrace stackTrace,
  ) {
    final data = error.response?.data;

    return ValidationException(
      message: _extractMessage(data) ?? 'Validation failed.',
      errors: _extractValidationErrors(data),
      cause: error,
      stackTrace: stackTrace,
    );
  }

  String? _extractMessage(Object? data) {
    if (data is! Map) {
      return null;
    }

    final message = data[errorMessageProperty];

    if (message is String && message.trim().isNotEmpty) {
      return message;
    }

    return null;
  }

  Map<String, List<String>> _extractValidationErrors(Object? data) {
    if (data is! Map) {
      return const {};
    }

    final rawErrors = data['errors'];

    if (rawErrors is! Map) {
      return const {};
    }

    final result = <String, List<String>>{};

    for (final entry in rawErrors.entries) {
      final key = entry.key.toString();
      final value = entry.value;

      if (value is String) {
        result[key] = [value];
        continue;
      }

      if (value is List) {
        result[key] = value.whereType<String>().toList(growable: false);
      }
    }

    return result;
  }
}
