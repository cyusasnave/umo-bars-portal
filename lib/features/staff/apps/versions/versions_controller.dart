import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/core/api/paged.dart';
import 'package:umo_bars_portal/core/api/paged_controller.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/features/staff/apps/application/apps_providers.dart';
import 'package:umo_bars_portal/features/staff/apps/data/version_rule_request.dart';
import 'package:umo_bars_portal/features/staff/shared/data/admin_requests.dart';

typedef VersionsKey = ({String appId, VersionKind kind});

/// One segment of an application's Versions screen: the policies or the
/// allowances of [VersionsKey.appId] (`application` EQUALS, never
/// `applicationId`), 20 a page, newest effective date first, searched on
/// `minAcceptableVersion` or `versionExpr`.
final staffVersionsListProvider = NotifierProvider.autoDispose
    .family<VersionsController, PagedState<VersionRule, String>, VersionsKey>(
      VersionsController.new,
    );

class VersionsController extends PagedController<VersionRule, String> {
  VersionsController(this.key);

  final VersionsKey key;

  @override
  String get initialQuery => '';

  @override
  Gate? get gate => StaffGates.apps;

  @override
  String? watchScope() => ref.watch(staffScopeProvider);

  @override
  PagedState<VersionRule, String> build() {
    ref.listen(staffAppsChangedProvider(AppsTopic.versions), (_, _) {
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(refresh());
      });
    });
    return super.build();
  }

  @override
  Future<Paged<VersionRule>> fetch(
    String query,
    int page,
    CancelToken cancelToken,
  ) async {
    final repository = ref.read(staffDeviceRepositoryProvider);
    final list = ListQuery(
      page: page,
      size: kAppsPageSize,
      sortField: 'effectiveFrom',
      filters: [
        applicationFilter(key.appId),
        ...ListQuery.search(query, [
          key.kind == VersionKind.policy
              ? 'minAcceptableVersion'
              : 'versionExpr',
        ]),
      ],
    );
    return switch (key.kind) {
      VersionKind.policy => await repository.policies(
        list,
        cancelToken: cancelToken,
      ),
      VersionKind.allowance => await repository.allowances(
        list,
        cancelToken: cancelToken,
      ),
    };
  }

  @override
  Object? idOf(VersionRule item) => item.id.isEmpty ? null : item.id;

  void search(String text) => setQuery(text.trim());
}

typedef VersionRuleKey = ({VersionKind kind, String id});

/// A version rule as the server has it now: the sheet's refresh and the
/// edit form's prefill without a seed.
final staffVersionRuleProvider = FutureProvider.autoDispose
    .family<VersionRule, VersionRuleKey>((ref, key) {
      final scope = ref.watch(staffScopeProvider);
      if (scope == null) return Completer<VersionRule>().future;
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return ref
          .read(apiClientProvider)
          .runRetrying(
            () => VersionRuleRequest(key.kind, key.id, cancelToken: cancel),
          );
    }, retry: noProviderRetry);

/// The rule as it is after Activate / Deactivate when the answer carried no
/// row.
VersionRule withActive(VersionRule rule, bool active) => switch (rule) {
  final VersionPolicy p => VersionPolicy(
    id: p.id,
    applicationId: p.applicationId,
    minAcceptableVersion: p.minAcceptableVersion,
    effectiveFrom: p.effectiveFrom,
    effectiveTo: p.effectiveTo,
    isActive: active,
    mandatory: p.mandatory,
    notes: p.notes,
  ),
  final VersionAllowance a => VersionAllowance(
    id: a.id,
    applicationId: a.applicationId,
    versionExpression: a.versionExpression,
    scope: a.scope,
    scopeId: a.scopeId,
    effectiveFrom: a.effectiveFrom,
    effectiveTo: a.effectiveTo,
    isActive: active,
    mandatory: a.mandatory,
    reason: a.reason,
  ),
  _ => rule,
};

/// A device or user an allowance can target: [name] is the row's title,
/// [sub] its second line.
@immutable
class ScopeTarget {
  const ScopeTarget({required this.id, required this.name, this.sub});

  /// A device: name, else fingerprint, else id; sub = platform · OS, or the
  /// fingerprint when the name stands alone.
  factory ScopeTarget.device(
    StaffDevice d, {
    String Function(String value)? platformLabel,
  }) {
    final parts = [
      if (d.platform != null) platformLabel?.call(d.platform!) ?? d.platform!,
      ?d.osVersion,
    ];
    final sub = parts.isNotEmpty
        ? parts.join(' · ')
        : d.name != null && d.fingerprint.isNotEmpty
        ? d.fingerprint
        : null;
    return ScopeTarget(id: d.id, name: d.label, sub: sub);
  }

  /// A user: first + last name, else the username; sub = the username (a
  /// phone number shown grouped).
  factory ScopeTarget.user(StaffUser u) {
    final username = u.username;
    final full = [u.firstName, u.lastName].whereType<String>().join(' ');
    return ScopeTarget(
      id: u.id,
      name: u.label,
      sub: username == null || full.trim().isEmpty
          ? null
          : displayPhone(username),
    );
  }

  final String id;
  final String name;
  final String? sub;
}

typedef TargetKey = ({String scope, String id});

