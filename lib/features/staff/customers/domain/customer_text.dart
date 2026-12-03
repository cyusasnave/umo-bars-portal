import 'package:intl/intl.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';

final _whole = NumberFormat('#,##0', 'en');
final _cents = NumberFormat('#,##0.00', 'en');

/// Money in full in the record's own currency: 'RWF 30,000', 'USD 1,200.50'
/// (cents only when there are some). Without a code, the amount alone.
String customerMoney(num amount, String? currency) {
  final value = amount.abs();
  final whole = value == value.truncate();
  final figure = whole ? _whole.format(value) : _cents.format(value);
  final code = currency?.trim() ?? '';
  final text = code.isEmpty ? figure : '$code $figure';
  return amount < 0 ? '−$text' : text;
}

/// 'Mobile money', 'Card', 'Bank transfer', else the API's type name.
String methodKindLabel(AppLocalizations l10n, CustomerPaymentMethod method) =>
    switch (method.kind) {
      PaymentMethodKind.mobileMoney => l10n.staffMethodMobileMoney,
      PaymentMethodKind.card => l10n.staffMethodCard,
      PaymentMethodKind.bankTransfer => l10n.staffMethodBankTransfer,
      PaymentMethodKind.other => method.typeName,
    };

/// 'Mobile money · MTN', 'Bank transfer · BK'.
String methodTitle(AppLocalizations l10n, CustomerPaymentMethod method) => [
  methodKindLabel(l10n, method),
  ?method.provider,
].where((t) => t.isNotEmpty).join(' · ');

/// '078•••0120', '•••• 4242 · expires 08/2028'; null with nothing to show.
/// Never the raw numbers.
String? methodDetail(AppLocalizations l10n, CustomerPaymentMethod method) {
  final expiry = method.expiry;
  final parts = [
    ?method.maskedNumber,
    if (expiry != null) l10n.staffMethodExpires(expiry),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}
