import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/number_input.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/money_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_form_controller.dart';
import 'package:umo_bars_portal/features/staff/plans/form/plan_row_card.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// The Details part (PlanForm board lines 32-51), 18 pt between groups.
class PlanDetailsPart extends StatelessWidget {
  const PlanDetailsPart({
    super.key,
    required this.form,
    required this.errors,
    required this.problems,
  });

  final PlanFormController form;
  final FormErrors<Object> errors;
  final Map<Object, String> problems;

  bool _failed(PlanField f) => errors.tried && problems.containsKey(f);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = form.source!;
    final code = form.currencyCode;
    final decimals = form.decimals;
    final large = umoLargeText(context);

    Widget group(PlanField field, Widget child) => KeyedSubtree(
      key: errors.fieldKey(field),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [child, ?errors.shown(field, problems[field])],
      ),
    );

    Widget chips(
      String title,
      String semanticTitle,
      List<StaffLookup> items,
      String? value,
      ValueChanged<String> onChanged, {
      PlanField? field,
      String Function(StaffLookup item)? label,
      String Function(StaffLookup item)? semanticLabel,
      VoidCallback? onCleared,
    }) {
      final byId = {for (final i in items) i.id: i};
      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(title, style: UmoType.sectionHeader),
            ),
          ),
          ChipScroller<String>(
            semanticLabel: semanticTitle,
            value: value,
            options: [
              for (final i in items)
                (
                  value: i.id,
                  label: label?.call(i) ?? enumLabel(i.name),
                  icon: null,
                ),
            ],
            semanticLabelOf: semanticLabel == null
                ? null
                : (o, _) => semanticLabel(byId[o.value]!),
            onChanged: onChanged,
            onCleared: onCleared,
          ),
          if (field != null) ?errors.shown(field, problems[field]),
        ],
      );
      return field == null
          ? body
          : KeyedSubtree(key: errors.fieldKey(field), child: body);
    }

    BigInputField numberField(
      String label,
      TextEditingController controller,
      FocusNode focus, {
      String? suffix,
    }) => BigInputField(
      style: FieldStyle.solid,
      label: label,
      controller: controller,
      focusNode: focus,
      keyboardType: TextInputType.number,
      inputFormatters: digitsOnlyFormatters(),
      textInputAction: TextInputAction.next,
      tabularFigures: true,
      suffix: suffix,
    );

    final users = numberField(
      l10n.staffPlanMaxUsersOptional,
      form.users,
      form.usersFocus,
    );
    final storage = numberField(
      l10n.staffPlanMaxStorageOptional,
      form.storage,
      form.storageFocus,
      suffix: l10n.staffPlanGbSuffix,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        group(
          PlanField.name,
          BigInputField(
            style: FieldStyle.solid,
            label: l10n.staffPlanName,
            controller: form.name,
            focusNode: form.nameFocus,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            maxLength: 255,
            hasError: _failed(PlanField.name),
          ),
        ),
        chips(
          l10n.staffPlanType,
          l10n.staffPlanType,
          source.types,
          form.typeId,
          form.pickType,
          field: PlanField.type,
        ),
        chips(
          l10n.staffPlanBillingCycle,
          l10n.staffPlanBillingCycle,
          source.cycles,
          form.cycleId,
          form.pickCycle,
          field: PlanField.cycle,
        ),
        chips(
          l10n.staffPlanCurrency,
          l10n.staffPlanCurrency,
          source.currencies,
          form.currencyId,
          form.pickCurrency,
          field: PlanField.currency,
          label: (c) => c.code ?? c.name,
          semanticLabel: (c) => c.code == null || c.code == c.name
              ? c.name
              : l10n.staffPlanCurrencyA11y(c.code!, c.name),
        ),
        group(
          PlanField.base,
          MoneyField(
            label: l10n.staffPlanBasePrice,
            controller: form.base,
            focusNode: form.baseFocus,
            currency: code,
            decimals: decimals,
            placeholder: l10n.staffPlanAmountPlaceholder,
            semanticLabel: l10n.staffPlanBasePriceIn(code),
            textInputAction: TextInputAction.next,
            hasError: _failed(PlanField.base),
          ),
        ),
        MoneyField(
          label: l10n.staffPlanSetupFeeOptional,
          controller: form.setup,
          focusNode: form.setupFocus,
          currency: code,
          decimals: decimals,
          placeholder: l10n.staffPlanAmountPlaceholder,
          semanticLabel: l10n.staffPlanSetupFeeIn(code),
          textInputAction: TextInputAction.next,
        ),
        numberField(
          l10n.staffPlanTrialOptional,
          form.trial,
          form.trialFocus,
          suffix: l10n.staffPlanDaysSuffix,
        ),
        // Two columns; one at the accessibility sizes so the floating
        // labels never clip.
        if (large)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [users, storage],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(child: users),
              Expanded(child: storage),
            ],
          ),
        chips(
          l10n.staffPlanStatusOptional,
          l10n.staffPlanFormStatusA11y,
          source.statuses,
          form.statusId,
          form.pickStatus,
          onCleared: () => form.pickStatus(null),
        ),
        numberField(l10n.staffPlanOrdering, form.ordering, form.orderingFocus),
        UmoCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: PlanSwitchLine(
            label: l10n.staffPlanPublicPlan,
            value: form.isPublic,
            onChanged: form.setPublic,
            minHeight: 52,
          ),
        ),
        group(
          PlanField.description,
          UmoTextArea(
            label: l10n.staffPlanDescription,
            placeholder: l10n.staffPlanDescriptionPlaceholder,
            controller: form.description,
            focusNode: form.descriptionFocus,
            hasError: _failed(PlanField.description),
          ),
        ),
        UmoTextArea(
          label: l10n.staffPlanTermsOptional,
          semanticLabel: l10n.staffPlanTerms,
          placeholder: l10n.staffPlanTermsPlaceholder,
          controller: form.terms,
          focusNode: form.termsFocus,
        ),
      ],
    );
  }
}

/// The Details part while the lookups (and the plan) load: the name
/// field, three chip rows (three 96 pt pills each) and two more fields.
class PlanDetailsSkeleton extends StatelessWidget {
  const PlanDetailsSkeleton({super.key, required this.label});

  /// "Loading the plan form".
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      container: true,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            Skeleton(height: 56, radius: 16),
            _PillRow(),
            _PillRow(),
            _PillRow(),
            Skeleton(height: 56, radius: 16),
            Skeleton(height: 56, radius: 16),
          ],
        ),
      ),
    );
  }
}

class _PillRow extends StatelessWidget {
  const _PillRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: OptionChipPlaceholders(widths: [96, 96, 96]),
    );
  }
}
