import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/features/admin/business/application/business_profile.dart';
import 'package:umo_bars_portal/features/admin/business/presentation/business_info_rows.dart';

/// Business profile (Canvas 7 BusinessProfile, BizEmpty): the active
/// business as the portal's page shows it, read-only. A drill-down of the
/// Admin tab (the tab bar stays). The pencil (UPDATE, with a business
/// loaded) opens Update business profile over the tab bar; the form saves,
/// toasts and refreshes this screen. Pull to refresh reads it again; a
/// business switch reloads it for the new business.
class BusinessProfileScreen extends ConsumerStatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  ConsumerState<BusinessProfileScreen> createState() =>
      _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends ConsumerState<BusinessProfileScreen> {
  bool _skeletonShown = false;
  bool _opening = false;

  Future<void> _refresh() async {
    try {
      ref.invalidate(businessProfileProvider);
      await ref.read(businessProfileProvider.future);
    } catch (_) {
      // The notice above the cards says it.
    }
  }

  void _retry() => ref.invalidate(businessProfileProvider);

  void _edit() {
    if (_opening || ModalRoute.of(context)?.isCurrent == false) return;
    _opening = true;
    unawaited(context.push<Object?>(Routes.adminBusinessEdit));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _opening = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(businessProfileProvider);
    final canEdit =
        ref.watch(allowsProvider(AdminGates.businessUpdate)) == true;
    final activeId = ref.watch(activeBusinessIdProvider);
    // A business switch reloads it: the old business isn't shown meanwhile,
    // nor after that reload fails (Riverpod keeps the previous value).
    final reloading = value.isReloading;
    final business =
        (reloading || (value.hasError && value.value?.id != activeId))
        ? null
        : value.value;
    final failed = value.hasError && !value.isLoading;

    final List<Widget> children;
    if (business != null) {
      final blocks = <Widget>[
        BusinessHeaderCard(business: business),
        BusinessInfoCard(business: business),
      ];
      children = [
        if (failed)
          InlineNotice(
            lead: isOfflineError(value.error)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            body: l10n.admBizStaleBody,
            actionLabel: l10n.tryAgain,
            onAction: _retry,
          ),
        for (final (i, block) in blocks.indexed)
          _skeletonShown ? FadeInRise(index: i, child: block) : block,
      ];
    } else if (failed) {
      children = [
        ErrorStateView(
          variant: StateCardVariant.list,
          error: value.error!,
          onRetry: _retry,
          errorTitle: l10n.admBizLoadError,
          offlineBody: l10n.admBizOfflineBody,
        ),
      ];
    } else if (value.hasValue && !reloading && value.value == null) {
      children = [
        StateCard(
          variant: StateCardVariant.list,
          icon: Symbols.storefront_rounded,
          title: l10n.admBizNoBusinessTitle,
          body: l10n.admBizNoBusinessBody,
        ),
      ];
    } else {
      _skeletonShown = true;
      children = [
        BusinessProfileSkeleton(semanticLabel: l10n.admBizLoadingA11y),
      ];
    }

    return PushedScaffold(
      title: l10n.admBusinessProfile,
      backLabel: l10n.backTo(l10n.titleAdministration),
      spacing: 16,
      collapsingTitle: true,
      onRefresh: _refresh,
      actions: [
        if (canEdit && business != null)
          UmoCircleButton.compact(
            icon: Symbols.edit_rounded,
            label: l10n.admEditBusinessA11y,
            onTap: _edit,
          ),
      ],
      children: children,
    );
  }
}
