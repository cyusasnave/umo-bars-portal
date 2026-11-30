import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/avatar.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';

/// The Switch business sheet, opened from Settings and from Home's business
/// switcher (only when `config.assignedToMultipleBusinesses`). Picking the
/// business the app is on (or heading to) just closes it. Picking another
/// closes it, pops Settings in the same motion, goes to Home (staff Home for
/// staff) and starts the switch. The business Home shows the skeleton and
/// toasts the result; staff have no such Home, so the result is toasted here.
Future<void> showSwitchBusinessSheet(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final router = GoRouter.of(context);
  final overSettings = router.state.matchedLocation.startsWith(Routes.settings);
  final target = await showUmoSheet<BusinessSummary>(
    context,
    title: context.l10n.switchBusinessTitle,
    padding: UmoSheetBody.listPadding,
    child: const _BusinessList(),
  );
  if (target == null) return;
  final notifier = container.read(businessSwitchProvider.notifier);
  final session = container.read(sessionControllerProvider);
  final currentId = notifier.pendingId ?? session.config?.activeBusiness?.id;
  final outOfSync =
      container.read(businessSwitchProvider) is BusinessSwitchOutOfSync;
  if (target.id == currentId && !outOfSync) return;
  final staff = session.stage == SessionStage.staff;
  // Pop (not just go) so Settings slides back while the sheet closes; a bare
  // go() would drop Settings without its back motion.
  if (overSettings && router.canPop()) router.pop();
  router.go(staff ? Routes.staffHome : Routes.home);
  unawaited(notifier.switchTo(target));
  if (staff) _toastForStaff(container, router);
}

/// The toast for a settled switch, shared by the business Home and the staff
/// shell: "Now showing {name}", or an error. Null while a switch runs or when
/// none happened. [currentName] is the business still on after a failure.
({String message, bool error})? switchResultToast(
  AppLocalizations l10n,
  BusinessSwitchState result, {
  required String currentName,
}) => switch (result) {
  BusinessSwitchDone(:final business) => (
    message: l10n.switchBusinessToast(business.name),
    error: false,
  ),
  BusinessSwitchFailed(:final target, :final failure) => (
    message: result.unavailable
        ? l10n.switchBusinessUnavailable(target.name)
        : failure is NetworkFailure
        ? l10n.switchBusinessOffline(currentName)
        : l10n.switchBusinessFailed(target.name),
    error: true,
  ),
  BusinessSwitchOutOfSync(:final target) => (
    message: l10n.switchBusinessFailed(target.name),
    error: true,
  ),
  _ => null,
};

/// Waits for the staff switch to settle; one wait covers picks made while it
/// runs, as only the last one is announced.
ProviderSubscription<BusinessSwitchState>? _staffWait;

void _toastForStaff(ProviderContainer container, GoRouter router) {
  if (_staffWait != null) return;
  if (container.read(businessSwitchProvider) is! BusinessSwitching) return;
  _staffWait = container.listen<BusinessSwitchState>(businessSwitchProvider, (
    _,
    result,
  ) {
    if (result is BusinessSwitching) return;
    _staffWait?.close();
    _staffWait = null;
    final session = container.read(sessionControllerProvider);
    if (session.stage != SessionStage.staff) return;
    final context = _rootOverlayContext(router);
    if (context == null) return;
    final toast = switchResultToast(
      context.l10n,
      result,
      currentName: session.config?.activeBusiness?.name ?? '',
    );
    if (toast != null) {
      showUmoToast(context, toast.message, error: toast.error);
    }
  });
}

/// A context inside one of the root overlay's entries, as [showUmoToast]
/// needs: Settings, which started the switch, is gone by the time it settles.
BuildContext? _rootOverlayContext(GoRouter router) {
  final overlay = router.routerDelegate.navigatorKey.currentState?.overlay;
  if (overlay == null || !overlay.mounted) return null;
  BuildContext? inside;
  void visit(Element element) {
    if (inside != null) return;
    if (Overlay.maybeOf(element) != null) {
      inside = element;
    } else {
      element.visitChildElements(visit);
    }
  }

  overlay.context.visitChildElements(visit);
  return inside;
}

class _BusinessList extends ConsumerStatefulWidget {
  const _BusinessList();

  @override
  ConsumerState<_BusinessList> createState() => _BusinessListState();
}

class _BusinessListState extends ConsumerState<_BusinessList> {
  String? _picked;

  /// The check moves to the row while the sheet closes.
  void _pick(BusinessSummary business) {
    if (_picked != null) return;
    setState(() => _picked = business.id);
    Navigator.of(context).pop(business);
  }

  @override
  Widget build(BuildContext context) {
    final businesses = ref.watch(myBusinessesProvider);
    final list = businesses.value ?? const <BusinessSummary>[];
    final Widget body;
    if (list.isNotEmpty) {
      body = _list(context, list);
    } else if (!businesses.isLoading &&
        (businesses.hasError || businesses.hasValue)) {
      body = _failed(context, businesses.error);
    } else {
      body = const _LoadingRows();
    }
    return AnimatedSize(
      duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.expand,
      curve: UmoMotion.ease,
      alignment: Alignment.topCenter,
      child: body,
    );
  }

  Widget _list(BuildContext context, List<BusinessSummary> list) {
    final activeId = ref.watch(
      sessionControllerProvider.select((s) => s.config?.activeBusiness?.id),
    );
    // While a switch runs, the business it heads to is the checked one.
    ref.watch(businessSwitchProvider);
    final pendingId = ref.read(businessSwitchProvider.notifier).pendingId;
    final selected = _picked ?? pendingId ?? activeId;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: context.l10n.switchBusinessListA11y,
      child: DividedRows(
        children: [
          for (final business in list)
            UmoChoiceRow(
              title: business.name,
              selected: business.id == selected,
              onTap: () => _pick(business),
              leading: InitialsAvatar.forName(
                business.name,
                size: 40,
                tone: business.id == selected
                    ? AvatarTone.business
                    : AvatarTone.businessIdle,
              ),
              minHeight: 68,
              gap: 12,
              titleWeight: FontWeight.w600,
            ),
        ],
      ),
    );
  }

  /// A failed load, or an empty list (nothing to switch to): the error card
  /// with Try again.
  Widget _failed(BuildContext context, Object? error) {
    final l10n = context.l10n;
    final offline = error is NetworkFailure || isOfflineError(error);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: StateCard(
        variant: StateCardVariant.compact,
        liveRegion: true,
        icon: offline ? Symbols.wifi_off_rounded : Symbols.error_rounded,
        iconColor: offline ? UmoColors.textSecondary : UmoColors.danger,
        title: offline ? l10n.noConnectionTitle : l10n.switchBusinessLoadFailed,
        body: offline ? l10n.switchBusinessNoConnectionBody : l10n.errorBody,
        actionLabel: l10n.tryAgain,
        onAction: () => ref.invalidate(myBusinessesProvider),
      ),
    );
  }
}

/// Two placeholder rows in the list's shape while the businesses load.
class _LoadingRows extends StatelessWidget {
  const _LoadingRows();

  static const _nameWidths = [168.0, 136.0];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: context.l10n.switchBusinessLoadingA11y,
      excludeSemantics: true,
      child: DividedRows(
        children: [
          for (final width in _nameWidths)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
                child: Row(
                  spacing: 12,
                  children: [
                    const Skeleton(
                      width: 40,
                      height: 40,
                      radius: UmoRadius.businessTileLarge,
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Skeleton(width: width, height: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
