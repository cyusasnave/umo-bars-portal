import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/period.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_models.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart'
    show StaffLookup;

export 'package:umo_bars_portal/features/staff/shared/data/access_models.dart';

/// Resource names come translated for fr/rw, and an edit would write the
/// translation over the English base name: every resource read sends
/// English (critic 28).
const _english = {'Accept-Language': 'en'};

abstract final class AccessPaths {
  static const resources = '/access/resource';
  static const scopes = '/access/scope';

  static String resource(String id) => '$resources/${Uri.encodeComponent(id)}';
  static String scope(String id) => '$scopes/${Uri.encodeComponent(id)}';
  static String resourceScopes(String resourceId) =>
      '$scopes/resource/${Uri.encodeComponent(resourceId)}';
}

/// The authorization lookups, `{id, name}`.
enum AccessLookup {
  resourceTypes('resource-type'),
  policyTypes('policy-type');

  const AccessLookup(this.path);
  final String path;
}

/// GET /access/resource without `size`: the whole tree in one answer, roots
/// and children by ordering (nulls last). With [search] or a dated [period]
/// the server keeps only matches and returns a match whose parent doesn't
/// match as a root: render as returned. Date added needs both ends.
class ResourceTreeRequest extends ApiRequest<List<ResourceNode>> {
  ResourceTreeRequest({String? search, Period? period, super.cancelToken})
    : super(
        path: AccessPaths.resources,
        method: HttpMethod.get,
        headers: _english,
        queryParameters: {
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          if (period != null && !period.isOpenEnded) ...{
            'startDate': isoDate(period.from!),
            'endDate': isoDate(period.to!),
          },
        },
        decoder: (body) {
          final roots = [...decodeList(body, ResourceNode.fromJson)]
            ..sort(ResourceNode.compareByOrdering);
          return List.unmodifiable(roots);
        },
      );
}

ResourceNode? _savedResource(Object? body) {
  final data = envelopeData(body);
  if (data is! Map) return null;
  final node = ResourceNode.fromJson(asJsonMap(data));
  return node.id.isEmpty ? null : node;
}

/// POST /access/resource (New resource, Add child resource). A taken alias
/// answers 409 with a readable message: show it under Alias.
class CreateResourceRequest extends ApiRequest<ResourceNode?> {
  CreateResourceRequest(ResourceInput input)
    : super(
        path: AccessPaths.resources,
        method: HttpMethod.post,
        headers: _english,
        body: input.toCreateJson(),
        decoder: _savedResource,
      );
}

/// PUT /access/resource/{id}: send the tree parent in [ResourceInput].
class UpdateResourceRequest extends ApiRequest<ResourceNode?> {
  UpdateResourceRequest(String id, ResourceInput input)
    : super(
        path: AccessPaths.resource(id),
        method: HttpMethod.put,
        headers: _english,
        body: input.toUpdateJson(),
        decoder: _savedResource,
      );
}

/// DELETE /access/resource/{id}: this resource only; its children become
/// roots and the alias stays taken.
class DeleteResourceRequest extends ApiRequest<String?> {
  DeleteResourceRequest(String id, {super.cancelToken})
    : super(
        path: AccessPaths.resource(id),
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

/// PUT /access/resource/{id}/policy-type: drops every permission on the
/// resource, then grants [permissions] ([] allowed).
class SwitchPolicyTypeRequest extends ApiRequest<String?> {
  SwitchPolicyTypeRequest(
    String id, {
    required String policyTypeId,
    required List<PermissionGrant> permissions,
    super.cancelToken,
  }) : super(
         path: '${AccessPaths.resource(id)}/policy-type',
         method: HttpMethod.put,
         headers: _english,
         body: {
           'policyTypeId': policyTypeId,
           'permissions': [for (final p in permissions) p.toJson()],
         },
         decoder: decodeAck,
       );
}

/// GET /access/scope/resource/{id}: the resource's own scopes plus every
/// global one.
class ResourceScopesRequest extends ApiRequest<List<StaffScope>> {
  ResourceScopesRequest(String resourceId, {super.cancelToken})
    : super(
        path: AccessPaths.resourceScopes(resourceId),
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, StaffScope.fromJson),
      );
}

/// POST /access/scope: a permission type on [resourceId] ([name] already
/// normalised).
class CreateScopeRequest extends ApiRequest<String?> {
  CreateScopeRequest({required String name, required String resourceId})
    : super(
        path: AccessPaths.scopes,
        method: HttpMethod.post,
        body: {'name': name, 'resourceId': resourceId},
        decoder: decodeAck,
      );
}

/// DELETE /access/scope/{id}: every grant of it goes too. Only for scopes
/// that carry a resource.
class DeleteScopeRequest extends ApiRequest<String?> {
  DeleteScopeRequest(String id, {super.cancelToken})
    : super(
        path: AccessPaths.scope(id),
        method: HttpMethod.delete,
        decoder: decodeAck,
      );
}

class AccessLookupRequest extends ApiRequest<List<StaffLookup>> {
  AccessLookupRequest(AccessLookup lookup, {super.cancelToken})
    : super(
        path: '/access/lookup/${lookup.path}',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, StaffLookup.fromJson),
      );
}

/// GET /auth/role: Switch policy type's role subjects.
class StaffRolesRequest extends ApiRequest<List<StaffRole>> {
  StaffRolesRequest({super.cancelToken})
    : super(
        path: '/auth/role',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, StaffRole.fromJson),
      );
}

final staffAccessRepositoryProvider = Provider<StaffAccessRepository>(
  (ref) => StaffAccessRepository(ref.watch(apiClientProvider)),
);

/// Authorization-service calls for Resources and permission types. Reads
/// retry after a connection error; writes never do. Every call throws
/// [ApiException]. After any resource write, invalidate the tree,
/// `menuTreeProvider` and `routeScopesProvider`.
class StaffAccessRepository {
  const StaffAccessRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<List<ResourceNode>> tree({
    String? search,
    Period? period,
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => ResourceTreeRequest(
      search: search,
      period: period,
      cancelToken: cancelToken,
    ),
  );

  Future<ResourceNode?> createResource(ResourceInput input) =>
      _api.run(CreateResourceRequest(input));

  Future<ResourceNode?> updateResource(String id, ResourceInput input) =>
      _api.run(UpdateResourceRequest(id, input));

  Future<void> deleteResource(String id, {CancelToken? cancelToken}) =>
      _api.run(DeleteResourceRequest(id, cancelToken: cancelToken));

  Future<void> switchPolicyType(
    String id, {
    required String policyTypeId,
    required List<PermissionGrant> permissions,
    CancelToken? cancelToken,
  }) => _api.run(
    SwitchPolicyTypeRequest(
      id,
      policyTypeId: policyTypeId,
      permissions: permissions,
      cancelToken: cancelToken,
    ),
  );

  Future<List<StaffScope>> scopes(
    String resourceId, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => ResourceScopesRequest(resourceId, cancelToken: cancelToken),
  );

  Future<void> createScope({
    required String name,
    required String resourceId,
  }) => _api.run(CreateScopeRequest(name: name, resourceId: resourceId));

  Future<void> deleteScope(String id, {CancelToken? cancelToken}) =>
      _api.run(DeleteScopeRequest(id, cancelToken: cancelToken));

  Future<List<StaffLookup>> lookup(
    AccessLookup lookup, {
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => AccessLookupRequest(lookup, cancelToken: cancelToken),
  );

  Future<List<StaffRole>> roles({CancelToken? cancelToken}) =>
      _api.runRetrying(() => StaffRolesRequest(cancelToken: cancelToken));
}
