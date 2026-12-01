import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/guidance_line.dart';
import 'package:umo_bars_portal/core/widgets/fields/keyboard_bar.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/clients/application/clients.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';
import 'package:umo_bars_portal/features/clients/data/client_repository.dart';
import 'package:umo_bars_portal/features/clients/domain/client_rules.dart';

/// A saved client form: the client as the server answered (null when the
/// answer carried none) and the name for the toast.
typedef ClientSaved = ({Client? client, String name});

/// The white New client / Edit client sheet (Canvas 3): Name, Phone number,
/// TIN, Email and Address, then Add client or Save changes pinned at the
/// bottom. Resolves to what was saved, or null when closed. Closing with
/// typed changes asks first (Discard changes / Keep editing).
Future<ClientSaved?> showClientFormSheet(
  BuildContext context, {
  Client? client,
}) {
  final l10n = context.l10n;
  return showUmoSheet<ClientSaved>(
    context,
    title: client == null ? l10n.clientFormNewTitle : l10n.clientFormEditTitle,
    builder: (context, controller) =>
        ClientFormSheet(client: client, scrollController: controller),
  );
}

enum _Field { name, phone, tin, email, address }

typedef _Notice = ({String lead, String body});

class ClientFormSheet extends ConsumerStatefulWidget {
  const ClientFormSheet({
    super.key,
    this.client,
    required this.scrollController,
  });

  /// The client being edited; null for a new one.
  final Client? client;
  final ScrollController scrollController;

  @override
  ConsumerState<ClientFormSheet> createState() => _ClientFormSheetState();
}

class _ClientFormSheetState extends ConsumerState<ClientFormSheet> {
  late final Map<_Field, String> _initial = _initialText(widget.client);
  late final Map<_Field, TextEditingController> _text = {
    for (final field in _Field.values)
      field: TextEditingController(text: _initial[field]),
  };
  final Map<_Field, FocusNode> _focus = {
    for (final field in _Field.values) field: FocusNode(),
  };

  // Read while mounted: a save that lands after the sheet closed still
  // updates the list.
  late final ClientsNotifier _clients;

  /// Sent with every try of a new client, so a retry after a lost answer
  /// gets the created client back instead of "already exists".
  late final String? _createId = _isNew ? newClientId() : null;

  /// Each field's error line, for moving the screen reader to the first one.
  final Map<_Field, GlobalKey> _errorKeys = {
    for (final field in _Field.values) field: GlobalKey(),
  };

  /// Errors a failed save pointed the screen reader to: their lines are not
  /// live regions, so nothing is read twice. A line that appears or changes
  /// while typing is announced.
  final Map<_Field, String> _pointedErrors = {};

  bool _tried = false;
  bool _saving = false;

  /// Digits the server refused with 409 ("already exists").
  String? _takenPhone;
  bool _serverNameError = false;
  bool _serverEmailError = false;
  _Notice? _notice;
  Animation<double>? _openAnimation;
  bool _focusArranged = false;

  bool get _isNew => widget.client == null;

  String _value(_Field field) => _text[field]!.text;

  static Map<_Field, String> _initialText(Client? client) {
    final phone = client?.phone ?? '';
    return {
      _Field.name: client?.name ?? '',
      // A plain local number shows grouped, as the field groups it.
      _Field.phone: RegExp(r'^\d{1,10}$').hasMatch(phone)
          ? formatPhoneDigits(phone)
          : phone,
      _Field.tin: client?.tin ?? '',
      _Field.email: client?.email ?? '',
      _Field.address: client?.address ?? '',
    };
  }

