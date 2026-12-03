import 'dart:async' hide TimeoutException;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/hour_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/keyboard_bar.dart';
import 'package:umo_bars_portal/core/widgets/fields/picker_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/business/application/business_form_controller.dart';
import 'package:umo_bars_portal/features/admin/business/application/business_profile.dart';
import 'package:umo_bars_portal/features/admin/business/data/business_requests.dart';
import 'package:umo_bars_portal/features/admin/business/presentation/business_logo.dart';
import 'package:umo_bars_portal/features/admin/business/presentation/logo_source_sheet.dart';

/// Update business profile (Canvas 7 BusinessForm, BizErrors, BizDayEnd),
/// full screen over the tab bar, pushed by the profile's pencil and the
/// hub's Edit business; it closes back to whichever opened it. It starts
/// from the business the profile shows, or reads GET /active itself when
/// opened from the hub.
///
/// Save checks the fields, uploads a newly picked logo (a failed upload
/// saves nothing), then PUTs the whole record once. On a 2xx it toasts
/// "Business info updated successfully." over the opener, refreshes the
/// profile, the business day and the session's business, and closes. A
/// failure keeps everything typed and the uploaded logo URL. A business
/// switch closes it unsaved.
class BusinessFormScreen extends ConsumerStatefulWidget {
  const BusinessFormScreen({super.key});

  @override
  ConsumerState<BusinessFormScreen> createState() => _BusinessFormScreenState();
}

class _BusinessFormScreenState extends ConsumerState<BusinessFormScreen> {
  final _form = BusinessFormController();
  final _errors = FormErrors<BizField>(BizField.values);

  bool _saving = false;
  bool _uploading = false;

  /// Saved: it only closes.
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _form.addListener(_changed);
    ref.listenManual<AsyncValue<Business?>>(businessProfileProvider, (_, next) {
      final business = next.value;
      // Never seeds from a previous business that a failed reload kept.
      if (_form.seed == null &&
          business != null &&
          !next.isReloading &&
          (!next.hasError ||
              business.id == ref.read(activeBusinessIdProvider))) {
        _form.prefill(business);
      }
    }, fireImmediately: true);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _form
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  // ---- Pickers ----

  Future<void> _pickLogo() async {
    FocusScope.of(context).unfocus();
    final source = await showLogoSourceSheet(context);
    if (source == null || !mounted) return;
    await umoSheetsClosed();
    if (!mounted) return;
    final logo = await pickLogoImage(context, source);
    if (logo != null && mounted) _form.pickLogo(logo);
  }

  Future<void> _pickCutoff() async {
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final time = await showHourPickerSheet(
      context,
      current: _form.cutoff,
      keep: _form.initialCutoff,
      title: l10n.admBizDayEndsAt,
      wheelLabel: l10n.admBizHourA11y,
      cta: l10n.admBizUseHour,
    );
    if (time != null && mounted) _form.setCutoff(time);
  }

  // ---- Saving ----

