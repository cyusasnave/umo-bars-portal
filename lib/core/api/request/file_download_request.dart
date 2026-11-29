import 'dart:async';

import 'network_request.dart';

abstract class FileDownloadRequest extends NetworkRequest {
  FileDownloadRequest({
    required super.path,
    required this.savePath,
    super.method = HttpMethod.get,
    super.headers,
    super.queryParameters,
    super.requiresAuthentication,
    super.cancelToken,
    super.extra,
    super.onReceiveProgress,
  });

  final FutureOr<String> savePath;

  bool get deleteOnError => true;
}
