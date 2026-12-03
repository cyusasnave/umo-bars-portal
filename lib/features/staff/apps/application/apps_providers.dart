import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/device_requests.dart';

export 'package:umo_bars_portal/core/api/paged_controller.dart' show PagedState;
export 'package:umo_bars_portal/features/staff/shared/data/device_requests.dart';

const kAppsPageSize = 20;

/// What a write changed: the lists that show it read page 1 again.
enum AppsTopic { applications, versions }

final staffAppsChangedProvider =
    NotifierProvider.family<AppsChanged, int, AppsTopic>(AppsChanged.new);

class AppsChanged extends Notifier<int> {
  AppsChanged(this.topic);

  final AppsTopic topic;

  @override
  int build() => 0;

  void bump() => state++;
}

/// Takes the container so a save that lands after its sheet or form closed
/// still reaches the lists.
void appsChanged(ProviderContainer container, AppsTopic topic) =>
    container.read(staffAppsChangedProvider(topic).notifier).bump();

/// The Apps tab: GET /device/application, 20 a page, id ASC (creation
/// order), searched on `name`. Keyed to the staff session, never a business.
final staffApplicationsListProvider =
    NotifierProvider.autoDispose<
      ApplicationsController,
      PagedState<StaffApplication, String>
    >(ApplicationsController.new);

class ApplicationsController extends PagedController<StaffApplication, String> {
  @override
  String get initialQuery => '';

  @override
  Gate? get gate => StaffGates.apps;

  @override
  String? watchScope() => ref.watch(staffScopeProvider);

  @override
  PagedState<StaffApplication, String> build() {
    ref.listen(staffAppsChangedProvider(AppsTopic.applications), (_, _) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    });
    return super.build();
  }

  @override
  Future<Paged<StaffApplication>> fetch(
    String query,
    int page,
    CancelToken cancelToken,
  ) => ref
      .read(staffDeviceRepositoryProvider)
      .applications(
        ListQuery(
          page: page,
          size: kAppsPageSize,
          sortField: 'id',
          descending: false,
          filters: ListQuery.search(query, const ['name']),
        ),
        cancelToken: cancelToken,
      );

  @override
  Object? idOf(StaffApplication item) => item.id.isEmpty ? null : item.id;

  void search(String text) => setQuery(text.trim());
}

/// GET /device/application/{id}: the sheet's refresh, and the Versions
/// subtitle on a cold deep link.
final staffApplicationProvider = FutureProvider.autoDispose
    .family<StaffApplication, String>((ref, id) {
      final scope = ref.watch(staffScopeProvider);
      if (scope == null) return Completer<StaffApplication>().future;
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(staffDeviceRepositoryProvider)
          .application(id, cancelToken: cancel);
    }, retry: noProviderRetry);

/// Platform value → label ('ANDROID' → 'Android') from the lookup.
final staffPlatformLabelsProvider =
    FutureProvider.autoDispose<Map<String, String>>((ref) async {
      final platforms = await ref.watch(staffPlatformsProvider.future);
      return Map.unmodifiable({for (final p in platforms) p.id: p.name});
    }, retry: noProviderRetry);

/// A platform's label, the raw value until the lookup arrives or when it
/// doesn't know it.
String platformLabel(Map<String, String>? labels, String value) =>
    labels?[value] ?? value;

final _deviceGone = RegExp(
  r'^(application|policy|allowance) not found\b',
  caseSensitive: false,
);

/// The device manager answers a missing application, policy or allowance
/// with a 500 (`Policy not found: {id}`), not a 404: true for that.
bool isDeviceRecordGone(Object error) =>
    error is NotFoundException ||
    (error is ServerException &&
        _deviceGone.hasMatch(error.message?.trim() ?? ''));

/// Runs [action], rethrowing a missing record as a [NotFoundException] so
/// the passcode flows treat it as gone.
Future<T> goneAs404<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on ApiException catch (error) {
    if (error is! NotFoundException && isDeviceRecordGone(error)) {
      throw NotFoundException(message: error.message, cause: error);
    }
    rethrow;
  }
}
