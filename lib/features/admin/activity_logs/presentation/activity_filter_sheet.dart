import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_requests.dart';
import 'package:umo_bars_portal/core/widgets/record_activity/activity_rows.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';

/// What "Apply filters" chose: [operation] null is Any.
typedef ActivityFilterResult = ({ActivityOperation? operation});

/// "Filter activity logs" (Canvas 7 ActFilter): a white sheet hugging its
/// content with OPERATION TYPE (Any · Create · Update · Delete, one row of
/// in-sheet chips) and "Apply filters". The draft starts at [applied]; Close,
/// the scrim or a swipe drops it. No count and no Clear all, as the board
/// and the portal. Closes on a business switch. Null when closed.
Future<ActivityFilterResult?> showActivityFilterSheet(
  BuildContext context, {
  required ActivityOperation? applied,
}) {
  final l10n = context.l10n;
  return showWhileSameBusiness<ActivityFilterResult>(
    context,
    () => showUmoSheet<ActivityFilterResult>(
      context,
      title: l10n.actFilterTitle,
      builder: (context, controller) =>
          _FilterBody(controller: controller, applied: applied),
    ),
  );
}

class _FilterBody extends StatefulWidget {
  const _FilterBody({required this.controller, required this.applied});

  final ScrollController controller;
  final ActivityOperation? applied;

  @override
  State<_FilterBody> createState() => _FilterBodyState();
}

class _FilterBodyState extends State<_FilterBody> {
  late ActivityOperation? _draft = widget.applied;

  static const _operations = [
    ActivityOperation.create,
    ActivityOperation.update,
    ActivityOperation.delete,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UmoSheetBody(
      controller: widget.controller,
      footer: UmoButton(
        label: l10n.periodApplyFilters,
        onPressed: () =>
            Navigator.of(context)
                .pop<ActivityFilterResult>((operation: _draft)),
      ),
      child: OptionChipSection(
        title: l10n.activityOperationType,
        headerSemantics: false,
        child: ChipScroller<ActivityOperation?>(
          tone: OptionChipTone.sheet,
          semanticLabel: l10n.activityOperationType,
          value: _draft,
          onChanged: (value) => setState(() => _draft = value),
          options: [
            (value: null, label: l10n.filterAny, icon: null),
            for (final op in _operations)
              (value: op, label: op.label(l10n, ''), icon: null),
          ],
        ),
      ),
    );
  }
}
