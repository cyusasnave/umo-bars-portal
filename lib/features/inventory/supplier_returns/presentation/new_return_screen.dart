import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/utils/money.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/info_card.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/application/new_return_controller.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/application/return_window.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/data/return_models.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/presentation/return_items.dart';

enum _Field { items, payment }

/// New return, full screen over the tab bar (CREATE): find the purchase by
/// number (or open with `?voucherNo=` from a purchase, looked up at once),
/// then tick what goes back, pick where the refund goes when the portal
/// would ask, add notes and submit. A window that ended shows only the
/// "Ineligible for return" card. Success closes back to the opener with the
/// toast and refreshes the lists and Home's bell.
class NewReturnScreen extends ConsumerStatefulWidget {
  const NewReturnScreen({super.key, this.voucherNo});

  /// `?voucherNo=` from a purchase's "Return to supplier".
  final String? voucherNo;

  @override
  ConsumerState<NewReturnScreen> createState() => _NewReturnScreenState();
}

class _NewReturnScreenState extends ConsumerState<NewReturnScreen> {
  late final TextEditingController _no = TextEditingController(
    text: widget.voucherNo?.trim().toUpperCase() ?? '',
  );
  final _noFocus = FocusNode();
  final _notes = TextEditingController();
  final _errors = FormErrors<_Field>(_Field.values);

  /// "Enter a purchase number." after Search with an empty field.
  bool _emptyNumber = false;

  /// The payment chips keep loading once their section first showed.
  bool _paymentShown = false;

