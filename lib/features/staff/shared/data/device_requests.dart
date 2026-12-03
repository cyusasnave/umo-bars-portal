import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/staff/shared/data/device_models.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart'
    show StaffLookup;

export 'package:umo_bars_portal/features/staff/shared/data/device_models.dart';

/// Device-manager paths. Lists take the JSON `query` header; filter fields
/// are entity attributes: versions by `{field: 'application', EQUALS,
/// appId}` (never `applicationId`, which is ignored), allowance search on
/// `versionExpr`, devices by `id` IN (one comma-joined value).
abstract final class DevicePaths {
  static const applications = '/device/application';
  static const devices = '/device/device';

  static String application(String id) =>
      '$applications/${Uri.encodeComponent(id)}';

  static String version(VersionKind kind, String id) =>
      '${kind.path}/${Uri.encodeComponent(id)}';
}

/// The device-manager lookups, `{value, label}` (read as [StaffLookup]:
/// id = value, name = label).
enum DeviceLookup {
  platforms('platform'),
  scopeTypes('scope-type');

  const DeviceLookup(this.path);
  final String path;
}

/// The version filter every versions list and count sends.
ListFilter applicationFilter(String appId) =>
    ListFilter('application', FilterOperator.equals, appId);

class ApplicationsRequest extends ApiRequest<Paged<StaffApplication>> {
  ApplicationsRequest(ListQuery query, {super.cancelToken})
    : super(
        path: DevicePaths.applications,
        method: HttpMethod.get,
        headers: query.toHeaders(),
        decoder: (body) => Paged.fromJson(body, StaffApplication.fromJson),
      );
}

class ApplicationRequest extends ApiRequest<StaffApplication> {
  ApplicationRequest(String id, {super.cancelToken})
    : super(
        path: DevicePaths.application(id),
        method: HttpMethod.get,
        decoder: (body) => decodeObject(body, StaffApplication.fromJson),
      );
}

StaffApplication? _savedApp(Object? body) {
  final app = StaffApplication.fromJson(asJsonMap(envelopeData(body)));
  return app.id.isEmpty ? null : app;
}

/// POST /device/application (no client id to dedupe on: never retried).
class CreateApplicationRequest extends ApiRequest<StaffApplication?> {
  CreateApplicationRequest(ApplicationInput input)
    : super(
        path: DevicePaths.applications,
        method: HttpMethod.post,
        body: input.toJson(),
        decoder: _savedApp,
      );
}

/// PUT /device/application/{id}: the id in the path, every link sent.
class UpdateApplicationRequest extends ApiRequest<StaffApplication?> {
  UpdateApplicationRequest(String id, ApplicationInput input)
    : super(
        path: DevicePaths.application(id),
        method: HttpMethod.put,
        body: input.toJson(),
        decoder: _savedApp,
      );
}

