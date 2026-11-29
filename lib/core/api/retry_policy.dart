import 'package:umo_bars_portal/core/exception/api_exception.dart';

Duration? apiRetryPolicy(int retryCount, Object error) {
  if (error is BadRequestException ||
      error is UnauthorizedException ||
      error is ForbiddenException ||
      error is NotFoundException ||
      error is ValidationException ||
      error is ConflictException ||
      error is CancelledException) {
    return null;
  }

  if (error is NetworkException || error is TimeoutException) {
    if (retryCount >= 2) {
      return null;
    }

    return Duration(milliseconds: 200 * (1 << retryCount));
  }

  return null;
}
