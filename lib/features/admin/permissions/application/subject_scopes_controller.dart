import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';

/// Finds [id] in the catalog (a deep link, or a refresh that dropped the
/// seed).
AccessResource? findAccessResource(Iterable<AccessResource> nodes, String id) {
  for (final node in nodes) {
    if (node.id == id) return node;
    final found = findAccessResource(node.children, id);
    if (found != null) return found;
  }
  return null;
}

/// What the resource screen hands the subject screen (`extra`): the menu
/// and the role or user, so the header shows at once.
@immutable
class SubjectSeed {
  const SubjectSeed({required this.resource, required this.subject});

  final AccessResource resource;
  final ResourceSubject subject;
}

typedef SubjectKey = ({String resourceId, String subjectId});

/// The switch whose call is running, and switches already saved whose
/// fresh holders haven't arrived yet (a failed refetch keeps them right).
@immutable
class SubjectScopesState {
  const SubjectScopesState({this.busyScopeId, this.overrides = const {}});

  final String? busyScopeId;

  /// Scope id → on, shown instead of the holders' answer.
  final Map<String, bool> overrides;

  bool get busy => busyScopeId != null;

  SubjectScopesState copyWith({
    String? Function()? busyScopeId,
    Map<String, bool>? overrides,
  }) => SubjectScopesState(
    busyScopeId: busyScopeId != null ? busyScopeId() : this.busyScopeId,
    overrides: overrides ?? this.overrides,
  );
}

sealed class ScopeToggleOutcome {
  const ScopeToggleOutcome();
}

/// Saved: toast "Permission assigned/unassigned successfully.".
class ScopeToggled extends ScopeToggleOutcome {
  const ScopeToggled({required this.on});

  final bool on;
}

/// The grant was already gone (404 on revoke): the switches show the real
/// state again, nothing to say.
class ScopeSettled extends ScopeToggleOutcome {
  const ScopeSettled();
}

/// Refused or offline: the switch went back; toast the error.
class ScopeToggleFailed extends ScopeToggleOutcome {
  const ScopeToggleFailed(this.error);

  final Object error;
}

/// A role's (or user's) switches on one menu (critic 60): one call at a
/// time for the screen; the tapped switch shows its new value while the
/// others wait, then every switch settles from the refetched holders. A
/// failure puts the switch back.
final subjectScopesProvider = NotifierProvider.autoDispose
    .family<SubjectScopesController, SubjectScopesState, SubjectKey>(
      SubjectScopesController.new,
    );

class SubjectScopesController extends Notifier<SubjectScopesState> {
  SubjectScopesController(this.key);

  final SubjectKey key;

  @override
  SubjectScopesState build() {
    ref.listen(resourceSubjectsProvider(key.resourceId), (_, next) {
      // A fresh answer (not a failed refetch) replaces the saved values,
      // except the one whose call is still running.
      final fresh = next.hasValue && !next.isLoading && !next.hasError;
      if (!fresh || state.overrides.isEmpty) return;
      final busy = state.busyScopeId;
      state = state.copyWith(
        overrides: {
          if (busy != null && state.overrides[busy] != null)
            busy: state.overrides[busy]!,
        },
      );
    });
    return const SubjectScopesState();
  }

  /// The subject's grant of [scopeId] as last answered; none when it holds
  /// nothing (a role whose last scope was turned off is no longer listed).
  ScopeGrant? _grantFor(ProviderContainer container, String scopeId) {
    final subjects = container
        .read(resourceSubjectsProvider(key.resourceId))
        .value;
    for (final subject in subjects ?? const <ResourceSubject>[]) {
      if (subject.subjectId == key.subjectId) return subject.grantFor(scopeId);
    }
    return null;
  }

  /// Turns [scope] [on] or off. Null while another call runs.
  Future<ScopeToggleOutcome?> toggle(AccessScope scope, {required bool on}) {
    if (state.busy) return Future.value();
    return _run(scope, on);
  }

  Future<ScopeToggleOutcome> _run(AccessScope scope, bool on) async {
    // Kept so a save that answers after the screen closed still refreshes.
    final container = ref.container;
    final before = state.overrides;
    state = SubjectScopesState(
      busyScopeId: scope.id,
      overrides: {...before, scope.id: on},
    );
    final repo = ref.read(adminRepositoryProvider);
    var holdersFailed = false;
    try {
      if (on) {
        await repo.grant(key.resourceId, [
          (subjectId: key.subjectId, scopeId: scope.id),
        ]);
      } else {
        // An override was saved after the holders were last read: its
        // permissionId (or its absence) there is stale.
        var grant = before.containsKey(scope.id)
            ? null
            : _grantFor(container, scope.id);
        if (grant == null) {
          if (!await _refetch()) {
            holdersFailed = true;
            throw container
                    .read(resourceSubjectsProvider(key.resourceId))
                    .error ??
                StateError('holders unavailable');
          }
          grant = _grantFor(container, scope.id);
        }
        if (grant == null) {
          // The fresh holders confirm it is off.
          if (ref.mounted) {
            state = SubjectScopesState(
              overrides: {...state.overrides}..remove(scope.id),
            );
          }
          return const ScopeSettled();
        }
        await repo.revoke(key.resourceId, grant.permissionId);
      }
    } catch (error) {
      if (!ref.mounted) return ScopeToggleFailed(error);
      final gone = !holdersFailed && isAdminGone(error);
      state = SubjectScopesState(
        busyScopeId: gone ? scope.id : null,
        overrides: gone ? ({...before}..remove(scope.id)) : before,
      );
      if (!gone) return ScopeToggleFailed(error);
      // A revoke of a grant already removed: show what the server holds.
      // A grant refused with 404 (role or scope removed) still says so.
      await _refetch();
      if (ref.mounted) state = state.copyWith(busyScopeId: () => null);
      return on ? ScopeToggleFailed(error) : const ScopeSettled();
    }
    container.afterPermissionChange(resourceId: key.resourceId);
    if (!ref.mounted) return ScopeToggled(on: on);
    // Saved: the caller toasts now; the switch stays busy until the holders
    // are read again.
    unawaited(_settle(scope.id));
    return ScopeToggled(on: on);
  }

  Future<void> _settle(String scopeId) async {
    final fresh = await _refetch();
    if (!ref.mounted) return;
    state = SubjectScopesState(
      overrides: fresh
          ? ({...state.overrides}..remove(scopeId))
          : state.overrides,
    );
  }

  /// Reads the holders again; false when that failed (the screen's notice
  /// offers Try again, and saved values stay shown meanwhile).
  Future<bool> _refetch() async {
    if (!ref.mounted) return false;
    final provider = resourceSubjectsProvider(key.resourceId);
    if (!ref.read(provider).isLoading) ref.invalidate(provider);
    try {
      await ref.read(provider.future);
      return true;
    } catch (_) {
      return false;
    }
  }
}