  @override
  void initState() {
    super.initState();
    if (_no.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_lookup());
      });
    }
  }

  @override
  void dispose() {
    _no.dispose();
    _noFocus.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final no = _no.text.trim();
    if (no.isEmpty) {
      unawaited(UmoHaptic.error.play());
      setState(() => _emptyNumber = true);
      return;
    }
    setState(() {
      _emptyNumber = false;
      _errors.tried = false;
      _paymentShown = false;
    });
    _noFocus.unfocus();
    await ref.read(newReturnControllerProvider.notifier).lookup(no);
  }

  Future<void> _submit() async {
    final state = ref.read(newReturnControllerProvider);
    if (state.saving) return;
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    setState(() => _errors.tried = true);
    final errors = _validate(l10n, state);
    if (errors.isNotEmpty) return _errors.fail(context, errors);

    final controller = ref.read(newReturnControllerProvider.notifier);
    final toast = _toastFor(l10n, state);
    final navigator = Navigator.of(context);
    final overlay = context;
    final saved = await controller.submit(notes: _notes.text);
    if (!saved) {
      if (mounted) unawaited(UmoHaptic.error.play());
      return;
    }
    if (overlay.mounted) showUmoToast(overlay, toast);
    if (mounted && navigator.canPop()) navigator.pop();
  }

  Map<_Field, String> _validate(AppLocalizations l10n, NewReturnState state) =>
      {
        if (state.selected.isEmpty) _Field.items: l10n.returnSelectItem,
        if (state.needsPayment && state.paymentMethodId == null)
          _Field.payment: l10n.returnSelectPayment,
      };

  /// "Supplier return submitted. Stock went down by 3 pc."
  String _toastFor(AppLocalizations l10n, NewReturnState state) {
    final purchase = state.purchase!;
    var total = 0;
    final units = <String>{};
    for (final item in purchase.items) {
      final q = state.selected[item.id];
      if (q == null) continue;
      total += q;
      units.add(item.unit ?? 'pc');
    }
    final unit = units.length == 1 ? units.first : null;
    return l10n.returnSubmittedToast(returnQuantityText(total, unit));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(newReturnControllerProvider);
    // Loads the window with the lookup, so an ended window's card has its
    // full sentence when it first shows.
    ref.listen(returnWindowProvider, (_, _) {});
    final purchase = state.purchase;
    final currency = ref.watch(currencyCodeProvider);
    final dirty = state.selected.isNotEmpty || _notes.text.trim().isNotEmpty;
    final liveErrors = _validate(l10n, state);
    if (state.needsPayment) _paymentShown = true;

    final children = <Widget>[
      _findSection(state),
      if (state.lookingUp)
        const _PurchaseSkeleton()
      else if (purchase == null)
        const _FindHint()
      else
        ..._purchaseBlocks(state, purchase, currency, liveErrors),
    ];

    return FullScreenFormScaffold(
      title: l10n.returnNewTitle,
      // Only a purchase's "Return to supplier" opens it with a number.
      backLabel: widget.voucherNo == null
          ? l10n.backTo(l10n.returnsTitle)
          : l10n.close,
      spacing: 20,
      dirty: dirty,
      saving: state.saving,
      bottomBar: state.canReturn && !state.lookingUp
          ? _SubmitButton(
              state: state,
              currency: currency,
              onPressed: () => unawaited(_submit()),
            )
          : null,
      children: children,
    );
  }

  Widget _findSection(NewReturnState state) {
    final l10n = context.l10n;
    final problem = state.problem;
    final message = _emptyNumber
        ? l10n.returnEnterNumber
        : switch (problem) {
            null => null,
            LookupNotFound() => l10n.returnNotFound,
            LookupNotAPurchase(:final no) => l10n.returnNotAPurchase(no),
            LookupOffline() => l10n.returnLookupOffline,
            LookupFailed(:final message) => message ?? l10n.returnLookupFailed,
          };
    return Semantics(
      container: true,
      label: l10n.returnFindReceipt,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormSectionHeader(title: l10n.returnFindReceipt),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Expanded(
                child: BigInputField(
                  style: FieldStyle.solid,
                  label: l10n.returnPurchaseNumber,
                  placeholder: l10n.returnPurchasePlaceholder,
                  controller: _no,
                  focusNode: _noFocus,
                  hasError: message != null,
                  tabularFigures: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.search,
                  inputFormatters: [_UpperCase()],
                  enabled: !state.saving,
                  onChanged: (_) {
                    if (_emptyNumber) setState(() => _emptyNumber = false);
                  },
                  onSubmitted: (_) => unawaited(_lookup()),
                ),
              ),
              _SearchButton(
                label: l10n.returnSearch,
                busy: state.lookingUp,
                busyLabel: l10n.returnLookupA11y,
                onTap: state.saving ? null : () => unawaited(_lookup()),
              ),
            ],
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: InlineError(message),
            ),
        ],
      ),
    );
  }

  List<Widget> _purchaseBlocks(
    NewReturnState state,
    ReturnLookup purchase,
    String currency,
    Map<_Field, String> errors,
  ) {
    final l10n = context.l10n;
    final year = ref.watch(businessDateProvider)?.year ?? DateTime.now().year;
    final f = UmoDateFormat(l10n, currentYear: year);
    final submitProblem = state.submitProblem;
    final problemText = switch (submitProblem) {
      null => null,
      SubmitOffline() => l10n.formOfflineNotSaved,
      SubmitUnknown() => l10n.formUnknownOutcome,
      SubmitRefused(:final message) => message ?? l10n.formCouldntSave,
    };

    final card = DetailCard(
      children: [
        KeyValueRow(
          dense: true,
          label: l10n.returnPurchaseNo,
          value: purchase.no,
        ),
        KeyValueRow(
          dense: true,
          label: l10n.returnPurchaseDate,
          value: purchase.date == null ? l10n.valueNone : f.day(purchase.date!),
        ),
        KeyValueRow(
          dense: true,
          label: l10n.returnSupplier,
          value: purchase.partyName ?? l10n.valueNone,
        ),
        KeyValueRow(
          dense: true,
          label: l10n.returnTotalAmount,
          value: formatMoney(purchase.amount, currency: currency),
        ),
      ],
    );

    if (purchase.returnWindowExpired) {
      final days = ref.watch(returnWindowProvider).value;
      final date = purchase.date;
      return [
        _Arrive(key: ValueKey(('card', purchase.id)), child: card),
        _Arrive(
          key: ValueKey(('expired', purchase.id)),
          child: Semantics(
            container: true,
            child: InfoCard.tile(
              icon: Symbols.event_busy_rounded,
              title: l10n.returnIneligible,
              body: days == null || date == null
                  ? l10n.returnWindowEndedUnknown
                  : l10n.returnWindowEnded(days, f.day(addDays(date, days))),
              tileColor: UmoColors.dangerSubtle,
              tileIconColor: UmoColors.danger,
            ),
          ),
        ),
      ];
    }

    if (purchase.everythingReturned || purchase.items.isEmpty) {
      return [
        _Arrive(key: ValueKey(('card', purchase.id)), child: card),
        _Arrive(
          key: ValueKey(('done', purchase.id)),
          child: InfoCard(
            icon: Symbols.assignment_return_rounded,
            iconColor: UmoColors.textTertiary,
            text: l10n.returnAllReturned,
          ),
        ),
      ];
    }

    return [
      _Arrive(key: ValueKey(('card', purchase.id)), child: card),
      if (problemText != null)
        InfoCard(
          key: ValueKey(problemText),
          icon: Symbols.error_rounded,
          tone: InfoCardTone.error,
          text: problemText,
        ),
      _Arrive(
        key: ValueKey(('items', purchase.id)),
        child: KeyedSubtree(
          key: _errors.fieldKey(_Field.items),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.returnProductsPurchased,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                FormSectionHeader(
                  title: l10n.returnProductsPurchased,
                  subtitle: l10n.returnSelectToReturn,
                ),
                for (final item in purchase.items)
                  ReturnItemCard(
                    key: ValueKey(item.id),
                    item: item,
                    quantity: state.selected[item.id],
                    currency: currency,
                    onToggle: (on) => ref
                        .read(newReturnControllerProvider.notifier)
                        .toggle(item, on),
                    onQuantity: (q) => ref
                        .read(newReturnControllerProvider.notifier)
                        .setQuantity(item, q),
                  ),
                ?_errors.shown(_Field.items, errors[_Field.items]),
              ],
            ),
          ),
        ),
      ),
      FormReveal(
        visible: state.needsPayment,
        child: KeyedSubtree(
          key: _errors.fieldKey(_Field.payment),
          child: _PaymentSection(
            selectedId: state.paymentMethodId,
            watching: _paymentShown,
            onPick: (id) =>
                ref.read(newReturnControllerProvider.notifier).pickPayment(id),
            error: _errors.shown(_Field.payment, errors[_Field.payment]),
          ),
        ),
      ),
      _Arrive(
        key: ValueKey(('notes', purchase.id)),
        child: UmoTextArea(
          label: l10n.returnNotesOptional,
          semanticLabel: l10n.returnDetailNotes,
          placeholder: l10n.returnNotesPlaceholder,
          controller: _notes,
          enabled: !state.saving,
          maxLength: 255,
          onChanged: (_) => setState(() {}),
        ),
      ),
    ];
  }
}

