import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_signals.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';

/// The auth service's column sizes: longer values end in a 500 with SQL.
const kRoleNameMax = 45;
const kRoleDescriptionMax = 255;

/// The white New role / Update role sheet (Canvas 7): Role name, then
/// Description, both trimmed and required after the first try, and Add role
/// or Update role. Resolves to the saved role (as the server answered, else
/// as typed), or null when closed. Closing with typed changes asks first; a
/// business switch closes it. Saves are never retried by themselves (a
/// create isn't deduped by the server); every save reloads the role lists.
Future<AdminRole?> showRoleFormSheet(BuildContext context, {AdminRole? role}) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  return showWhileSameBusiness<AdminRole>(
    context,
    () => showUmoSheet<AdminRole>(
      context,
      title: role == null ? l10n.roleFormNewTitle : l10n.roleFormEditTitle,
      builder: (context, controller) => _RoleFormSheet(
        role: role,
        container: container,
        scrollController: controller,
      ),
    ),
  );
}

enum _Field { name, description }

class _RoleFormSheet extends StatefulWidget {
  const _RoleFormSheet({
    required this.role,
    required this.container,
    required this.scrollController,
  });

  final AdminRole? role;

  /// Outlives the sheet, so a save that lands after it closed still reloads
  /// the lists.
  final ProviderContainer container;
  final ScrollController scrollController;

  @override
  State<_RoleFormSheet> createState() => _RoleFormSheetState();
}

class _RoleFormSheetState extends State<_RoleFormSheet> {
  late final _name = TextEditingController(text: widget.role?.name ?? '');
  late final _description = TextEditingController(
    text: widget.role?.description ?? '',
  );
  final _nameFocus = FocusNode();
  final _descriptionFocus = FocusNode();
  final _errors = FormErrors<_Field>(_Field.values);

  bool _saving = false;

  /// The name the server refused as taken (uk_role_name).
  String? _takenName;

  /// The form-wide error line above the button.
  String? _notice;

  bool get _isNew => widget.role == null;

  @override
  void initState() {
    super.initState();
    _name.addListener(_edited);
    _description.addListener(_limitDescription);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  void _edited() {
    if (mounted) setState(() => _notice = null);
  }

  // The text area has no formatter hook, and its counter isn't drawn here.
  void _limitDescription() {
    final text = _description.text;
    if (text.characters.length > kRoleDescriptionMax) {
      final cut = text.characters.take(kRoleDescriptionMax).toString();
      _description.value = TextEditingValue(
        text: cut,
        selection: TextSelection.collapsed(offset: cut.length),
      );
    }
    _edited();
  }

  bool get _dirty =>
      _name.text != (widget.role?.name ?? '') ||
      _description.text != (widget.role?.description ?? '');

  Map<_Field, String> _validate(AppLocalizations l10n) {
    final name = _name.text.trim();
    return {
      if (name.isEmpty)
        _Field.name: l10n.roleNameRequired
      else if (_takenName != null && name == _takenName)
        _Field.name: l10n.roleNameTaken,
      if (_description.text.trim().isEmpty)
        _Field.description: l10n.roleDescriptionRequired,
    };
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    setState(() {
      _errors.tried = true;
      _notice = null;
    });
    final errors = _validate(l10n);
    if (errors.isNotEmpty) return _errors.fail(context, errors);

    final input = RoleInput(
      name: _name.text.trim(),
      description: _description.text.trim(),
    );
    final role = widget.role;
    final container = widget.container;
    setState(() => _saving = true);
    try {
      final repository = container.read(adminRepositoryProvider);
      final saved = role == null
          ? await repository.createRole(input)
          : await repository.updateRole(role.id, input);
      container.afterRoleChange();
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) return;
      Navigator.of(context).pop<AdminRole>(
        saved ??
            AdminRole(
              id: role?.id ?? '',
              name: input.name,
              description: input.description,
            ),
      );
    } catch (error) {
      final offline = isOfflineError(error);
      final gone = !_isNew && isAdminGone(error);
      // A create whose answer was lost may have landed; a 404 means the
      // list is stale.
      if ((offline && _isNew) || gone) container.afterRoleChange();
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (adminServerError(error) == AdminServerError.roleNameTaken) {
          _takenName = input.name;
        } else if (offline) {
          _notice = l10n.formOfflineNotSaved;
        } else if (gone) {
          _notice = l10n.roleGone;
        } else {
          _notice = adminErrorText(l10n, error, fallback: l10n.formCouldntSave);
        }
      });
      final errors = _validate(l10n);
      if (errors.isNotEmpty) {
        _errors.fail(context, errors);
      } else {
        unawaited(UmoHaptic.error.play());
      }
    }
  }

  Future<void> _onPopInvoked(bool didPop, Object? _) async {
    if (didPop || _saving) return;
    FocusScope.of(context).unfocus();
    final discard = await showUmoDiscardPrompt(context);
    if (discard && mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errors = _errors.tried ? _validate(l10n) : const <_Field, String>{};

    Widget withError(_Field field, Widget input) => KeyedSubtree(
      key: _errors.fieldKey(field),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [input, ?_errors.shown(field, errors[field])],
      ),
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        withError(
          _Field.name,
          BigInputField(
            style: FieldStyle.solid,
            label: l10n.roleNameLabel,
            controller: _name,
            focusNode: _nameFocus,
            placeholder: l10n.roleNamePlaceholder,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            maxLength: kRoleNameMax,
            autofocus: _isNew,
            readOnly: _saving,
            hasError: errors.containsKey(_Field.name),
            onSubmitted: (_) => _descriptionFocus.requestFocus(),
          ),
        ),
        withError(
          _Field.description,
          UmoTextArea(
            label: l10n.roleDescriptionLabel,
            controller: _description,
            focusNode: _descriptionFocus,
            placeholder: l10n.roleDescriptionPlaceholder,
            minLines: 3,
            enabled: !_saving,
            hasError: errors.containsKey(_Field.description),
          ),
        ),
        if (_notice case final notice?) InlineError(notice),
      ],
    );

    return PopScope<Object?>(
      canPop: !_saving && !_dirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: UmoButton(
          label: _isNew ? l10n.roleAdd : l10n.roleUpdate,
          loading: _saving,
          onPressed: _save,
        ),
        child: body,
      ),
    );
  }
}
