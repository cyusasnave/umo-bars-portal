import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/async_body.dart';
import 'package:umo_bars_portal/core/widgets/attachments.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/figures.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_preview_sheet.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/purchases/application/purchase_commands.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchase_actions.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchase_rows.dart';
import 'package:umo_bars_portal/features/inventory/purchases/presentation/purchases_states.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/purchase_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/purchase_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/items_line.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/returned_state.dart';

/// A purchase's details (`Routes.purchase(id)`), pushed from a Purchases row
/// with the row as `extra`; the tab bar stays and the Preview / Edit bar
/// sits just above it.
///
/// Draws the row at once and replaces it with GET /core/voucher/{id}, or a
/// skeleton without one. A failed reload keeps the purchase under an inline
/// notice; a 404 says it is no longer available; a 403 or a business switch
/// goes back to Purchases. Edit and Delete stay after supplier returns, as
/// on the portal (owner answer 2).
class PurchaseDetailScreen extends ConsumerStatefulWidget {
  const PurchaseDetailScreen({super.key, required this.id, this.seed});

  /// The voucher id.
  final String id;

  /// The list row it was opened from (a `Purchase`), shown until the record
  /// loads.
  final Object? seed;

  @override
  ConsumerState<PurchaseDetailScreen> createState() =>
      _PurchaseDetailScreenState();
}

class _PurchaseDetailScreenState extends ConsumerState<PurchaseDetailScreen> {
  Purchase? _seed;
  bool _skeletonShown = false;
  bool _left = false;
  bool _popScheduled = false;
  bool _inFlow = false;

