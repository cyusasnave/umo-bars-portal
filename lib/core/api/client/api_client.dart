import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../auth/access_token_provider.dart';
import '../auth/authorization_interceptor.dart';
import '../config/api_config.dart';
import '../error/exception_mapper.dart';
import '../request/api_request.dart';
import '../request/file_download_request.dart';

typedef ApiResult<E extends Exception, T> = Future<Either<E, Response<T>>>;

typedef DownloadResult<E extends Exception> =
    Future<Either<E, Response<dynamic>>>;

class ApiClient<E extends Exception> {
  ApiClient({
    required ApiConfig config,
    required this._exceptionMapper,
    AccessTokenProvider? accessTokenProvider,
    List<Interceptor> interceptors = const [],
  }) : _dio = _createDio(config) {
    if (accessTokenProvider != null) {
      _dio.interceptors.add(
        AuthorizationInterceptor(accessTokenProvider: accessTokenProvider),
      );
    }

    _dio.interceptors.addAll(interceptors);
  }

  final Dio _dio;
  final ExceptionMapper<E> _exceptionMapper;

  Dio get dio => _dio;

  static Dio _createDio(ApiConfig config) {
    final baseUrl = config.normalizedBaseUrl;

    if (baseUrl.isEmpty) {
      throw StateError('API base URL cannot be empty.');
    }

    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.sendTimeout,
        headers: {Headers.acceptHeader: Headers.jsonContentType},
      ),
    );
  }

  ApiResult<E, T> execute<T>(ApiRequest<T> request) async {
    try {
      final body = request.body;
      final response = await _dio.request<Object?>(
        request.path,
        // MultipartRequest builds its FormData asynchronously.
        data: body is Future ? await body : body,
        queryParameters: request.queryParameters,
        cancelToken: request.cancelToken,
        onSendProgress: request.onSendProgress,
        onReceiveProgress: request.onReceiveProgress,
        options: request.toDioOptions(),
      );

      final decodedData = await request.decoder(response.data);

      return Right(_mapResponse(response, decodedData));
    } on DioException catch (error, stackTrace) {
      return Left(_exceptionMapper.mapDioException(error, stackTrace, request));
    } catch (error, stackTrace) {
      return Left(_exceptionMapper.mapException(error, stackTrace, request));
    }
  }

  DownloadResult<E> download(FileDownloadRequest request) async {
    try {
      final response = await _dio.download(
        request.path,
        await request.savePath,
        data: request.body,
        queryParameters: request.queryParameters,
        cancelToken: request.cancelToken,
        deleteOnError: request.deleteOnError,
        onReceiveProgress: request.onReceiveProgress,
        options: request.toDioOptions(),
      );

      return Right(response);
    } on DioException catch (error, stackTrace) {
      return Left(_exceptionMapper.mapDioException(error, stackTrace, request));
    } catch (error, stackTrace) {
      return Left(_exceptionMapper.mapException(error, stackTrace, request));
    }
  }

  Response<T> _mapResponse<T>(Response<Object?> response, T data) {
    return Response<T>(
      data: data,
      headers: response.headers,
      isRedirect: response.isRedirect,
      requestOptions: response.requestOptions,
      redirects: response.redirects,
      statusCode: response.statusCode,
      statusMessage: response.statusMessage,
      extra: response.extra,
    );
  }
}
