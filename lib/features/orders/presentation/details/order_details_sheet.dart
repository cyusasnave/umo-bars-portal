import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/utils/quantity.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/orders/data/orders_models.dart';
import 'package:umo_bars_portal/features/orders/domain/order_labels.dart';
import 'package:umo_bars_portal/features/orders/domain/settlement.dart';
import 'package:umo_bars_portal/features/orders/presentation/sale/sale_widgets.dart';

/// The grey, read-only details sheet of an Open or Paid row: the meta line
/// and chips, the payment info card and Payment breakdown of a declared
/// bill, the items with Discount and Bill, and the comment. [draft] is the
/// row as listed (a snapshot: it doesn't follow list refreshes), so it
/// makes no request. Closes by itself if the business changes.
Future<void> showOrderDetailsSheet(
  BuildContext context, {
  required SaleDraft draft,
}) async {
  await showUmoSheet<void>(
    context,
    title: draftRowTitle(context.l10n, draft),
    grey: true,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
    child: _DetailsBody(draft: draft),
  );
}

class _DetailsBody extends ConsumerStatefulWidget {
  const _DetailsBody({required this.draft});

  final SaleDraft draft;

  @override
  ConsumerState<_DetailsBody> createState() => _DetailsBodyState();
}

class _DetailsBodyState extends ConsumerState<_DetailsBody> {
  String? _business;

  @override
  void initState() {
    super.initState();
    _business = ref.read(activeBusinessIdProvider);
  }

  void _close() {
    final route = ModalRoute.of(context);
    if (route != null && route.isCurrent) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeBusinessIdProvider, (_, next) {
      if (next != null && _business != null && next != _business) _close();
    });
    final l10n = context.l10n;
    final currency = ref.watch(currencyCodeProvider);
    final today = ref.watch(businessDateProvider);
    final draft = widget.draft;
    final settlement = settlementOf(draft);
    final declaredBill = draft.isBilled && settlement.declared;

