import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Where the current screen was pushed from ("/inventory/purchases" for
/// Purchases' +, "/home" for Home's quick action), for a full-screen form's
/// "Back to …" label; null when it can't be told. Read it once, in
/// didChangeDependencies, before anything else is pushed.
String? openerLocation(BuildContext context) {
  try {
    final matches = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .matches;
    if (matches.length < 2 || matches.last is! ImperativeRouteMatch) {
      return null;
    }
    return _leafLocation(matches[matches.length - 2]);
  } catch (_) {
    return null;
  }
}

String _leafLocation(RouteMatchBase match) => switch (match) {
  ImperativeRouteMatch() => match.matchedLocation,
  ShellRouteMatch(:final matches) when matches.isNotEmpty => _leafLocation(
    matches.last,
  ),
  _ => match.matchedLocation,
};