/// Uppercases the purchase number as it is typed ("puv-43" → "PUV-43").
class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}

/// The board's secondary "Search": 56 pt, padding 0 18, white with a 1 pt
/// #E4E4E7 ring, radius 16, 17 600 #1D4ED8; the ring spinner while the
/// lookup runs.
class _SearchButton extends StatelessWidget {
  const _SearchButton({
    required this.label,
    required this.busy,
    required this.busyLabel,
    required this.onTap,
  });

  final String label;
  final bool busy;
  final String busyLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(UmoRadius.button);
    final text = Text(
      label,
      style: UmoType.button.copyWith(color: UmoColors.primaryPressed),
    );
    return Pressable(
      onTap: busy ? null : onTap,
      color: UmoColors.surface,
      pressedColor: UmoColors.surfacePressed,
      borderRadius: radius,
      haptic: UmoHaptic.light,
      semanticLabel: busy ? busyLabel : label,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56, minWidth: 48),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: UmoColors.hairline),
        ),
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Visibility.maintain(visible: !busy, child: text),
            if (busy) const UmoSpinner(size: 20),
          ],
        ),
      ),
    );
  }
}

/// Before a purchase is found: receipt_long 40 #A1A1AA over the hint,
/// centred in a card padded 24.
class _FindHint extends StatelessWidget {
  const _FindHint();

