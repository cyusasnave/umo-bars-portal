import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/lookups/lookups.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/keyboard_bar.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/application/suppliers.dart';
import 'package:umo_bars_portal/features/inventory/suppliers/data/supplier_requests.dart';

/// The phone column's size: the sanitised number may not be longer.
const kSupplierPhoneMax = 20;

/// Name, TIN, email and address columns.
const kSupplierTextMax = 255;

/// Add supplier (no [editing]) or Update supplier, as a white sheet (Canvas
/// 4). Resolves to the saved supplier (the purchase form's picker then
/// selects it), or null when closed without saving. On success the sheet
/// shows the toast itself, Suppliers and the supplier lookup reload, and a
/// business switch closes the sheet unsaved. Typed changes ask before
/// closing (Discard changes / Keep editing).
Future<Supplier?> showSupplierFormSheet(
  BuildContext context, {
  Supplier? editing,
}) async {
  final l10n = context.l10n;
  // Over a full-screen form (root navigator) the tab bar is covered.
  final aboveTabBar = !identical(
    Navigator.of(context),
    Navigator.of(context, rootNavigator: true),
  );
  final saved = await showWhileSameBusiness<SupplierSaved>(
    context,
    () => showUmoSheet<SupplierSaved>(
      context,
      title: editing == null ? l10n.supplierFormAdd : l10n.supplierFormUpdate,
      builder: (context, controller) =>
          SupplierFormSheet(editing: editing, scrollController: controller),
    ),
  );
  if (saved != null && context.mounted) {
    showUmoToast(
      context,
      editing == null ? l10n.supplierCreatedToast : l10n.supplierUpdatedToast,
      aboveTabBar: aboveTabBar,
    );
  }
  return saved?.supplier;
}

/// What the form sheet closes with after a save: the supplier as the server
/// answered, null when the answer carried none.
typedef SupplierSaved = ({Supplier? supplier});

enum _Field { name, phone, tin, email, address }

typedef _Notice = ({String? lead, String body});

class SupplierFormSheet extends ConsumerStatefulWidget {
  const SupplierFormSheet({
    super.key,
    this.editing,
    required this.scrollController,
  });

  final Supplier? editing;
  final ScrollController scrollController;

  @override
  ConsumerState<SupplierFormSheet> createState() => _SupplierFormSheetState();
}

class _SupplierFormSheetState extends ConsumerState<SupplierFormSheet> {
  late final Map<_Field, String> _initial = {
    _Field.name: widget.editing?.name ?? '',
    _Field.phone: widget.editing == null
        ? ''
        : displayContactPhone(widget.editing!.phone),
    _Field.tin: widget.editing?.tin ?? '',
    _Field.email: widget.editing?.email ?? '',
    _Field.address: widget.editing?.address ?? '',
  };
  late final Map<_Field, TextEditingController> _text = {
    for (final f in _Field.values) f: TextEditingController(text: _initial[f]),
  };
  final Map<_Field, FocusNode> _focus = {
    for (final f in _Field.values) f: FocusNode(),
  };
  final _errors = FormErrors<_Field>(_Field.values);

  // Read while mounted: a save that lands after the sheet closed still
  // reloads the lists.
  late final ProviderContainer _container;

  /// Fields the server refused (400), until they are edited.
  final Map<_Field, String> _serverErrors = {};
  _Notice? _notice;
  bool _saving = false;
  Animation<double>? _openAnimation;
  bool _focusArranged = false;

  bool get _isNew => widget.editing == null;

