import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/record_issue.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/finance/shared/application/voucher_detail.dart';
import 'package:umo_bars_portal/features/finance/shared/domain/voucher_kind.dart';
import 'package:umo_bars_portal/features/finance/shared/presentation/flow_dot.dart';

/// The picker group (column, 8 pt gaps): the voucher's two slots, each with
/// its error line, then Voucher date 4 pt further down. A transfer draws
/// the flow dot between From and To, except while From shows an error
/// (the board then lays them out plainly).
class VoucherPickerGroup extends StatelessWidget {
  const VoucherPickerGroup({
    super.key,
    required this.kind,
    required this.first,
    required this.second,
    required this.date,
    this.firstError,
    this.secondError,
  });

  final VoucherKind kind;

  /// Payment for / Payment from / From account.
  final Widget first;

  /// Payment mode / To account.
  final Widget second;
  final Widget date;
  final Widget? firstError;
  final Widget? secondError;

  @override
  Widget build(BuildContext context) {
    final flow = kind.isTransfer && firstError == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (flow)
          FlowDotPickers(from: first, to: second)
        else ...[
          first,
          ?firstError,
          second,
        ],
        ?secondError,
        Padding(padding: const EdgeInsets.only(top: 4), child: date),
      ],
    );
  }
}

/// Edit, while the voucher and the accounts load: the hero (received,
/// transfer), the three picker rows and, for a payment made, one particular
/// card as skeletons; read as "Loading the payment".
class VoucherFormSkeleton extends StatelessWidget {
  const VoucherFormSkeleton({super.key, required this.kind});

  final VoucherKind kind;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: kind.loadingA11y(context.l10n),
      container: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (kind.hasAmountHero) ...[
              const Skeleton(height: 96, radius: UmoRadius.card),
              const SizedBox(height: 12),
            ],
            const Skeleton(height: 60, radius: UmoRadius.field),
            const Skeleton(height: 76, radius: UmoRadius.field),
            const SizedBox(height: 4),
            const Skeleton(height: 60, radius: UmoRadius.field),
            if (kind.hasParticulars) ...[
              const SizedBox(height: 12),
              const Skeleton(height: 236, radius: UmoRadius.card),
            ],
          ],
        ),
      ),
    );
  }
}

/// What the edit form shows instead of its fields when the voucher can't
/// be read: "This payment is no longer available." with Back (gone, another
/// kind's voucher, or a business switch), or the offline / error card with
/// Try again.
class VoucherFormFailure extends StatelessWidget {
  const VoucherFormFailure({
    super.key,
    required this.kind,
    required this.error,
    required this.onRetry,
    required this.onClose,
  });

  final VoucherKind kind;
  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final issue = voucherFormIssueOf(error);
    if (issue == RecordIssue.notFound || issue == RecordIssue.leave) {
      return VoucherGoneCard(kind: kind, onClose: onClose);
    }
    return ErrorStateView(error: error, onRetry: onRetry);
  }
}

/// The voucher is gone (a failed read, or a 404 on Save).
class VoucherGoneCard extends StatelessWidget {
  const VoucherGoneCard({super.key, required this.kind, required this.onClose});

  final VoucherKind kind;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StateCard(
      icon: kind.icon,
      title: kind.notFound(l10n),
      variant: StateCardVariant.list,
      liveRegion: true,
      actionLabel: l10n.back,
      onAction: onClose,
    );
  }
}

/// The edit form's read failures, as the details screen maps them.
RecordIssue voucherFormIssueOf(Object? error) => recordIssueOf(
  error,
  notFoundWhen: (e) => e is NotThisVoucherKind,
  leaveWhen: (e) => e is VoucherLeftBusiness,
);

/// Edit: the accounts or ledgers to match the voucher against couldn't be
/// read. It stands in for the pickers (never silently empty ones).
class VoucherLookupsFailed extends StatelessWidget {
  const VoucherLookupsFailed({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InlineNotice(
      lead: l10n.finLookupsFailed,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}