    final header = _header(context, draft, today);
    final info = declaredBill
        ? _infoRows(l10n, draft, settlement)
        : const <Widget>[];
    final comment = draftComment(draft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        ?header,
        if (info.isNotEmpty) DetailCard(children: info),
        _items(l10n, draft, currency),
        if (declaredBill)
          DetailSection(
            title: l10n.ordersPayment,
            child: DetailCard(
              children: _paymentRows(l10n, draft, settlement, currency),
            ),
          ),
        if (comment != null) _CommentCard(comment: comment),
      ],
    );
  }

  /// "No. SD-1055 · Eric Habimana · Today 20:31" over the chips; null when
  /// there is neither. Without a tab name the number is already the title,
  /// so the line starts at the server (as on the rows).
  Widget? _header(BuildContext context, SaleDraft draft, DateTime? today) {
    final l10n = context.l10n;
    final format = UmoDateFormat.of(context, currentYear: today?.year);
    final day = draft.businessDate ?? draft.createdOn;
    final meta = [
      if (draftName(draft) != null && draft.referenceNo.isNotEmpty)
        _MetaPart(l10n.ordersTabNo(draft.referenceNo), keepTogether: true),
      if (draft.creatorName case final server?) _MetaPart(server),
      if (day != null)
        _MetaPart(
          // Until T is known, no day is called Today.
          format.dayTime(day, at: draft.createdOn, today: today ?? DateTime(0)),
          keepTogether: true,
        ),
    ];
    final chips = draftChips(draft, today);
    if (meta.isEmpty && chips.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          if (meta.isNotEmpty) _MetaLine(parts: meta),
          if (chips.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final chip in chips) orderStatusChip(l10n, chip)],
            ),
        ],
      ),
    );
  }

  List<Widget> _infoRows(
    AppLocalizations l10n,
    SaleDraft draft,
    Settlement settlement,
  ) {
    final client = draft.clientName;
    return [
      if (settlement.methods.isNotEmpty)
        KeyValueRow(
          label: l10n.ordersPaymentMode,
          value: settlement.methods.join(', '),
        ),
      if (settlement.payers.isNotEmpty)
        KeyValueRow(
          label: l10n.ordersPaidBy,
          value: settlement.payers.join(', '),
        ),
      if (draft.isCredit && client != null)
        KeyValueRow(label: l10n.ordersLoanRegisteredTo, value: client),
    ];
  }

  /// "Items (N)" over the lines, Discount and Bill. Without items only the
  /// Discount and Bill card is left.
  Widget _items(AppLocalizations l10n, SaleDraft draft, String currency) {
    final totals = [
      if (draft.discount > 0)
        SummaryLine(
          label: l10n.ordersDiscount,
          amount: formatSignedMoney(
            draft.discount,
            MoneySign.minus,
            currency: currency,
            compact: true,
          ),
          muted: true,
          amountColor: UmoColors.glyphAmber,
        ),
      SummaryLine(
        label: l10n.ordersBill,
        amount: formatMoney(draft.totalAmount, currency: currency),
        emphasis: true,
      ),
    ];
    if (draft.items.isEmpty) return DetailCard(children: totals);
    return DetailSection(
      title: l10n.ordersItemsCount(draft.items.length),
      child: DetailCard(
        children: [
          for (final item in draft.items)
            LineItemRow(
              name: item.name ?? '',
              hint: formatQuantityLine(
                item.quantity,
                item.unitPrice,
                unit: item.unit,
                currency: currency,
              ),
              amount: formatMoney(item.totalPrice, currency: currency),
            ),
          ...totals,
        ],
      ),
    );
  }

  /// Bill; Tip +; a loan payment line per claim; On credit −; PAID WITH and
  /// the parts (amount + tip) of a split bill; Handed over.
  List<Widget> _paymentRows(
    AppLocalizations l10n,
    SaleDraft draft,
    Settlement s,
    String currency,
  ) {
    String money(num amount) => formatMoney(amount, currency: currency);
    String plus(num amount) => formatSignedMoney(
      amount,
      MoneySign.plus,
      currency: currency,
      compact: true,
    );
    String? hint(String text) => text.isEmpty ? null : text;
    return [
      SummaryLine(label: l10n.ordersBill, amount: money(s.total)),
      if (s.tip > 0)
        SummaryLine(
          label: l10n.ordersTip,
          amount: plus(s.tip),
          amountColor: UmoColors.success,
        ),
      for (final claim in s.loanClaims)
        SummaryLine(
          label: switch (claim.clientName) {
            final client? => l10n.ordersLoanPaymentLine(client),
            null => l10n.ordersLoanPayment,
          },
          hint: hint(loanClaimHint(l10n, claim, currency: currency)),
          amount: plus(claim.amount),
          amountColor: UmoColors.success,
        ),
      if (s.outstanding > 0)
        SummaryLine(
          label: l10n.ordersOnCredit,
          amount: formatSignedMoney(
            s.outstanding,
            MoneySign.minus,
            currency: currency,
            compact: true,
          ),
          amountColor: UmoColors.danger,
        ),
      if (s.isSplit) ...[
        DetailSubheader(l10n.ordersPaidWith),
        for (final part in draft.payments)
          SummaryLine.part(
            label: part.accountName ?? '',
            hint: hint(
              paymentPartHint(
                l10n,
                part,
                clientName: draft.clientName,
                currency: currency,
              ),
            ),
            amount: money(part.withTip),
          ),
      ],
      SummaryLine(
        label: l10n.ordersHandedOver,
        amount: money(s.handedOver),
        emphasis: true,
      ),
    ];
  }
}

class _MetaPart {
  const _MetaPart(this.text, {this.keepTogether = false});

  final String text;

  /// "No. SD-1053" and "Today 20:40" stay on one line when they fit on one.
  final bool keepTogether;
}

/// The parts joined by " · ". The line wraps at the separators or inside the
/// server's name; a part kept together only breaks inside when it is wider
/// than the line on its own (largest text sizes), so it never splits by
/// letter.
class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.parts});

  final List<_MetaPart> parts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Text(
        [
          for (final part in parts)
            part.keepTogether
                ? _together(context, part.text, constraints.maxWidth)
                : part.text,
        ].join(' · '),
        style: UmoType.metaTabular,
      ),
    );
  }

  static String _together(BuildContext context, String text, double width) {
    final joined = text.replaceAll(' ', ' ');
    if (joined == text) return text;
    // Measured as Text draws it, Bold Text included.
    var style = DefaultTextStyle.of(context).style.merge(UmoType.metaTabular);
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: joined, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    final fits = painter.width <= width - 1;
    painter.dispose();
    return fits ? joined : text;
  }
}

/// "Comment" 13/18 600 over the text 17/24, padding 13 16; read as one node.
class _CommentCard extends StatelessWidget {
  const _CommentCard({required this.comment});

  final String comment;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: UmoCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: [
            Text(context.l10n.ordersComment, style: UmoType.sectionHeader),
            Text(comment, style: UmoType.bodyParagraph),
          ],
        ),
      ),
    );
  }
}
