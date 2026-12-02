import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';

/// Shows one sheet of a flow (what [open] pushes, synchronously) and closes
/// it, with anything over it such as the discard prompt, if the active
/// business changes while it is up: its record belongs to the old business,
/// so a save or delete would be refused. Returns what the sheet returned,
/// or null when it was closed this way.
///
/// ```dart
/// final saved = await showWhileSameBusiness(
///   context,
///   () => showSupplierFormSheet(context, editing: supplier),
/// );
/// ```
Future<T?> showWhileSameBusiness<T>(
  BuildContext context,
  Future<T?> Function() open,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context, rootNavigator: true);
  final shown = open();
  // The sheet route was pushed synchronously; it is the top route now.
  Route<dynamic>? sheet;
  navigator.popUntil((route) {
    sheet = route;
    return true;
  });
  final watch = container.listen<String?>(activeBusinessIdProvider, (
    previous,
    next,
  ) {
    if (previous == next) return;
    scheduleMicrotask(() {
      final route = sheet;
      if (route == null || !route.isActive || !navigator.mounted) return;
      navigator.popUntil((r) => identical(r, route));
      if (route.isCurrent) navigator.pop();
    });
  });
  try {
    return await shown;
  } finally {
    watch.close();
  }
}

/// Wrap a sheet's content: closes that sheet when the active business
/// changes (a switch, a lock or a sign-out), because what it shows belongs
/// to the business it was opened in (a preview, a details sheet).
class CloseOnBusinessSwitch extends ConsumerStatefulWidget {
  const CloseOnBusinessSwitch({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CloseOnBusinessSwitch> createState() =>
      _CloseOnBusinessSwitchState();
}

class _CloseOnBusinessSwitchState extends ConsumerState<CloseOnBusinessSwitch> {
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    ref.listenManual(activeBusinessIdProvider, (previous, next) {
      if (previous != next) _close();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  void _close() {
    final route = _route;
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      route.navigator?.pop();
    } else {
      route.navigator?.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Wrap a full-screen form's body: when the active business changes, the
/// form closes at once, without the discard prompt, together with any sheet
/// or prompt over it (critic 56). Nothing typed for the old business may be
/// saved under the new one.
class PopFormOnBusinessSwitch extends ConsumerStatefulWidget {
  const PopFormOnBusinessSwitch({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PopFormOnBusinessSwitch> createState() =>
      _PopFormOnBusinessSwitchState();
}

class _PopFormOnBusinessSwitchState
    extends ConsumerState<PopFormOnBusinessSwitch> {
  ModalRoute<Object?>? _route;

  @override
  void initState() {
    super.initState();
    ref.listenManual(activeBusinessIdProvider, (previous, next) {
      if (previous != next) scheduleMicrotask(_close);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  void _close() {
    final route = _route;
    final navigator = route?.navigator;
    if (route == null || navigator == null || !route.isActive) return;
    if (!navigator.mounted) return;
    // Navigator.pop ignores PopScope, so the discard prompt never asks.
    navigator.popUntil((r) => identical(r, route));
    if (route.isCurrent) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
