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
import 'package:umo_bars_portal/core/widgets/detail_bottom_bar.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_preview_sheet.dart';
import 'package:umo_bars_portal/core/widgets/record_issue.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/top_bar.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/finance/shared/application/voucher_detail.dart';
import 'package:umo_bars_portal/features/finance/shared/data/voucher_models.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/vouchers/application/voucher_commands.dart';
import 'package:umo_bars_portal/features/finance/vouchers/presentation/voucher_actions.dart';
import 'package:umo_bars_portal/features/finance/vouchers/presentation/voucher_detail_widgets.dart';

RecordIssue _issueOf(Object? error) => recordIssueOf(
  error,
  notFoundWhen: (e) => e is NotThisVoucherKind,
  leaveWhen: (e) => e is VoucherLeftBusiness,
);

/// One voucher (`{list}/:id`, Canvas 5 DetMade / DetReceived / DetTransfer),
/// pushed from a list row with the row as `extra`; the tab bar stays and
/// the Slip / Edit bar sits just above it.
///
/// Draws the row at once and replaces it with GET /core/voucher/{id}, or a
/// skeleton without one; it reads again after every save of its kind. A
/// failed reload keeps the voucher under an inline notice; a 404 (or
/// another kind's id) says it is no longer available; a 403 or a business
/// switch goes back to the list. Credit-sale receipts keep Edit and Delete
/// (owner, 2/12).
///
/// After a delete it pops with a [VoucherRemoved] for the list to claim.
class VoucherDetailScreen extends ConsumerStatefulWidget {
  const VoucherDetailScreen({
    super.key,
    required this.kind,
    required this.id,
    this.seed,
  });

  final VoucherKind kind;
  final String id;

  /// The route's `extra`: a [Voucher] row, or anything else (ignored).
  final Object? seed;

  @override
  ConsumerState<VoucherDetailScreen> createState() =>
      _VoucherDetailScreenState();
}

class _VoucherDetailScreenState extends ConsumerState<VoucherDetailScreen> {
  Voucher? _seed;
  bool _skeletonShown = false;
  bool _left = false;
  bool _popScheduled = false;
  bool _inFlow = false;

  /// The voucher last drawn; after a delete it stays on the page while the
  /// page slides away.
  Voucher? _shown;
  bool _deleted = false;
  Completer<void>? _gone;

  VoucherRef get _ref => (kind: widget.kind, id: widget.id);

  @override
  void initState() {
    super.initState();
    final seed = widget.seed;
    if (seed is Voucher && seed.id == widget.id && seed.kind == widget.kind) {
      _seed = seed;
    }
  }

  @override
  void dispose() {
    final gone = _gone;
    if (gone != null && !gone.isCompleted) gone.complete();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(voucherDetailProvider(_ref));
    try {
      await ref.read(voucherDetailProvider(_ref).future);
    } catch (_) {
      // The notice or state card says what went wrong.
    }
  }

  void _retry() => ref.invalidate(voucherDetailProvider(_ref));

  void _back() => Navigator.of(context).maybePop();

