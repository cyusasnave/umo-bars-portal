import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/admin/business/data/business_requests.dart';

/// GET /administration/business/active for the active business: null when
/// there is none ("No active business found"). Loading while a switch runs,
/// fetched again for a new business, dropped when nobody watches it (online
/// only: nothing kept for display). The profile and the update form share
/// it, so the form opened from the profile starts from what it shows.
final businessProfileProvider = FutureProvider.autoDispose<Business?>((ref) {
  final businessId = ref.watch(activeBusinessIdProvider);
  if (businessId == null) return Completer<Business?>().future;
  final cancel = CancelToken();
  ref.onDispose(cancel.cancel);
  return ref.read(businessRepositoryProvider).active(cancelToken: cancel);
}, retry: noProviderRetry);

/// After a 2xx PUT: the profile reads the business again; the business day
/// is refetched (the cutoff moves T); the Switch business sheet's names and
/// the session's active business (Home's title, Settings, the currency
/// prefix) follow. The configuration read is best effort.
void businessProfileSaved(ProviderContainer container) {
  container
    ..invalidate(businessProfileProvider)
    ..invalidate(myBusinessesProvider);
  if (container.exists(businessDayProvider)) {
    unawaited(
      container
          .read(businessDayProvider.notifier)
          .refresh()
          .then<void>((_) {}, onError: (_) {}),
    );
  }
  unawaited(
    container
        .read(sessionControllerProvider.notifier)
        .recheckConfig()
        .then<void>((_) {}, onError: (_) {}),
  );
}