  String _value(_Field f) => _text[f]!.text;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    for (final c in _text.values) {
      c.addListener(_rebuild);
    }
    for (final n in _focus.values) {
      n.addListener(_rebuild);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_focusArranged || !_isNew) return;
    _focusArranged = true;
    // New: the keyboard opens on Name once the sheet has risen.
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusName());
    } else {
      _openAnimation = animation..addStatusListener(_onOpenStatus);
    }
  }

  void _onOpenStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    _openAnimation?.removeStatusListener(_onOpenStatus);
    _openAnimation = null;
    _focusName();
  }

  void _focusName() {
    if (mounted && !_saving) _focus[_Field.name]!.requestFocus();
  }

  @override
  void dispose() {
    _openAnimation?.removeStatusListener(_onOpenStatus);
    for (final c in _text.values) {
      c.dispose();
    }
    for (final n in _focus.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  bool get _dirty => _Field.values.any((f) => _value(f) != _initial[f]);

  /// The board's phone rule applies to a new or changed number only, so a
  /// number saved through the portal doesn't block other edits.
  bool get _phoneChanged =>
      _isNew ||
      contactPhoneDigits(_value(_Field.phone)) !=
          contactPhoneDigits(widget.editing!.phone);

  Map<_Field, String> _validate(AppLocalizations l10n) {
    final errors = <_Field, String>{};
    if (_value(_Field.name).trim().isEmpty) {
      errors[_Field.name] = l10n.supplierNameRequired;
    }
    final phone = _value(_Field.phone);
    final problem = phone.trim().isEmpty
        ? SupplierPhoneProblem.empty
        : _phoneChanged
        ? checkSupplierPhone(phone)
        : null;
    switch (problem) {
      case SupplierPhoneProblem.empty:
        errors[_Field.phone] = l10n.supplierPhoneRequired;
      case SupplierPhoneProblem.invalid:
        errors[_Field.phone] = l10n.supplierPhoneInvalid;
      case null:
    }
    for (final entry in _serverErrors.entries) {
      errors.putIfAbsent(entry.key, () => entry.value);
    }
    return errors;
  }

  void _edited(_Field f) {
    if (_notice == null && !_serverErrors.containsKey(f)) return;
    setState(() {
      _notice = null;
      _serverErrors.remove(f);
    });
  }

  SupplierInput _input() => SupplierInput(
    name: _value(_Field.name).trim(),
    phone: _phoneChanged
        ? contactPhoneDigits(_value(_Field.phone))
        : widget.editing!.phone,
    tin: optionalText(_value(_Field.tin)),
    email: optionalText(_value(_Field.email)),
    address: optionalText(_value(_Field.address)),
  );

  /// The sheet's route while it is up; null once it has closed or is
  /// closing.
  ModalRoute<Object?>? get _openRoute {
    if (!mounted) return null;
    final route = ModalRoute.of(context);
    return route != null && route.isActive ? route : null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    _errors.tried = true;
    final errors = _validate(l10n);
    setState(() => _notice = null);
    if (errors.isNotEmpty) {
      _errors.fail(context, errors);
      return;
    }

    final input = _input();
    final editing = widget.editing;
    setState(() => _saving = true);
    try {
      final repository = ref.read(supplierRepositoryProvider);
      final saved = editing == null
          ? await repository.create(input)
          : await repository.update(editing.id, input);
      suppliersChanged(_container);
      final route = _openRoute;
      if (route == null) return;
      if (!route.isCurrent) {
        setState(() => _saving = false);
        return;
      }
      route.navigator?.pop<SupplierSaved>((
        supplier:
            saved ?? (editing == null ? null : input.toSupplier(editing.id)),
      ));
    } catch (error) {
      if (_openRoute == null) {
        if (isOfflineError(error)) suppliersChanged(_container);
        return;
      }
      _failed(error, l10n);
    }
  }

  void _failed(Object error, AppLocalizations l10n) {
    final lead = l10n.setupSaveFailedLead;
    var refetch = false;
    setState(() {
      _saving = false;
      if (isOfflineError(error)) {
        // A create may have landed with its answer lost: say so, and let
        // the list behind catch up.
        _notice = _isNew
            ? (lead: null, body: l10n.formUnknownOutcome)
            : (lead: lead, body: l10n.setupSaveFailedBody);
        refetch = _isNew;
        return;
      }
      final message = error is ApiException ? error.message : null;
      final lower = message?.toLowerCase() ?? '';
      switch (error) {
        case BadRequestException() || ValidationException()
            when lower.contains('email'):
          _serverErrors[_Field.email] = l10n.supplierEmailInvalid;
        case BadRequestException() || ValidationException()
            when lower.contains('name'):
          _serverErrors[_Field.name] = l10n.supplierNameRequired;
        case BadRequestException() || ValidationException()
            when lower.contains('phone'):
          _serverErrors[_Field.phone] = l10n.supplierPhoneRequired;
        case NotFoundException() when !_isNew:
          _notice = (lead: lead, body: l10n.supplierGone);
          refetch = true;
        case ServerException():
          _notice = (lead: null, body: l10n.formCouldntSave);
        default:
          _notice = (lead: lead, body: message ?? l10n.errorBody);
      }
    });
    if (refetch) suppliersChanged(_container);
    final errors = _validate(l10n);
    if (errors.isNotEmpty) {
      _errors.fail(context, errors);
    } else {
      UmoHaptic.error.play();
    }
  }

  Future<void> _onPopInvoked(bool didPop, Object? _) async {
    if (didPop) return;
    FocusScope.of(context).unfocus();
    final discard = await showUmoDiscardPrompt(context);
    if (discard && mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  void _next(_Field f) {
    final index = _Field.values.indexOf(f);
    if (index + 1 < _Field.values.length) {
      _focus[_Field.values[index + 1]]!.requestFocus();
    } else {
      _focus[f]!.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errors = _validate(l10n);

    Widget field(
      _Field f, {
      required String label,
      required IconData icon,
      required String placeholder,
      required TextInputType keyboardType,
      Iterable<String>? autofillHints,
      TextCapitalization capitalization = TextCapitalization.none,
      bool plainText = false,
      bool tabular = false,
      int? maxLength = kSupplierTextMax,
      List<TextInputFormatter>? formatters,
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
              controller: _text[f],
              focusNode: _focus[f],
              icon: icon,
              placeholder: placeholder,
              keyboardType: keyboardType,
              textInputAction: f == _Field.address
                  ? TextInputAction.done
                  : TextInputAction.next,
              autofillHints: autofillHints,
              textCapitalization: capitalization,
              autocorrect: !plainText,
              enableSuggestions: !plainText,
              tabularFigures: tabular,
              maxLength: maxLength,
              inputFormatters: formatters,
              hasError: _errors.tried && errors[f] != null,
              readOnly: _saving,
              onChanged: (_) => _edited(f),
              onSubmitted: (_) => _next(f),
            ),
          ),
          ?_errors.shown(f, errors[f]),
        ],
      );
    }

    final fields = AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          field(
            _Field.name,
            label: l10n.supplierName,
            icon: Symbols.local_shipping_rounded,
            placeholder: l10n.supplierNamePlaceholder,
            keyboardType: TextInputType.name,
            autofillHints: const [AutofillHints.organizationName],
            capitalization: TextCapitalization.words,
          ),
          field(
            _Field.phone,
            label: l10n.supplierPhone,
            icon: Symbols.call_rounded,
            placeholder: l10n.supplierPhonePlaceholder,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            plainText: true,
            tabular: true,
            maxLength: null,
            formatters: const [
              ContactPhoneInputFormatter(),
              _PhoneLengthFormatter(),
            ],
          ),
          field(
            _Field.tin,
            label: l10n.supplierTinOptional,
            icon: Symbols.badge_rounded,
            placeholder: l10n.supplierTinPlaceholder,
            keyboardType: TextInputType.number,
            plainText: true,
            tabular: true,
          ),
          field(
            _Field.email,
            label: l10n.supplierEmailOptional,
            icon: Symbols.mail_rounded,
            placeholder: l10n.supplierEmailPlaceholder,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            plainText: true,
          ),
          field(
            _Field.address,
            label: l10n.supplierAddressOptional,
            icon: Symbols.location_on_rounded,
            placeholder: l10n.supplierAddressPlaceholder,
            keyboardType: TextInputType.streetAddress,
            autofillHints: const [AutofillHints.fullStreetAddress],
            capitalization: TextCapitalization.words,
          ),
          if (_notice case final notice?)
            InlineErrorReveal(
              key: ValueKey(notice),
              child: Semantics(
                liveRegion: true,
                child: InlineNotice(lead: notice.lead, body: notice.body),
              ),
            ),
        ],
      ),
    );

    final button = UmoButton(
      label: _isNew ? l10n.supplierFormAdd : l10n.supplierFormUpdate,
      loading: _saving,
      onPressed: _save,
    );

    return PopScope<Object?>(
      canPop: _saving || !_dirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: UmoSheetBody(
              controller: widget.scrollController,
              footer: button,
              child: fields,
            ),
          ),
          ?_keyboardBar(context),
        ],
      ),
    );
  }

  /// The iOS phone and number pads have no return key: the bar over them
  /// moves between fields.
  KeyboardBar? _keyboardBar(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS ||
        MediaQuery.viewInsetsOf(context).bottom <= 0) {
      return null;
    }
    for (final f in const [_Field.phone, _Field.tin]) {
      if (!_focus[f]!.hasFocus) continue;
      final index = _Field.values.indexOf(f);
      return KeyboardBar(
        onPrevious: _focus[_Field.values[index - 1]]!.requestFocus,
        onNext: _focus[_Field.values[index + 1]]!.requestFocus,
      );
    }
    return null;
  }
}

/// Refuses an edit that would make the saved number (spaces and hyphens
/// removed) longer than the column allows.
class _PhoneLengthFormatter extends TextInputFormatter {
  const _PhoneLengthFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => contactPhoneDigits(newValue.text).length > kSupplierPhoneMax
      ? oldValue
      : newValue;
}