/// The names of the devices and users an application's allowances target,
/// looked up as the rows come in: devices in one `id` IN call, users by
/// reading the user list (100 a page) until every id is found. A target
/// that can't be found (or failed) keeps showing its raw id.
final staffAllowanceNamesProvider = NotifierProvider.autoDispose
    .family<AllowanceNames, Map<TargetKey, String>, String>(AllowanceNames.new);

class AllowanceNames extends Notifier<Map<TargetKey, String>> {
  AllowanceNames(this.appId);

  final String appId;

  static const _userPageSize = 100;
  static const _userPagesMax = 20;

  final _asked = <TargetKey>{};
  int _epoch = 0;

  @override
  Map<TargetKey, String> build() {
    ref.watch(staffScopeProvider);
    _asked.clear();
    _epoch++;
    return const {};
  }

  /// A pick from the picker, known before the list reloads.
  void remember(String scope, ScopeTarget target) {
    final key = (scope: scope, id: target.id);
    _asked.add(key);
    state = {...state, key: target.name};
  }

  /// Pull to refresh: names are read again with the rows.
  void forget() {
    _asked.clear();
    _epoch++;
    state = const {};
  }

  Future<void> resolve(Iterable<VersionAllowance> rows) async {
    final devices = <String>{};
    final users = <String>{};
    for (final row in rows) {
      if (row.scopeId.isEmpty) continue;
      final key = (scope: row.scope, id: row.scopeId);
      if (!_asked.add(key)) continue;
      switch (row.scope) {
        case VersionScope.device:
          devices.add(row.scopeId);
        case VersionScope.user:
          users.add(row.scopeId);
      }
    }
    final epoch = _epoch;
    await Future.wait([
      if (devices.isNotEmpty) _devices(devices, epoch),
      if (users.isNotEmpty) _users(users, epoch),
    ]);
  }

  void _add(String scope, Map<String, String> names, int epoch) {
    if (!ref.mounted || epoch != _epoch || names.isEmpty) return;
    state = {
      ...state,
      for (final e in names.entries) (scope: scope, id: e.key): e.value,
    };
  }

  Future<void> _devices(Set<String> ids, int epoch) async {
    try {
      final found = await ref
          .read(staffDeviceRepositoryProvider)
          .devicesByIds(ids);
      _add(VersionScope.device, {
        for (final d in found)
          if (ids.contains(d.id)) d.id: d.label,
      }, epoch);
    } catch (_) {
      // The raw ids stay.
    }
  }

  Future<void> _users(Set<String> ids, int epoch) async {
    final missing = {...ids};
    final repository = ref.read(staffAdminRepositoryProvider);
    try {
      for (var page = 1; page <= _userPagesMax && missing.isNotEmpty; page++) {
        final result = await repository.users(page: page, size: _userPageSize);
        if (!ref.mounted || epoch != _epoch) return;
        final names = <String, String>{
          for (final u in result.items)
            if (missing.remove(u.id)) u.id: u.label,
        };
        _add(VersionScope.user, names, epoch);
        if (!result.hasMore || result.items.isEmpty) break;
      }
    } catch (_) {
      // The raw ids stay.
    }
  }
}

const kTargetsPageSize = 50;

/// The Device or User picker's list for a scope (DEVICE / USER): 50 a page
/// with the server's search (devices: name or fingerprint; users: the
/// administration search). Dropped when the picker closes.
final staffScopeTargetsProvider = NotifierProvider.autoDispose
    .family<ScopeTargetsController, PagedState<ScopeTarget, String>, String>(
      ScopeTargetsController.new,
    );

class ScopeTargetsController extends PagedController<ScopeTarget, String> {
  ScopeTargetsController(this.scope);

  final String scope;

  @override
  String get initialQuery => '';

  @override
  String? watchScope() => ref.watch(staffScopeProvider);

  @override
  Future<Paged<ScopeTarget>> fetch(
    String query,
    int page,
    CancelToken cancelToken,
  ) async {
    if (scope == VersionScope.user) {
      final users = await ref
          .read(staffAdminRepositoryProvider)
          .users(
            page: page,
            size: kTargetsPageSize,
            search: query,
            cancelToken: cancelToken,
          );
      return Paged(
        items: [for (final u in users.items) ScopeTarget.user(u)],
        pagination: users.pagination,
      );
    }
    Map<String, String>? labels;
    try {
      labels = await ref.read(staffPlatformLabelsProvider.future);
    } catch (_) {
      // Raw platform values then.
    }
    final devices = await ref
        .read(staffDeviceRepositoryProvider)
        .devices(
          ListQuery(
            page: page,
            size: kTargetsPageSize,
            sortField: 'registeredAt',
            filters: ListQuery.search(query, const ['name', 'fingerprint']),
          ),
          cancelToken: cancelToken,
        );
    return Paged(
      items: [
        for (final d in devices.items)
          ScopeTarget.device(
            d,
            platformLabel: (value) => platformLabel(labels, value),
          ),
      ],
      pagination: devices.pagination,
    );
  }

  @override
  Object? idOf(ScopeTarget item) => item.id.isEmpty ? null : item.id;

  void search(String text) => setQuery(text.trim());
}