  /// The purchase last drawn; after a delete it stays on the page while the
  /// page slides away.
  Purchase? _shown;
  bool _deleted = false;
  Completer<void>? _gone;

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    if (seed is Purchase && seed.id == widget.id) _seed = seed;
  }

  @override
  void dispose() {
    final gone = _gone;
    if (gone != null && !gone.isCompleted) gone.complete();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(purchaseDetailProvider(widget.id));
    try {
      await ref.read(purchaseDetailProvider(widget.id).future);
    } catch (_) {
      // The notice or state card says what went wrong.
    }
  }

  void _retry() => ref.invalidate(purchaseDetailProvider(widget.id));

  void _back() => Navigator.of(context).maybePop();

  void _popWhenShown() {
    if (_popScheduled) return;
    // An offstage pop would leave go_router's branch location on this
    // screen: wait until the Inventory tab shows.
    if (!TickerMode.getValuesNotifier(context).value.enabled) return;
    _popScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route != null && route.isCurrent) {
        Navigator.of(context).pop();
      } else {
        _popScheduled = false;
      }
    });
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

  void _preview(Purchase p, String currency) {
    final l10n = context.l10n;
    unawaited(
      showPdfPreviewSheet(
        context,
        title: p.no,
        url: p.preview,
        fileTitle: 'Purchase-${p.no}',
        documentLabel: l10n.purchaseDocumentA11y(
          p.no,
          p.partyName ?? '',
          formatMoney(p.amount, currency: currency),
        ),
        emptyTitle: l10n.purchaseDocumentNone,
      ),
    );
  }

  void _edit(Purchase p) => unawaited(context.push(Routes.purchaseEdit(p.id)));

  void _actions(Purchase p, PurchaseActionGates gates) => unawaited(
    _flow(() async {
      final action = await runPurchaseActions(context, ref, p, gates);
      if (!mounted || action == null) return;
      switch (action) {
        case PurchaseAction.returnToSupplier:
          unawaited(context.push(Routes.supplierReturnNewFor(voucherNo: p.no)));
        case PurchaseAction.activity:
          unawaited(context.push(Routes.purchaseActivity(p.id), extra: p.no));
        case PurchaseAction.deleted:
          await umoSheetsClosed();
          if (!mounted) return;
          final container = ProviderScope.containerOf(context, listen: false);
          final gone = _gone = Completer<void>();
          final removed = PurchaseRemoved(p.id, gone.future);
          final messenger = context;
          final toast = context.l10n.purchaseDeletedToast;
          final navigator = Navigator.of(context);
          setState(() {
            _shown = p;
            _deleted = true;
          });
          navigator.pop(removed);
          // The lists are bumped only once this screen is disposed (no
          // longer watching the voucher), by Purchases after its row closes
          // or here when nothing under it claimed the result.
          unawaited(
            gone.future.then((_) {
              if (!removed.claimed) purchaseDeletedIn(container);
            }),
          );
          if (messenger.mounted) showUmoToast(messenger, toast);
      }
    }),
  );

  @override
  Widget build(BuildContext context) {
    final provider = purchaseDetailProvider(widget.id);
    ref.listen(provider, (_, next) {
      if (next.hasError &&
          !next.isLoading &&
          purchaseIssueOf(next.error) == RecordIssue.leave) {
        _left = true;
        _popWhenShown();
      }
    });
    final value = ref.watch(provider);
    final issue = value.hasError && !value.isLoading
        ? purchaseIssueOf(value.error)
        : null;
    final stale = value.hasError ? purchaseIssueOf(value.error) : null;

    final shown = _shown;
    if (_deleted && shown != null) {
      return _content(context, shown, error: null, reloading: false);
    }

    final onstage = TickerMode.valuesOf(context).enabled;
    if (_left || issue == RecordIssue.leave) {
      _left = true;
      if (onstage) _popWhenShown();
      return const PurchaseStateScaffold(child: PurchaseSkeleton());
    }

    final purchase = value.value ?? _seed;
    if (issue == RecordIssue.notFound) {
      return PurchaseStateScaffold(child: PurchaseGoneCard(onBack: _back));
    }
    if (purchase == null) {
      if (issue == RecordIssue.offline || issue == RecordIssue.failed) {
        return PurchaseStateScaffold(
          child: ErrorStateView(
            error: value.error!,
            onRetry: _retry,
            offlineBody: context.l10n.purchasesOfflineBody,
          ),
        );
      }
      _skeletonShown = true;
      return const PurchaseStateScaffold(child: PurchaseSkeleton());
    }
    _shown = purchase;
    return _content(
      context,
      purchase,
      error: stale == RecordIssue.offline || stale == RecordIssue.failed
          ? value.error
          : null,
      reloading: value.isLoading && (value.hasValue || value.hasError),
    );
  }

  Widget _content(
    BuildContext context,
    Purchase p, {
    required Object? error,
    required bool reloading,
  }) {
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    final today = ref.watch(businessDateProvider);
    final canEdit =
        ref.watch(allowsProvider(InventoryGates.purchaseUpdate)) == true;
    final gates = watchPurchaseActionGates(ref);
    final day = purchaseDay(context, p.date, today);
    final none = l10n.valueNone;
    final returnedState = purchaseReturnedState(p);
    final chip = returnedChip(context, returnedState);
    final returned = returnedQuantityOf(p);

    String money(num value) => formatMoney(value, currency: currency);
    KeyValueRow kv(String label, String? value) => KeyValueRow(
      label: label,
      value: value ?? none,
      valueColor: value == null ? UmoColors.textTertiary : null,
    );

    final blocks = <Widget>[
      TotalCard(
        label: l10n.total,
        amount: p.amount,
        currency: currency,
        chips: [?chip],
      ),
      DetailSection(
        title: l10n.purchaseDetails,
        child: DetailCard(
          children: [
            kv(l10n.purchaseDate, day.isEmpty ? null : day),
            kv(l10n.purchaseSupplier, p.partyName),
            kv(l10n.purchasePaidFrom, p.account),
            kv(l10n.purchaseAmount, money(p.amount)),
            kv(l10n.purchaseDescription, p.description),
          ],
        ),
      ),
      DetailSection(
        title: returned > 0
            ? l10n.purchaseItemsReturned(p.items.length, returned.round())
            : l10n.purchaseItems(p.items.length),
        child: DetailCard(
          children: [
            for (final item in p.items) _itemRow(context, item, currency),
            SummaryLine(
              label: l10n.total,
              amount: money(p.amount),
              emphasis: true,
            ),
          ],
        ),
      ),
      DetailSection(
        title: l10n.purchaseAttachments,
        child: AttachmentList(
          items: [
            for (final a in p.attachments)
              if (a.url.isNotEmpty) AttachmentItem.existing(a.url),
          ],
          emptyText: l10n.attachmentsNone,
          onView: (i) {
            final urls = [
              for (final a in p.attachments)
                if (a.url.isNotEmpty) a.url,
            ];
            unawaited(openAttachment(context, urls[i]));
          },
        ),
      ),
    ];

    final preview = UmoButton(
      label: l10n.purchasePreview,
      icon: Symbols.description_rounded,
      kind: UmoButtonKind.secondary,
      onPressed: () => _preview(p, currency),
    );

    return PushedScaffold(
      title: p.no,
      subtitle: [if (day.isNotEmpty) day, ?p.partyName].join(' · '),
      subtitleGap: 4,
      backLabel: l10n.purchaseBackToPurchases,
      onRefresh: _refresh,
      actions: [
        if (gates.any)
          UmoCircleButton.compact(
            icon: Symbols.more_horiz_rounded,
            label: l10n.moreActionsA11y,
            onTap: () => _actions(p, gates),
          ),
      ],
      bottomBar: canEdit
          ? ButtonPair(
              leading: preview,
              trailing: UmoButton(
                label: l10n.edit,
                icon: Symbols.edit_rounded,
                onPressed: () => _edit(p),
              ),
            )
          : preview,
      children: [
        if (error != null)
          InlineNotice(
            lead: isOfflineError(error)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            body: l10n.purchaseRefreshStaleBody,
            actionLabel: l10n.tryAgain,
            onAction: _retry,
          ),
        DimWhileLoading(
          loading: reloading,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UmoSpace.pushedBlock,
            children: [
              for (final (i, block) in blocks.indexed)
                _skeletonShown ? FadeInRise(index: i, child: block) : block,
            ],
          ),
        ),
      ],
    );
  }

  /// "Absolut Vodka 1 L" over "2 pc × RWF 26,000 · 1 returned" and its
  /// return chip; the line total at the right.
  Widget _itemRow(BuildContext context, PurchaseItem item, String currency) {
    final l10n = context.l10n;
    final line = l10n.itemsLine(
      itemQuantityText(item.quantity, item.unit),
      formatMoney(item.unitPrice, currency: currency),
    );
    final hint = item.returnedQuantity > 0
        ? l10n.purchaseLineReturned(
            line,
            itemQuantityText(item.returnedQuantity, null),
          )
        : line;
    return LineItemRow(
      name: item.name,
      hint: hint,
      amount: formatMoney(item.totalPrice, currency: currency),
      chip: returnedChip(context, itemReturnedState(item)),
    );
  }
}