  @override
  void initState() {
    super.initState();
    _clients = ref.read(clientsProvider.notifier);
    for (final controller in _text.values) {
      controller.addListener(_rebuild);
    }
    for (final node in _focus.values) {
      node.addListener(_rebuild);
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
    for (final controller in _text.values) {
      controller.dispose();
    }
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  bool get _dirty => _Field.values.any((f) => _value(f) != _initial[f]);

  bool get _phoneChanged =>
      _isNew ||
      clientPhoneDigits(_value(_Field.phone)) !=
          clientPhoneDigits(widget.client?.phone ?? '');

  Map<_Field, String> _errors(AppLocalizations l10n) {
    final errors = <_Field, String>{};
    if (_value(_Field.name).trim().isEmpty || _serverNameError) {
      errors[_Field.name] = l10n.clientErrName;
    }
    final digits = clientPhoneDigits(_value(_Field.phone));
    // The canvas rule only for a new or changed number: short numbers
    // saved through the portal stay as they are.
    final problem = _phoneChanged
        ? checkClientPhone(_value(_Field.phone))
        : null;
    final phoneError = switch (problem) {
      ClientPhoneProblem.empty => l10n.clientErrPhoneEmpty,
      ClientPhoneProblem.notDigits => l10n.clientErrPhoneDigits,
      ClientPhoneProblem.short => l10n.clientErrPhoneShort,
      null when _takenPhone != null && _takenPhone == digits =>
        l10n.clientErrPhoneTaken(displayClientPhone(digits)),
      null => null,
    };
    if (phoneError != null) errors[_Field.phone] = phoneError;
    if (!isValidClientEmail(_value(_Field.email)) || _serverEmailError) {
      errors[_Field.email] = l10n.clientErrEmail;
    }
    return errors;
  }

  void _edited(_Field field) {
    if (_notice != null || _serverNameError || _serverEmailError) {
      setState(() {
        _notice = null;
        if (field == _Field.name) _serverNameError = false;
        if (field == _Field.email) _serverEmailError = false;
      });
    }
    if (_pointedErrors.isEmpty) return;
    // A fixed error that comes back while typing is announced again.
    final now = _errors(context.l10n);
    _pointedErrors.removeWhere((f, error) => now[f] != error);
  }

  /// After a failed save: the screen reader moves to the first error line
  /// once it is drawn (one announcement of every error where moving isn't
  /// supported).
  void _pointToErrors(Map<_Field, String> errors) {
    setState(() {
      _pointedErrors
        ..clear()
        ..addAll(errors);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !SemanticsBinding.instance.semanticsEnabled) return;
      switch (defaultTargetPlatform) {
        case TargetPlatform.iOS || TargetPlatform.android:
          final first = _Field.values.firstWhere(errors.containsKey);
          _errorKeys[first]!.currentContext
              ?.findRenderObject()
              ?.sendSemanticsEvent(const FocusSemanticEvent());
        default:
          unawaited(
            SemanticsService.sendAnnouncement(
              View.of(context),
              [for (final f in _Field.values) ?errors[f]].join(' '),
              Directionality.of(context),
            ),
          );
      }
    });
  }

  /// The sheet's route while it is up; null once it has closed or is
  /// closing.
  ModalRoute<Object?>? get _openRoute {
    if (!mounted) return null;
    final route = ModalRoute.of(context);
    return route != null && route.isActive ? route : null;
  }

  ClientInput _input() {
    final client = widget.client;
    return ClientInput(
      name: _value(_Field.name).trim(),
      phone: _phoneChanged
          ? optionalText(clientPhoneDigits(_value(_Field.phone)))
          : client?.phone,
      tin: optionalText(_value(_Field.tin)),
      email: optionalText(_value(_Field.email)),
      address: optionalText(_value(_Field.address)),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    setState(() {
      _tried = true;
      _notice = null;
    });
    final errors = _errors(l10n);
    if (errors.isNotEmpty) {
      UmoHaptic.error.play();
      _pointToErrors(errors);
      return;
    }

    final input = _input();
    final client = widget.client;
    setState(() => _saving = true);
    try {
      final repository = ref.read(clientRepositoryProvider);
      final saved = client == null
          ? await repository.create(input, id: _createId)
          : await repository.update(client.id, input);
      final route = _openRoute;
      if (route == null || !route.isCurrent) {
        // Closed (or covered) while saving: the list still learns about it.
        _clients.refetchQuietly();
        if (route != null) setState(() => _saving = false);
        return;
      }
      final shown =
          saved ??
          (client == null
              ? null
              : input.toClient(
                  client.id,
                  systemGenerated: client.systemGenerated,
                ));
      // A retry may return the client as first saved.
      route.navigator?.pop<ClientSaved>((
        client: shown,
        name: saved?.name ?? input.name,
      ));
    } catch (error) {
      if (_openRoute == null) {
        // Closed while saving; a save whose answer was lost may still have
        // landed.
        if (isOfflineError(error)) _clients.refetchQuietly();
        return;
      }
      UmoHaptic.error.play();
      _failed(error, l10n, input);
    }
  }

  void _failed(Object error, AppLocalizations l10n, ClientInput input) {
    final lead = l10n.setupSaveFailedLead;
    var refetch = false;
    setState(() {
      _saving = false;
      if (isOfflineError(error)) {
        _notice = (lead: lead, body: l10n.setupSaveFailedBody);
        // The answer may be what was lost: a new client may be saved.
        refetch = _isNew;
        return;
      }
      final message = error is ApiException ? error.message : null;
      final lower = message?.toLowerCase() ?? '';
      switch (error) {
        case ConflictException() when lower.isEmpty || lower.contains('phone'):
          _takenPhone = input.phone == null
              ? null
              : clientPhoneDigits(input.phone!);
          if (_takenPhone == null) {
            _notice = (lead: lead, body: message ?? l10n.errorBody);
          }
          // Shows the client that has the number, if the list missed it.
          refetch = true;
        case BadRequestException() when lower.contains('name'):
          _serverNameError = true;
        case BadRequestException() when lower.contains('email'):
          _serverEmailError = true;
        case NotFoundException():
          _notice = (lead: lead, body: l10n.clientGone);
          refetch = true;
        case ForbiddenException():
          _notice = (lead: lead, body: message ?? l10n.errorBody);
          refetch = true;
        case ServerException():
          _notice = (lead: lead, body: l10n.errorBody);
        default:
          _notice = (lead: lead, body: message ?? l10n.errorBody);
      }
    });
    // The list underneath catches up while the form explains.
    if (refetch) _clients.refetchQuietly();
    final errors = _errors(l10n);
    if (errors.isNotEmpty) _pointToErrors(errors);
  }

  Future<void> _onPopInvoked(bool didPop, Object? _) async {
    if (didPop) return;
    FocusScope.of(context).unfocus();
    final discard = await showUmoDiscardPrompt(context);
    if (discard && mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  void _next(_Field field) {
    final index = _Field.values.indexOf(field);
    if (index + 1 < _Field.values.length) {
      _focus[_Field.values[index + 1]]!.requestFocus();
    } else {
      _focus[field]!.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errors = _tried ? _errors(l10n) : const <_Field, String>{};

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
      List<TextInputFormatter>? formatters,
    }) {
      final error = errors[f];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BigInputField(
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
            inputFormatters: formatters,
            hasError: error != null,
            readOnly: _saving,
            onChanged: (_) => _edited(f),
            onSubmitted: (_) => _next(f),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: _ComeIn(
                key: ValueKey(error),
                child: Semantics(
                  key: _errorKeys[f],
                  container: true,
                  liveRegion: _pointedErrors[f] != error,
                  label: error,
                  child: ExcludeSemantics(child: GuidanceLine.error(error)),
                ),
              ),
            ),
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
            label: l10n.clientFieldName,
            icon: Symbols.person_rounded,
            placeholder: l10n.clientPhNamePlaceholder,
            keyboardType: TextInputType.name,
            autofillHints: const [AutofillHints.name],
            capitalization: TextCapitalization.words,
          ),
          field(
            _Field.phone,
            label: l10n.clientFieldPhone,
            icon: Symbols.smartphone_rounded,
            placeholder: l10n.clientPhPhonePlaceholder,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            plainText: true,
            tabular: true,
            formatters: const [ClientPhoneInputFormatter()],
          ),
          field(
            _Field.tin,
            label: l10n.clientFieldTin,
            icon: Symbols.badge_rounded,
            placeholder: l10n.clientPhTinPlaceholder,
            keyboardType: TextInputType.number,
            plainText: true,
            tabular: true,
          ),
          field(
            _Field.email,
            label: l10n.clientFieldEmail,
            icon: Symbols.mail_rounded,
            placeholder: l10n.clientPhEmailPlaceholder,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            plainText: true,
          ),
          field(
            _Field.address,
            label: l10n.clientFieldAddress,
            icon: Symbols.location_on_rounded,
            placeholder: l10n.clientPhAddressPlaceholder,
            keyboardType: TextInputType.streetAddress,
            autofillHints: const [AutofillHints.fullStreetAddress],
            capitalization: TextCapitalization.words,
          ),
          if (_notice case final notice?)
            _ComeIn(
              key: ValueKey(notice),
              child: InlineNotice(lead: notice.lead, body: notice.body),
            ),
        ],
      ),
    );

    final button = UmoButton(
      label: _isNew ? l10n.clientFormAdd : l10n.clientFormSave,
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
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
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
  /// moves between fields, as on sign-up.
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

/// Inline errors and the notice slide down 4 pt while fading in (150 ms);
/// Reduce Motion only fades. Screen readers get them from the first frame.
class _ComeIn extends StatelessWidget {
  const _ComeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = UmoMotion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        child: reduced
            ? child
            : Transform.translate(
                offset: Offset(0, -4 * (1 - t)),
                child: child,
              ),
      ),
    );
  }
}
