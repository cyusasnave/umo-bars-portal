import 'package:dio/dio.dart';

import '../request/network_request.dart';

abstract interface class ExceptionMapper<E extends Exception> {
  E mapDioException(
    DioException error,
    StackTrace stackTrace,
    NetworkRequest request,
  );

  E mapException(Object error, StackTrace stackTrace, NetworkRequest request);
}