/// DELETE /device/application/{id}: a foreign-key 500 once the app has any
/// version or synced device (map it with `staffErrorText(foreignKey:)`).
class DeleteApplicationRequest extends ApiRequest<String?> {
  DeleteApplicationRequest(String id, {super.cancelToken})
    : super(
        path: DevicePaths.application(id),
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

class VersionPoliciesRequest extends ApiRequest<Paged<VersionPolicy>> {
  VersionPoliciesRequest(ListQuery query, {super.cancelToken})
    : super(
        path: VersionKind.policy.path,
        method: HttpMethod.get,
        headers: query.toHeaders(),
        decoder: (body) => Paged.fromJson(body, VersionPolicy.fromJson),
      );
}

class VersionAllowancesRequest extends ApiRequest<Paged<VersionAllowance>> {
  VersionAllowancesRequest(ListQuery query, {super.cancelToken})
    : super(
        path: VersionKind.allowance.path,
        method: HttpMethod.get,
        headers: query.toHeaders(),
        decoder: (body) => Paged.fromJson(body, VersionAllowance.fromJson),
      );
}

T? _savedRule<T extends VersionRule>(
  Object? body,
  T Function(JsonMap json) fromJson,
) {
  final data = envelopeData(body);
  if (data is! Map) return null;
  final rule = fromJson(asJsonMap(data));
  return rule.id.isEmpty ? null : rule;
}

/// POST version-policy, or PUT version-policy/{id} with [id].
class SaveVersionPolicyRequest extends ApiRequest<VersionPolicy?> {
  SaveVersionPolicyRequest(VersionPolicyInput input, {String? id})
    : super(
        path: id == null
            ? VersionKind.policy.path
            : DevicePaths.version(VersionKind.policy, id),
        method: id == null ? HttpMethod.post : HttpMethod.put,
        body: input.toJson(),
        decoder: (body) => _savedRule(body, VersionPolicy.fromJson),
      );
}

/// POST version-allowance, or PUT version-allowance/{id} with [id].
class SaveVersionAllowanceRequest extends ApiRequest<VersionAllowance?> {
  SaveVersionAllowanceRequest(VersionAllowanceInput input, {String? id})
    : super(
        path: id == null
            ? VersionKind.allowance.path
            : DevicePaths.version(VersionKind.allowance, id),
        method: id == null ? HttpMethod.post : HttpMethod.put,
        body: input.toJson(),
        decoder: (body) => _savedRule(body, VersionAllowance.fromJson),
      );
}

/// PATCH {kind}/{id}/activate | deactivate → the updated row (null when the
/// answer carried none).
class SetVersionActiveRequest extends ApiRequest<VersionRule?> {
  SetVersionActiveRequest(
    VersionKind kind,
    String id, {
    required bool active,
    super.cancelToken,
  }) : super(
         path:
             '${DevicePaths.version(kind, id)}/'
             '${active ? 'activate' : 'deactivate'}',
         method: HttpMethod.patch,
         body: const <String, Object>{},
         decoder: (body) => kind == VersionKind.policy
             ? _savedRule(body, VersionPolicy.fromJson)
             : _savedRule(body, VersionAllowance.fromJson),
       );
}

/// DELETE {kind}/{id} (a soft delete).
class DeleteVersionRequest extends ApiRequest<String?> {
  DeleteVersionRequest(VersionKind kind, String id, {super.cancelToken})
    : super(
        path: DevicePaths.version(kind, id),
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

/// GET /device/device (`data` is a plain array).
class DevicesRequest extends ApiRequest<Paged<StaffDevice>> {
  DevicesRequest(ListQuery query, {super.cancelToken})
    : super(
        path: DevicePaths.devices,
        method: HttpMethod.get,
        headers: query.toHeaders(),
        decoder: (body) => Paged.fromJson(body, StaffDevice.fromJson),
      );
}

class DeviceLookupRequest extends ApiRequest<List<StaffLookup>> {
  DeviceLookupRequest(DeviceLookup lookup, {super.cancelToken})
    : super(
        path: '/device/lookup/${lookup.path}',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, StaffLookup.fromJson),
      );
}

final staffDeviceRepositoryProvider = Provider<StaffDeviceRepository>(
  (ref) => StaffDeviceRepository(ref.watch(apiClientProvider)),
);

/// Device-manager calls for the Apps tab. Reads retry after a connection
/// error; writes never do. Every call throws [ApiException].
class StaffDeviceRepository {
  const StaffDeviceRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<Paged<StaffApplication>> applications(
    ListQuery query, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => ApplicationsRequest(query, cancelToken: cancelToken),
  );

  Future<StaffApplication> application(String id, {CancelToken? cancelToken}) =>
      _api.runRetrying(() => ApplicationRequest(id, cancelToken: cancelToken));

  Future<StaffApplication?> createApplication(ApplicationInput input) =>
      _api.run(CreateApplicationRequest(input));

  Future<StaffApplication?> updateApplication(
    String id,
    ApplicationInput input,
  ) => _api.run(UpdateApplicationRequest(id, input));

  Future<void> deleteApplication(String id, {CancelToken? cancelToken}) =>
      _api.run(DeleteApplicationRequest(id, cancelToken: cancelToken));

  Future<Paged<VersionPolicy>> policies(
    ListQuery query, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => VersionPoliciesRequest(query, cancelToken: cancelToken),
  );

  Future<Paged<VersionAllowance>> allowances(
    ListQuery query, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => VersionAllowancesRequest(query, cancelToken: cancelToken),
  );

  Future<VersionPolicy?> savePolicy(VersionPolicyInput input, {String? id}) =>
      _api.run(SaveVersionPolicyRequest(input, id: id));

  Future<VersionAllowance?> saveAllowance(
    VersionAllowanceInput input, {
    String? id,
  }) => _api.run(SaveVersionAllowanceRequest(input, id: id));

  Future<VersionRule?> setActive(
    VersionKind kind,
    String id, {
    required bool active,
    CancelToken? cancelToken,
  }) => _api.run(
    SetVersionActiveRequest(kind, id, active: active, cancelToken: cancelToken),
  );

  Future<void> deleteVersion(
    VersionKind kind,
    String id, {
    CancelToken? cancelToken,
  }) => _api.run(DeleteVersionRequest(kind, id, cancelToken: cancelToken));

  Future<Paged<StaffDevice>> devices(
    ListQuery query, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(() => DevicesRequest(query, cancelToken: cancelToken));

  /// The devices of [ids] in one call (`id` IN, comma-joined), for allowance
  /// names.
  Future<List<StaffDevice>> devicesByIds(
    Iterable<String> ids, {
    CancelToken? cancelToken,
  }) async {
    final unique = ids.where((id) => id.isNotEmpty).toSet();
    if (unique.isEmpty) return const [];
    final page = await devices(
      ListQuery(
        size: unique.length,
        sortField: 'registeredAt',
        filters: [ListFilter.inList('id', unique)],
      ),
      cancelToken: cancelToken,
    );
    return page.items;
  }

  Future<List<StaffLookup>> lookup(
    DeviceLookup lookup, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => DeviceLookupRequest(lookup, cancelToken: cancelToken),
  );
}
