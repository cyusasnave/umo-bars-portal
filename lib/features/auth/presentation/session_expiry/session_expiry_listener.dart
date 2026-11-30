import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/session_expiry/still_there_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_sheet.dart';

/// Opens "Still there?" once each time [SessionState.sessionEndsAt] becomes
/// non-null while there is a session (after the splash), and closes it when
/// the refresh succeeds or the session ends. A page change that drops the
/// sheet (Unlock → Home, Setup → Home) opens it again over the new page.
/// Mount it in `MaterialApp.router`'s `builder`; it shows the sheet on the
/// router's navigator.
class SessionExpiryListener extends ConsumerStatefulWidget {
  const SessionExpiryListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SessionExpiryListener> createState() =>
      _SessionExpiryListenerState();
}

class _SessionExpiryListenerState extends ConsumerState<SessionExpiryListener> {
  ProviderSubscription<DateTime?>? _subscription;
  ModalRoute<Object?>? _route;
  DateTime? _shownFor;
  GoRouter? _router;
  bool _openScheduled = false;

  @override
  void initState() {
    super.initState();
    _subscription = ref.listenManual(
      sessionControllerProvider.select(
        (s) => s.hasSession && s.splashDone ? s.sessionEndsAt : null,
      ),
      (_, endsAt) => _sync(endsAt),
      fireImmediately: true,
    );
    final router = ref.read(appRouterProvider);
    router.routerDelegate.addListener(_onRouteChanged);
    _router = router;
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onRouteChanged);
    _subscription?.close();
    super.dispose();
  }

  // Pages replaced under the sheet take it with them; _open() skips a sheet
  // that is still showing.
  void _onRouteChanged() {
    if (_shownFor != null) _scheduleOpen();
  }

  // One open per frame: the splash hand-off fires both triggers at once,
  // before the first sheet has built and set [_route].
  void _scheduleOpen() {
    if (_openScheduled) return;
    _openScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openScheduled = false;
      _open();
    });
  }

  void _sync(DateTime? endsAt) {
    if (endsAt == null) {
      _shownFor = null;
      _close();
      return;
    }
    if (endsAt == _shownFor) return;
    _shownFor = endsAt;
    _scheduleOpen();
  }

  void _open() {
    if (!mounted || _shownFor == null || (_route?.isActive ?? false)) return;
    final navigatorContext = ref
        .read(appRouterProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    if (navigatorContext == null) return;
    showAuthSheet<void>(
      navigatorContext,
      dismissible: false,
      builder: (sheetContext) {
        _route = ModalRoute.of(sheetContext);
        return const StillThereSheet();
      },
    );
  }

  void _close() {
    final route = _route;
    _route = null;
    if (route == null || !route.isActive) return;
    final navigator = route.navigator;
    if (route.isCurrent) {
      navigator?.pop();
    } else {
      navigator?.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
