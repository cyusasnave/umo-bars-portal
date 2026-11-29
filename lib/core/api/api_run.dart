import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';

extension ApiRun on ApiClient<ApiException> {
  /// Turns the Either back into a throw so AsyncValue and the retry policy see it.
  Future<T> run<T>(ApiRequest<T> request) async {
    final result = await execute(request);
    return result.match((error) => throw error, (response) => response.data as T);
  }
}
