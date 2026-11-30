import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_fields.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_style.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/big_input_field.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/phone_rules.dart';

/// Step 2 of 5: address, phone, email, currency and MoMo.
List<Widget> setupContactStep(
  BuildContext context, {
  required SetupState state,
  required SetupController ctrl,
  required SetupFields fields,
}) {
  final l10n = context.l10n;
  final emailOwner = state.emailOwner;
  final showEmailHelp =
      state.count > 0 && (state.cur > 0 || emailOwner != null);
  final first = state.businesses.firstOrNull;

  return [
    AuthIntro(
      title: l10n.setupContactTitle,
      subtitle: l10n.setupContactSubtitle,
    ),
    if (state.cur > 0 && first != null)
      _CopyCard(
        name: first.data.name.trim(),
        copied: state.copied,
        onTap: ctrl.copyFromFirst,
      ),
    BigInputField(
      label: l10n.setupAddressLabel,
      controller: fields.address,
      focusNode: fields.addressFocus,
      icon: Symbols.location_on_rounded,
      keyboardType: TextInputType.streetAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.fullStreetAddress],
      onChanged: (v) => ctrl.updateDraft((d) => d.copyWith(address: v)),
      onSubmitted: (_) => fields.phoneFocus.requestFocus(),
    ),
    BigInputField(
      label: l10n.setupBusinessPhoneLabel,
      controller: fields.phone,
      focusNode: fields.phoneFocus,
      icon: Symbols.call_rounded,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.telephoneNumber],
      inputFormatters: const [PhoneInputFormatter()],
      tabularFigures: true,
      onChanged: (v) => ctrl.updateDraft(
        (d) => d.copyWith(contactPhone: normalizePhoneDigits(v)),
      ),
      onSubmitted: (_) => fields.emailFocus.requestFocus(),
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        BigInputField(
          label: l10n.setupEmailLabel,
          controller: fields.email,
          focusNode: fields.emailFocus,
          icon: Symbols.mail_rounded,
          placeholder: l10n.setupEmailPlaceholder,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          enableSuggestions: false,
          hasError: emailOwner != null,
          onChanged: (v) =>
              ctrl.updateDraft((d) => d.copyWith(contactEmail: v)),
          onSubmitted: (_) => fields.momoCodeFocus.requestFocus(),
        ),
        if (showEmailHelp)
          SetupHelp(
            emailOwner == null
                ? l10n.setupEmailHelp
                : l10n.setupEmailDuplicate(emailOwner.data.name.trim()),
            error: emailOwner != null,
          ),
      ],
    ),
    _CurrencyBlock(state: state, ctrl: ctrl),
    Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        container: true,
        label: l10n.setupMomoTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ExcludeSemantics(
                child: Text(
                  l10n.setupMomoTitle,
                  style: setupText(17, 22, weight: FontWeight.w600),
                ),
              ),
            ),
            SetupGroupedFields(
              fields: [
                SetupGroupedField(
                  label: l10n.setupMomoCodeLabel,
                  controller: fields.momoCode,
                  focusNode: fields.momoCodeFocus,
                  placeholder: l10n.setupMomoCodePlaceholder,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(8),
                  ],
                  tabularFigures: true,
                  onChanged: (v) =>
                      ctrl.updateDraft((d) => d.copyWith(momoCode: v)),
                  onSubmitted: (_) => fields.momoNameFocus.requestFocus(),
                ),
                SetupGroupedField(
                  label: l10n.setupMomoNameLabel,
                  controller: fields.momoName,
                  focusNode: fields.momoNameFocus,
                  placeholder: l10n.setupMomoNamePlaceholder,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (v) =>
                      ctrl.updateDraft((d) => d.copyWith(momoName: v)),
                ),
              ],
            ),
            SetupHelp(l10n.setupMomoHelp),
          ],
        ),
      ),
    ),
  ];
}

class _CopyCard extends StatelessWidget {
  const _CopyCard({
    required this.name,
    required this.copied,
    required this.onTap,
  });

