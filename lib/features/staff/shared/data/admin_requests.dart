import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/count.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_params.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/staff/shared/data/admin_models.dart';

export 'package:umo_bars_portal/features/staff/shared/data/admin_models.dart';

abstract final class AdminPaths {
  static const businesses = '/administration/business';
  static const users = '/administration/user';

  static String ownerBusinesses(String accountId) =>
      '$businesses/user/${Uri.encodeComponent(accountId)}';
}

/// GET /administration/business/user/{accountId}: every business of an
/// owner, soft-deleted ones dropped.
class OwnerBusinessesRequest extends ApiRequest<List<Business>> {
  OwnerBusinessesRequest(String accountId, {super.cancelToken})
    : super(
        path: AdminPaths.ownerBusinesses(accountId),
        method: HttpMethod.get,
        decoder: (body) => decodeList(
          body,
          Business.fromJson,
        ).where((b) => !b.deleted).toList(growable: false),
      );
}

/// GET /administration/user?page&size[&search] (1-based pages).
/// superAdministrator gets every user; supportStaff without an active
/// business too.
class StaffUsersRequest extends ApiRequest<Paged<StaffUser>> {
  StaffUsersRequest({
    required int page,
    int size = 50,
    String? search,
    super.cancelToken,
  }) : super(
         path: AdminPaths.users,
         method: HttpMethod.get,
         queryParameters: {
           'page': page < 1 ? 1 : page,
           'size': size,
           if (search != null && search.trim().isNotEmpty)
             'search': search.trim(),
         },
         decoder: (body) => Paged.fromJson(body, StaffUser.fromJson),
       );
}

final staffAdminRepositoryProvider = Provider<StaffAdminRepository>(
  (ref) => StaffAdminRepository(ref.watch(apiClientProvider)),
);

/// Administration calls for staff screens; each throws [ApiException].
class StaffAdminRepository {
  const StaffAdminRepository(this._api);

  final ApiClient<ApiException> _api;

  /// An owner's businesses; a 404 (no such user) reads as none.
  Future<List<Business>> ownerBusinesses(
    String accountId, {
    CancelToken? cancelToken,
  }) async {
    try {
      return await _api.runRetrying(
        () => OwnerBusinessesRequest(accountId, cancelToken: cancelToken),
      );
    } on NotFoundException {
      return const [];
    }
  }

  /// Every business on Umo (super administrators only: support staff get
  /// their own assignments, so Home shows this to super administrators).
  Future<int> businessesCount({CancelToken? cancelToken}) => _api.runRetrying(
    () => CountRequest(
      AdminPaths.businesses,
      const ListParams(),
      cancelToken: cancelToken,
    ),
  );

  Future<Paged<StaffUser>> users({
    required int page,
    int size = 50,
    String? search,
    CancelToken? cancelToken,
  }) => _api.runRetrying(
    () => StaffUsersRequest(
      page: page,
      size: size,
      search: search,
      cancelToken: cancelToken,
    ),
  );
}