  Future<void> _save() async {
    if (_saving || _done) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final problems = _form.errors(l10n);
    setState(() => _errors.tried = true);
    if (problems.isNotEmpty) return _errors.fail(context, problems);

    final seed = _form.seed!;
    final container = ProviderScope.containerOf(context, listen: false);
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final repository = container.read(businessRepositoryProvider);
    setState(() => _saving = true);

    final picked = _form.picked;
    if (picked != null && _form.uploadedLogo == null) {
      setState(() => _uploading = true);
      try {
        _form.uploadedLogo = await repository.uploadLogo(
          picked.file,
          name: picked.name,
        );
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _uploading = false;
        });
        unawaited(UmoHaptic.error.play());
        showUmoToast(context, l10n.admLogoUploadFailed, error: true);
        return;
      }
      // Closed meanwhile (a business switch): nothing is saved.
      if (!mounted) return;
      setState(() => _uploading = false);
    }

    try {
      await repository.update(seed.id, _form.body());
    } catch (error) {
      if (!mounted) {
        if (rootNavigator.mounted) {
          showUmoToast(
            rootNavigator.context,
            _failure(l10n, error),
            error: true,
          );
        }
        return;
      }
      setState(() => _saving = false);
      unawaited(UmoHaptic.error.play());
      showUmoToast(context, _failure(l10n, error), error: true);
      return;
    }

    businessProfileSaved(container);
    if (!mounted) {
      if (rootNavigator.mounted) {
        showUmoToast(rootNavigator.context, l10n.admBizSaved);
      }
      return;
    }
    setState(() {
      _saving = false;
      _done = true;
    });
    showUmoToast(context, l10n.admBizSaved);
    context.pop(true);
  }

  /// A TIN or email another business uses comes back as a 500 with SQL
  /// text: never shown. Other refusals show the server's message.
  String _failure(AppLocalizations l10n, Object error) {
    final message = error is ApiException ? error.message?.trim() : null;
    final lower = message?.toLowerCase() ?? '';
    if (lower.contains('duplicate key') ||
        lower.contains('unique constraint')) {
      return l10n.admBizDuplicate;
    }
    if (error is TimeoutException) return l10n.admBizSaveFailed;
    if (isOfflineError(error)) return l10n.formOfflineNotSaved;
    if (error is ServerException ||
        error is NetworkException ||
        message == null ||
        message.isEmpty) {
      return l10n.admBizSaveFailed;
    }
    return message;
  }

  // ---- Building ----

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final seed = _form.seed;
    final List<Widget> children;
    if (seed == null) {
      children = [_placeholder(l10n)];
    } else {
      children = [
        BusinessLogoButton(
          name: seed.name,
          url: seed.logo,
          bytes: _form.picked?.bytes,
          semanticLabel: l10n.admBizLogoA11y,
          uploading: _uploading,
          onTap: _saving ? null : _pickLogo,
        ),
        ..._fields(l10n),
        _currencySection(l10n, seed),
        PickerField(
          icon: Symbols.schedule_rounded,
          label: l10n.admBizDayEndsAt,
          value: _form.cutoff,
          semanticLabel: l10n.admBizDayEndA11y(_form.cutoff),
          onTap: _saving ? null : _pickCutoff,
        ),
        _creditSection(l10n, seed),
      ];
    }

    return FullScreenFormScaffold(
      title: l10n.admBizFormTitle,
      backLabel: l10n.admBizCancelA11y,
      spacing: 18,
      dirty: !_done && _form.dirty,
      saving: _saving,
      keyboardBars: seed == null
          ? const {}
          : {
              for (final f in const [
                BizField.tin,
                BizField.phone,
                BizField.momoCode,
              ])
                _form.focus[f]!: _bar(f),
            },
      bottomBar: seed == null
          ? null
          : UmoButton(
              label: l10n.admBizSave,
              loading: _saving,
              onPressed: _save,
            ),
      children: children,
    );
  }

  KeyboardBar _bar(BizField f) {
    final i = BizField.values.indexOf(f);
    final fields = BizField.values;
    return KeyboardBar(
      onPrevious: i > 0 ? _form.focus[fields[i - 1]]!.requestFocus : null,
      onNext: i + 1 < fields.length
          ? _form.focus[fields[i + 1]]!.requestFocus
          : null,
    );
  }

  void _next(BizField f) {
    final i = BizField.values.indexOf(f);
    if (i + 1 < BizField.values.length) {
      _form.focus[BizField.values[i + 1]]!.requestFocus();
    } else {
      _form.focus[f]!.unfocus();
    }
  }

  List<Widget> _fields(AppLocalizations l10n) {
    final problems = _form.errors(l10n);

    Widget field(
      BizField f, {
      required String label,
      required String placeholder,
      required TextInputType keyboardType,
      TextCapitalization capitalization = TextCapitalization.none,
      Iterable<String>? autofillHints,
      bool plain = false,
      bool tabular = false,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          KeyedSubtree(
            key: _errors.fieldKey(f),
            child: BigInputField(
              style: FieldStyle.solid,
              label: label,
              placeholder: placeholder,
              controller: _form.text[f],
              focusNode: _form.focus[f],
              keyboardType: keyboardType,
              textCapitalization: capitalization,
              textInputAction: f == BizField.momoName
                  ? TextInputAction.done
                  : TextInputAction.next,
              autofillHints: autofillHints,
              autocorrect: !plain,
              enableSuggestions: !plain,
              tabularFigures: tabular,
              hasError: _errors.tried && problems[f] != null,
              onSubmitted: (_) => _next(f),
            ),
          ),
          ?_errors.shown(f, problems[f]),
        ],
      );
    }

    return [
      field(
        BizField.name,
        label: l10n.admBizFormName,
        placeholder: l10n.admBizFormNameHint,
        keyboardType: TextInputType.text,
        capitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.organizationName],
      ),
      field(
        BizField.tin,
        label: l10n.admBizFormTin,
        placeholder: l10n.admBizFormTinHint,
        keyboardType: TextInputType.number,
        plain: true,
        tabular: true,
      ),
      field(
        BizField.address,
        label: l10n.admBizFormAddress,
        placeholder: l10n.admBizFormAddressHint,
        keyboardType: TextInputType.streetAddress,
        capitalization: TextCapitalization.sentences,
        autofillHints: const [AutofillHints.fullStreetAddress],
      ),
      field(
        BizField.email,
        label: l10n.admBizFormEmail,
        placeholder: l10n.admBizFormEmailHint,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        plain: true,
      ),
      field(
        BizField.phone,
        label: l10n.admBizFormPhone,
        placeholder: l10n.admBizFormPhoneHint,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        plain: true,
        tabular: true,
      ),
      field(
        BizField.momoCode,
        label: l10n.admBizFormMomoCode,
        placeholder: l10n.admBizFormMomoCodeHint,
        keyboardType: TextInputType.number,
        plain: true,
        tabular: true,
      ),
      field(
        BizField.momoName,
        label: l10n.admBizFormMomoName,
        placeholder: l10n.admBizFormMomoNameHint,
        keyboardType: TextInputType.text,
        capitalization: TextCapitalization.words,
      ),
    ];
  }

  String _currencyLabel(AppLocalizations l10n, String name, String code) {
    final n = name.trim();
    final c = code.trim();
    if (n.isEmpty) return c;
    if (c.isEmpty) return n;
    return l10n.admBizCurrencyValue(n, c);
  }

  /// OPERATION CURRENCY: the current currency at once, the others once the
  /// lookup answers; a failed lookup keeps the current one and offers Try
  /// again (Save still works).
  Widget _currencySection(AppLocalizations l10n, Business seed) {
    final lookup = ref.watch(currenciesProvider);
    final list = lookup.value;
    final current = seed.currency;
    final options = <ChipOption<String>>[
      if (list != null)
        for (final c in list)
          (
            value: c.id,
            label: _currencyLabel(l10n, c.name, c.code),
            icon: null,
          ),
    ];
    if (current.id.isNotEmpty && !options.any((o) => o.value == current.id)) {
      options.insert(0, (
        value: current.id,
        label: _currencyLabel(l10n, current.name, current.code),
        icon: null,
      ));
    }
    final failed = lookup.hasError && !lookup.isLoading && list == null;
    return _ChipSection(
      title: l10n.admBizOperationCurrency,
      children: [
        if (options.isNotEmpty)
          ChipScroller<String>(
            semanticLabel: l10n.admBizOperationCurrency,
            value: _form.currencyId,
            options: options,
            onChanged: _saving ? null : _form.setCurrency,
          ),
        if (failed)
          InlineRetry(
            message: l10n.filterOptionsLoadFailed,
            retryLabel: l10n.tryAgain,
            onRetry: () => ref.invalidate(currenciesProvider),
          ),
      ],
    );
  }

  /// CREDIT CATEGORY: None first, then every product category in server
  /// order (plus the current one, should the list leave it out).
  Widget _creditSection(AppLocalizations l10n, Business seed) {
    const none = '';
    final lookup = ref.watch(productCategoriesProvider);
    final list = lookup.value;
    final Widget body;
    if (list != null) {
      final options = <ChipOption<String>>[
        (value: none, label: l10n.admBizNone, icon: null),
        for (final c in list) (value: c.id, label: c.name, icon: null),
      ];
      final currentId = _form.creditCategoryId;
      final currentName = seed.creditCategoryName?.trim();
      if (currentId != null &&
          currentId == seed.creditCategoryId &&
          currentName != null &&
          currentName.isNotEmpty &&
          !options.any((o) => o.value == currentId)) {
        options.add((value: currentId, label: currentName, icon: null));
      }
      body = ChipScroller<String>(
        semanticLabel: l10n.admBizCreditCategory,
        value: currentId ?? none,
        options: options,
        onChanged: _saving
            ? null
            : (id) => _form.setCreditCategory(id == none ? null : id),
      );
    } else if (lookup.hasError && !lookup.isLoading) {
      body = InlineRetry(
        message: l10n.filterOptionsLoadFailed,
        retryLabel: l10n.tryAgain,
        onRetry: () => ref.invalidate(productCategoriesProvider),
      );
    } else {
      body = const OptionChipPlaceholders();
    }
    return _ChipSection(title: l10n.admBizCreditCategory, children: [body]);
  }

  /// Before the business is known: a skeleton, the error card, or (no
  /// active business) the BizEmpty card with no Save bar.
  Widget _placeholder(AppLocalizations l10n) {
    final value = ref.watch(businessProfileProvider);
    if (value.hasError && !value.isLoading) {
      return ErrorStateView(
        variant: StateCardVariant.list,
        error: value.error!,
        onRetry: () => ref.invalidate(businessProfileProvider),
        errorTitle: l10n.admBizLoadError,
        offlineBody: l10n.admBizOfflineBody,
      );
    }
    if (value.hasValue && !value.isLoading && value.value == null) {
      return StateCard(
        variant: StateCardVariant.list,
        icon: Symbols.storefront_rounded,
        title: l10n.admBizNoBusinessTitle,
        body: l10n.admBizNoBusinessBody,
      );
    }
    return Semantics(
      label: l10n.admBizLoadingA11y,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            Center(child: Skeleton(width: 96, height: 96, radius: 24)),
            Skeleton(height: 56, radius: 16),
            Skeleton(height: 56, radius: 16),
            Skeleton(height: 56, radius: 16),
            Skeleton(height: 56, radius: 16),
          ],
        ),
      ),
    );
  }
}

/// A caps section header (".sech.caps", min 22, padding 0 4) and, 10 pt
/// under it, its chip row. The row names the radio group, so the header
/// isn't read twice.
class _ChipSection extends StatelessWidget {
  const _ChipSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return OptionChipSection(
      title: title,
      headerSemantics: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: children,
      ),
    );
  }
}
