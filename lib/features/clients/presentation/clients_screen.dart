import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/paged_list.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/search_field.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/clients/application/clients.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';
import 'package:umo_bars_portal/features/clients/domain/client_rules.dart';
import 'package:umo_bars_portal/features/clients/presentation/client_rows.dart';
import 'package:umo_bars_portal/features/clients/presentation/client_sheet.dart';

/// Clients (Canvas 3), pushed from the Orders people button at
/// `/inventory/orders/clients`; the tab bar stays with Inventory selected.
/// Every client of the business A–Z, searched on the phone as you type
/// (name, phone, email, TIN), with the count under the card. A row opens
/// the Client sheet; "+" (CREATE) the New client form.
class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  final _search = TextEditingController();
  String _query = '';

  /// Rows fading out after a delete; they leave the list once done.
  final _leaving = <String>{};
  bool _inFlow = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _flow(Future<void> Function() run) async {
    if (_inFlow) return;
    _inFlow = true;
    try {
      await run();
    } finally {
      _inFlow = false;
    }
  }

  void _newClient() => unawaited(_flow(() => runNewClientFlow(context, ref)));

  void _openClient(Client client) => unawaited(
    _flow(() async {
      final removed = await runClientFlow(context, ref, client);
      if (removed == null || !mounted) return;
      // The row leaves once the passcode sheet is down, with the toast.
      await umoSheetsClosed();
      if (!mounted) return;
      final visible = filterClients(
        ref.read(clientsProvider).clients ?? const [],
        _query,
      ).any((c) => c.id == removed.client.id);
      if (visible) {
        setState(() => _leaving.add(removed.client.id));
      } else {
        _left(removed.client.id);
      }
      if (removed.deleted) {
        showUmoToast(
          context,
          context.l10n.clientDeletedToast(removed.client.name),
        );
      }
    }),
  );

  void _left(String id) {
    final clients = ref.read(clientsProvider.notifier);
    clients.remove(id);
    clients.refetchQuietly();
    if (mounted) setState(() => _leaving.remove(id));
  }

  void _clearSearch() {
    _search.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (previous, next) {
      if (previous != next && _leaving.isNotEmpty) {
        setState(_leaving.clear);
      }
    });
    final l10n = context.l10n;
    final state = ref.watch(clientsProvider);
    final notifier = ref.read(clientsProvider.notifier);
    final canCreate =
        ref.watch(allowsProvider(OrdersGates.clientCreate)) == true;

    return PushedScaffold.slivers(
      title: l10n.clientsTitle,
      backLabel: l10n.clientsBackToOrders,
      // The search field's box has 2 pt of slop above and below it, so the
      // drawn field sits 16 pt from the title and the card.
      spacing: 16 - UmoSearchField.hitSlop,
      onRefresh: notifier.refresh,
      actions: [
        if (canCreate)
          UmoCircleButton.compact(
            icon: Symbols.add_rounded,
            label: l10n.clientsNew,
            onTap: _newClient,
          ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: UmoSearchField(
            placeholder: l10n.clientsSearchPlaceholder,
            controller: _search,
            debounce: Duration.zero,
            onQuery: (query) => setState(() => _query = query),
          ),
        ),
        SliverMainAxisGroup(slivers: _body(state, canCreate: canCreate)),
      ],
    );
  }

  List<Widget> _body(ClientsState state, {required bool canCreate}) {
    final l10n = context.l10n;
    final notifier = ref.read(clientsProvider.notifier);
    final clients = state.clients;

    if (state.showError) {
      return [
        SliverToBoxAdapter(
          child: _FadeIn(
            child: ErrorStateView(
              error: state.error!,
              onRetry: () => unawaited(notifier.refresh()),
              offlineBody: l10n.clientsOfflineBody,
            ),
          ),
        ),
      ];
    }
    if (clients == null) {
      return [
        SliverToBoxAdapter(
          child: ListSkeleton(
            label: l10n.clientsLoading,
            rows: 6,
            avatar: true,
            trailing: false,
          ),
        ),
      ];
    }

    final notice = state.refreshError;
    final slivers = <Widget>[
      if (notice != null)
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 16),
          sliver: SliverToBoxAdapter(
            child: InlineNotice(
              lead: isOfflineError(notice)
                  ? l10n.listRefreshOfflineLead
                  : l10n.listRefreshFailedLead,
              body: l10n.listRefreshStaleBody,
              actionLabel: l10n.tryAgain,
              onAction: () => unawaited(notifier.refresh()),
            ),
          ),
        ),
    ];

    final shown = filterClients(clients, _query);
    if (clients.isEmpty && _query.isEmpty) {
      return [
        ...slivers,
        SliverToBoxAdapter(
          child: _FadeIn(
            child: StateCard(
              variant: StateCardVariant.list,
              icon: Symbols.group_rounded,
              title: l10n.clientsEmptyTitle,
              actionLabel: canCreate ? l10n.clientsNew : null,
              onAction: canCreate ? _newClient : null,
            ),
          ),
        ),
      ];
    }
    if (shown.isEmpty) {
      return [
        ...slivers,
        SliverPadding(
          padding: const EdgeInsets.only(top: 32),
          sliver: SliverToBoxAdapter(
            child: _FadeIn(
              // Clear search sits 10 pt under the title: the board draws no
              // extra margin above it, unlike the Orders empty cards.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  StateCard(
                    variant: StateCardVariant.list,
                    bare: true,
                    liveRegion: true,
                    icon: Symbols.person_search_rounded,
                    title: l10n.clientsNoMatch(_query),
                  ),
                  UmoButton.emptyAction(
                    label: l10n.clientsClearSearch,
                    onPressed: _clearSearch,
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    return [
      ...slivers,
      PagedCardSliver<Client>(
        // A new business replays the rows' fade-in.
        key: ValueKey(state.businessId),
        page: PagedItems(items: shown, hasMore: false),
        itemBuilder: (context, client, _) => ClientRow(
          key: ValueKey(client.id),
          client: client,
          onTap: () => _openClient(client),
          leaving: _leaving.contains(client.id),
          onLeft: () => _left(client.id),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.only(top: 16),
        sliver: SliverToBoxAdapter(
          // Announces the new count while a search narrows the list.
          child: Semantics(
            liveRegion: _query.isNotEmpty,
            child: Text(
              l10n.clientsCount(shown.length),
              textAlign: TextAlign.center,
              style: UmoType.footnote,
            ),
          ),
        ),
      ),
    ];
  }
}

/// State cards fade in over 150 ms when they appear; at once under Reduce
/// Motion.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (UmoMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}