  void _popWhenShown() {
    if (_popScheduled) return;
    // An offstage pop would leave go_router's branch location on this
    // screen: wait until the Finance tab shows.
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

  /// The server's A4 slip. A reload in flight (after an edit) is awaited
  /// first, because every save gives the slip a new URL.
  void _slip(Voucher shown, String currency) => unawaited(
    _flow(() async {
      var v = shown;
      final provider = voucherDetailProvider(_ref);
      if (ref.read(provider).isLoading) {
        try {
          v = await ref.read(provider.future);
        } catch (_) {
          // Keep the voucher on screen.
        }
      }
      if (!mounted) return;
      final l10n = context.l10n;
      final kind = widget.kind;
      await showPdfPreviewSheet(
        context,
        title: v.no,
        url: v.preview,
        fileTitle: kind.slipFileTitle(v.no),
        documentLabel: l10n.finSlipA11y(
          kind.slipName(l10n),
          v.no,
          formatMoney(v.amount, currency: v.currency ?? currency),
        ),
        emptyTitle: l10n.finSlipNotReady,
        loadFailed: l10n.finSlipLoadFailed,
        placeholder: PdfPlaceholder.slip,
      );
    }),
  );

  /// The shown voucher seeds the form only once the details are fresh: a
  /// row seed, a reload after a save or a failed reload would prefill old
  /// values that Save (a full replacement) writes back. Otherwise the form
  /// reads the record itself; an incomplete seed still names it for the
  /// back label.
  void _edit(Voucher v) {
    final state = ref.read(voucherDetailProvider(_ref));
    final fresh = state.hasValue && !state.isLoading && !state.hasError;
    unawaited(
      context.push(
        Routes.voucherEdit(widget.kind, v.id),
        extra: fresh
            ? v
            : Voucher(
                id: v.id,
                no: v.no,
                type: v.type,
                ledger: v.ledger,
                account: v.account,
                amount: v.amount,
                isComplete: false,
              ),
      ),
    );
  }

  void _actions(Voucher v, VoucherActionGates gates, String currency) =>
      unawaited(
        _flow(() async {
          final action = await runVoucherActions(
            context,
            ref,
            v,
            widget.kind,
            gates,
            currency: currency,
          );
          if (!mounted || action == null) return;
          switch (action) {
            case VoucherAction.activity:
              unawaited(
                context.push(
                  Routes.voucherActivity(widget.kind, v.id),
                  extra: v.no,
                ),
              );
            case VoucherAction.deleted:
            case VoucherAction.alreadyGone:
              await umoSheetsClosed();
              if (!mounted) return;
              _leaveDeleted(v, already: action == VoucherAction.alreadyGone);
          }
        }),
      );

  void _leaveDeleted(Voucher v, {required bool already}) {
    final kind = widget.kind;
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final gone = _gone = Completer<void>();
    final removed = VoucherRemoved(kind, v.id, gone.future);
    final messenger = context;
    final toast = already ? l10n.finAlreadyDeleted : kind.deletedToast(l10n);
    final navigator = Navigator.of(context);
    setState(() {
      _shown = v;
      _deleted = true;
    });
    navigator.pop(removed);
    // The list and balances are bumped only once this screen is disposed
    // (no longer watching the voucher): by the list after its row closes,
    // or here when nothing under it claimed the result.
    unawaited(
      gone.future.then((_) {
        if (!removed.claimed) voucherDeletedIn(container, kind);
      }),
    );
    if (messenger.mounted) showUmoToast(messenger, toast);
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final provider = voucherDetailProvider(_ref);
    ref.listen(provider, (_, next) {
      if (next.hasError &&
          !next.isLoading &&
          _issueOf(next.error) == RecordIssue.leave) {
        _left = true;
        _popWhenShown();
      }
    });
    final value = ref.watch(provider);
    final issue = value.hasError && !value.isLoading
        ? _issueOf(value.error)
        : null;
    final stale = value.hasError ? _issueOf(value.error) : null;

    final shown = _shown;
    if (_deleted && shown != null) {
      return _content(context, shown, error: null, reloading: false);
    }

    final onstage = TickerMode.valuesOf(context).enabled;
    if (_left || issue == RecordIssue.leave) {
      _left = true;
      if (onstage) _popWhenShown();
      return VoucherStateScaffold(
        kind: kind,
        child: VoucherSkeleton(kind: kind),
      );
    }

    if (issue == RecordIssue.notFound) {
      return VoucherStateScaffold(
        kind: kind,
        child: VoucherGoneCard(kind: kind, onBack: _back),
      );
    }
    final voucher = value.value ?? _seed;
    if (voucher == null) {
      if (issue != null && issue.isError) {
        return VoucherStateScaffold(
          kind: kind,
          child: VoucherErrorCard(
            kind: kind,
            error: value.error!,
            onRetry: _retry,
          ),
        );
      }
      _skeletonShown = true;
      return VoucherStateScaffold(
        kind: kind,
        child: VoucherSkeleton(kind: kind),
      );
    }
    _shown = voucher;
    return _content(
      context,
      voucher,
      error: stale != null && stale.isError ? value.error : null,
      reloading: value.isLoading && (value.hasValue || value.hasError),
    );
  }

  Widget _content(
    BuildContext context,
    Voucher v, {
    required Object? error,
    required bool reloading,
  }) {
    final l10n = context.l10n;
    final kind = widget.kind;
    final String business = ref.watch(currencyCodeProvider);
    final currency = v.currency ?? business;
    final today = ref.watch(businessDateProvider);
    final canEdit = ref.watch(allowsProvider(kind.gates.update)) == true;
    final gates = watchVoucherActionGates(ref, kind);
    final day = voucherDay(context, v.date, today);
    final blocks = voucherDetailBlocks(
      context,
      voucher: v,
      kind: kind,
      currency: currency,
      day: day,
    );

    return PushedScaffold(
      title: v.no,
      subtitle: voucherSubtitle(v, kind, day),
      subtitleGap: 4,
      collapsingTitle: true,
      backLabel: voucherBackLabel(l10n, kind),
      onRefresh: _refresh,
      actions: [
        if (gates.any)
          UmoCircleButton.compact(
            icon: Symbols.more_horiz_rounded,
            label: l10n.moreActionsA11y,
            onTap: () => _actions(v, gates, currency),
          ),
      ],
      bottomBar: DetailBottomBar(
        leading: UmoButton(
          label: l10n.finSlip,
          icon: Symbols.description_rounded,
          kind: UmoButtonKind.secondary,
          onPressed: () => _slip(v, currency),
        ),
        trailing: canEdit
            ? UmoButton(
                label: l10n.edit,
                icon: Symbols.edit_rounded,
                onPressed: () => _edit(v),
              )
            : null,
      ),
      children: [
        if (error != null)
          InlineNotice(
            lead: isOfflineError(error)
                ? l10n.listRefreshOfflineLead
                : l10n.listRefreshFailedLead,
            body: kind == VoucherKind.contra
                ? l10n.finTransferStaleBody
                : l10n.finPaymentStaleBody,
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
}
