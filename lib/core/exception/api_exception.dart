sealed class ApiException implements Exception {
  const ApiException({this.message, this.cause, this.stackTrace});

  final String? message;
  final Object? cause;
  final StackTrace? stackTrace;
}

final class NetworkException extends ApiException {
  const NetworkException({super.message, super.cause, super.stackTrace});
}

final class BadRequestException extends ApiException {
  const BadRequestException({super.message, super.cause, super.stackTrace});
}

final class TimeoutException extends ApiException {
  const TimeoutException({super.message, super.cause, super.stackTrace});
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException({super.message, super.cause, super.stackTrace});
}

final class ForbiddenException extends ApiException {
  const ForbiddenException({super.message, super.cause, super.stackTrace});
}

final class NotFoundException extends ApiException {
  const NotFoundException({super.message, super.cause, super.stackTrace});
}

final class ValidationException extends ApiException {
  const ValidationException({
    super.message,
    this.errors = const {},
    super.cause,
    super.stackTrace,
  });

  final Map<String, List<String>> errors;
}

final class ServerException extends ApiException {
  const ServerException({
    this.statusCode,
    super.message,
    super.cause,
    super.stackTrace,
  });

  final int? statusCode;
}

final class ConflictException extends ApiException {
  const ConflictException({super.message, super.cause, super.stackTrace});
}

final class CancelledException extends ApiException {
  const CancelledException({super.message, super.cause, super.stackTrace});
}
