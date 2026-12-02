import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/application/purchase_form_controller.dart';
import 'package:umo_bars_portal/features/inventory/purchase_form/presentation/draft_notice.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/draft_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_detail.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/purchase_detail.dart';

/// While the draft, the purchase or the product loads: the three picker
/// rows and one line card as skeletons, read as "Loading the purchase".
class PurchaseFormSkeleton extends StatelessWidget {
  const PurchaseFormSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.purchaseFormLoadingA11y,
      container: true,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Skeleton(height: 60, radius: UmoRadius.field),
            Skeleton(height: 60, radius: UmoRadius.field),
            Skeleton(height: 60, radius: UmoRadius.field),
            SizedBox(height: 12),
            Skeleton(height: 190, radius: UmoRadius.card),
          ],
        ),
      ),
    );
  }
}

/// What the form shows instead of its fields when its data can't be read:
/// a draft that is gone ("Purchase not found", portal), a purchase that is
/// gone, or the offline / error card with Try again.
class PurchaseFormFailure extends StatelessWidget {
  const PurchaseFormFailure({
    super.key,
    required this.mode,
    required this.error,
    required this.onRetry,
    required this.onClose,
  });

  final PurchaseFormMode mode;
  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final issue = switch (mode) {
      PurchaseFormMode.complete => draftIssueOf(error),
      PurchaseFormMode.edit => purchaseIssueOf(error),
      PurchaseFormMode.create => null,
    };
    if (issue == RecordIssue.notFound || issue == RecordIssue.leave) {
      final draft = mode == PurchaseFormMode.complete;
      return StateCard(
        icon: Symbols.receipt_long_rounded,
        title: draft ? l10n.draftNotFoundTitle : l10n.purchaseNotFound,
        variant: StateCardVariant.list,
        liveRegion: true,
        actionLabel: draft ? l10n.backToPendingPurchases : l10n.back,
        onAction: draft ? () => backToPendingPurchases(context) : onClose,
      );
    }
    return ErrorStateView(error: error, onRetry: onRetry);
  }
}