  final String name;
  final bool copied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = copied
        ? l10n.setupCopiedFrom(name)
        : l10n.setupCopyFrom(name);
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      semanticLabel: title,
      child: SetupCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            Icon(
              copied
                  ? Symbols.check_circle_rounded
                  : Symbols.content_copy_rounded,
              fill: copied ? 1 : 0,
              size: 24,
              color: copied ? AuthColors.ruleMet : AuthColors.link,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      title,
                      style: setupText(
                        15,
                        20,
                        weight: FontWeight.w600,
                        color: copied ? AuthColors.text : AuthColors.link,
                      ),
                    ),
                  ),
                  Text(
                    copied ? l10n.setupCopiedBody : l10n.setupCopyFromBody,
                    style: AuthType.help,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// RWF, USD and More; a currency picked from the sheet shows as its own chip.
class _CurrencyBlock extends StatelessWidget {
  const _CurrencyBlock({required this.state, required this.ctrl});

  final SetupState state;
  final SetupController ctrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currencies = state.currencies;
    final selectedId = state.draft.data.currencyId;
    final selected = state.currencyById(selectedId);
    CurrencyOption? byCode(String code) =>
        currencies?.where((c) => c.code.toUpperCase() == code).firstOrNull;

    final quick = [
      for (final code in const ['RWF', 'USD']) (code, byCode(code)),
      if (selected != null &&
          !const ['RWF', 'USD'].contains(selected.code.toUpperCase()))
        (selected.code, selected),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            header: true,
            child: Text(
              l10n.setupCurrencyLabel,
              style: setupText(15, 20, weight: FontWeight.w600),
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (code, option) in quick)
              _Chip(
                label: code,
                selected: option != null && option.id == selectedId,
                onTap: option == null
                    ? (state.currenciesFailed ? ctrl.retryCurrencies : null)
                    : () => ctrl.selectCurrency(option.id),
              ),
            _Chip(
              label: l10n.setupCurrencyMore,
              selected: false,
              radio: false,
              onTap: currencies == null
                  ? (state.currenciesFailed ? ctrl.retryCurrencies : null)
                  : () => _openCurrencySheet(
                      context,
                      ctrl,
                      currencies,
                      selectedId,
                    ),
            ),
          ],
        ),
        if (state.currenciesFailed)
          Row(
            children: [
              Expanded(child: SetupHelp(l10n.setupCurrencyFailed, error: true)),
              AuthTextButton(
                label: l10n.tryAgain,
                onPressed: ctrl.retryCurrencies,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.radio = true,
  });

  final String label;
  final bool selected;
  final bool radio;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: radio,
      checked: radio ? selected : null,
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        haptic: UmoHaptic.selection,
        button: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: UmoMotion.select,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? AuthColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40),
                child: Center(
                  widthFactor: 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      label,
                      style: setupText(
                        15,
                        20,
                        weight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? Colors.white : AuthColors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _openCurrencySheet(
  BuildContext context,
  SetupController ctrl,
  List<CurrencyOption> currencies,
  String selectedId,
) async {
  FocusScope.of(context).unfocus();
  final id = await showAuthSheet<String>(
    context,
    builder: (context) =>
        _CurrencySheet(currencies: currencies, selectedId: selectedId),
  );
  if (id != null) ctrl.selectCurrency(id);
}

class _CurrencySheet extends StatelessWidget {
  const _CurrencySheet({required this.currencies, required this.selectedId});

  final List<CurrencyOption> currencies;
  final String selectedId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final bottom = math.max(media.padding.bottom, 34.0);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l10n.setupCurrencySheetTitle,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: media.size.height - 64),
        padding: EdgeInsets.fromLTRB(16, 24, 16, bottom),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.setupCurrencySheetTitle,
                  style: AuthType.sheetTitle,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 4,
                  children: [
                    for (final c in currencies)
                      _CurrencyRow(
                        currency: c,
                        selected: c.id == selectedId,
                        onTap: () => Navigator.of(context).pop(c.id),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.currency,
    required this.selected,
    required this.onTap,
  });

  final CurrencyOption currency;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = currency.name.trim();
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: name.isEmpty ? currency.code : '${currency.code}, $name',
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        scale: 1,
        haptic: UmoHaptic.selection,
        button: false,
        color: selected ? AuthColors.selectedRow : Colors.transparent,
        pressedColor: SetupColors.pressed,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              spacing: 12,
              children: [
                SizedBox(
                  width: 48,
                  child: Text(
                    currency.code,
                    style: setupText(17, 22, weight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: Text(
                    name,
                    style: setupText(15, 20, color: AuthColors.textSecondary),
                  ),
                ),
                if (selected)
                  const Icon(
                    Symbols.check_rounded,
                    size: 22,
                    color: AuthColors.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