  @override
  Widget build(BuildContext context) {
    return UmoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 8,
        children: [
          const ExcludeSemantics(
            child: Icon(
              Symbols.receipt_long_rounded,
              size: 40,
              color: UmoColors.chevron,
            ),
          ),
          Text(
            context.l10n.returnEmptyHint,
            textAlign: TextAlign.center,
            style: UmoType.meta.copyWith(height: 21 / 15),
          ),
        ],
      ),
    );
  }
}

/// The purchase card's place while the lookup runs.
class _PurchaseSkeleton extends StatelessWidget {
  const _PurchaseSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.returnLookupA11y,
      child: UmoCard(
        child: Column(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: UmoColors.hairline,
                ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Skeleton(width: 110, height: 16),
                    Skeleton(width: 90, height: 16),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Payment mode · Where the supplier’s refund goes.": the accounts as
/// page chips (a radio group), placeholders while they load, Try again when
/// they fail.
class _PaymentSection extends ConsumerWidget {
  const _PaymentSection({
    required this.selectedId,
    required this.watching,
    required this.onPick,
    required this.error,
  });

  final String? selectedId;
  final bool watching;
  final ValueChanged<String> onPick;
  final Widget? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    Widget body;
    if (!watching) {
      body = const OptionChipPlaceholders();
    } else {
      final accounts = ref.watch(ledgerAccountsProvider);
      if (accounts.hasValue) {
        body = Semantics(
          container: true,
          explicitChildNodes: true,
          role: SemanticsRole.radioGroup,
          label: l10n.returnPaymentMode,
          child: OptionChipWrap(
            children: [
              for (final account in accounts.requireValue)
                if (account.id.isNotEmpty)
                  OptionChip(
                    tone: OptionChipTone.page,
                    label: account.name,
                    selected: account.id == selectedId,
                    onTap: () => onPick(account.id),
                  ),
            ],
          ),
        );
      } else if (accounts.hasError && !accounts.isLoading) {
        body = InlineRetry(
          message: l10n.filterOptionsLoadFailed,
          retryLabel: l10n.tryAgain,
          onRetry: () => ref.invalidate(ledgerAccountsProvider),
        );
      } else {
        body = Semantics(
          label: l10n.listLoadingA11y,
          child: const OptionChipPlaceholders(),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        FormSectionHeader(
          title: l10n.returnPaymentMode,
          subtitle: l10n.returnPaymentHelp,
        ),
        body,
        ?error,
      ],
    );
  }
}

/// The CTA: "Return RWF 24,000 to Kigali Spirits Ltd" with the full name,
/// "Return RWF 24,000" when that can't fit on one line (names are never
/// cut), "Submit supplier return" while nothing is ticked.
class _SubmitButton extends StatelessWidget {
  const _SubmitButton({
    required this.state,
    required this.currency,
    required this.onPressed,
  });

  final NewReturnState state;
  final String currency;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = state.value;
    final supplier = state.purchase?.partyName;
    return LayoutBuilder(
      builder: (context, constraints) {
        String label;
        if (value <= 0) {
          label = l10n.returnSubmit;
        } else {
          final amount = formatMoney(value, currency: currency);
          final full = supplier == null
              ? null
              : l10n.returnCtaTo(amount, supplier);
          label = full != null && _fits(context, full, constraints.maxWidth)
              ? full
              : l10n.returnCtaAmount(amount);
        }
        return UmoButton(
          label: label,
          loading: state.saving,
          onPressed: onPressed,
        );
      },
    );
  }

  /// One line inside the button's 16 pt side padding.
  static bool _fits(BuildContext context, String text, double width) {
    if (!width.isFinite) return true;
    final painter = TextPainter(
      text: TextSpan(text: text, style: UmoType.button),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout(maxWidth: width - 32);
    final fits = !painter.didExceedMaxLines;
    painter.dispose();
    return fits;
  }
}

/// Found content fades in over 200 ms rising 6 pt; at once under Reduce
/// Motion.
class _Arrive extends StatelessWidget {
  const _Arrive({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (UmoMotion.reduced(context)) return child;
    return FadeInRise(child: child);
  }
}
