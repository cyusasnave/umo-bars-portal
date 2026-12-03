import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/resources/application/resources_providers.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_text.dart';

/// New permission type (Canvas 8 PermTypeNew): a white sheet "On
/// {resource}" with one Name field and, while it says something, "Saved as
/// COMPLETE_PENDING_PURCHASES" under it. Add posts the normalised code for
/// [resourceId] and reloads the resource's scopes. [taken] holds the codes
/// already on the resource (global and own, upper case): a duplicate is
/// refused before it reaches the server. True once created; the caller
/// shows the toast.
Future<bool> showNewPermissionTypeSheet(
  BuildContext context, {
  required String resourceId,
  required String resourceName,
  required Set<String> taken,
}) async {
  final l10n = context.l10n;
  final saved = await showUmoSheet<bool>(
    context,
    title: l10n.staffPermTypesNew,
    subtitle: l10n.staffPermTypesOn(resourceName),
    builder: (context, controller) => NewPermissionTypeSheet(
      resourceId: resourceId,
      taken: taken,
      scrollController: controller,
    ),
  );
  return saved ?? false;
}

enum _Field { name }

class NewPermissionTypeSheet extends ConsumerStatefulWidget {
  const NewPermissionTypeSheet({
    super.key,
    required this.resourceId,
    required this.taken,
    required this.scrollController,
  });

  final String resourceId;
  final Set<String> taken;
  final ScrollController scrollController;

  @override
  ConsumerState<NewPermissionTypeSheet> createState() =>
      _NewPermissionTypeSheetState();
}

class _NewPermissionTypeSheetState
    extends ConsumerState<NewPermissionTypeSheet> {
  final _name = TextEditingController();
  final _focus = FocusNode();
  final _errors = FormErrors<_Field>(_Field.values);
  late final ProviderContainer _container;

  /// The server's refusal, until the name is edited.
  String? _refused;
  bool _saving = false;

  String get _code => normalizePermissionTypeName(_name.text);

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    _name.addListener(_changed);
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _lastText = '';

  void _changed() {
    if (!mounted || _name.text == _lastText) return;
    _lastText = _name.text;
    setState(() => _refused = null);
  }

  String? _error(AppLocalizations l10n) {
    final code = _code;
    if (code.isEmpty) return l10n.staffPermTypesNameRequired;
    if (code.length > kPermissionTypeMaxLength) {
      return l10n.staffPermTypesNameTooLong;
    }
    if (widget.taken.contains(code)) return l10n.staffPermTypesDuplicate;
    return _refused;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    _errors.tried = true;
    final error = _error(l10n);
    if (error != null) {
      setState(() {});
      _errors.fail(context, {_Field.name: error});
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(staffAccessRepositoryProvider)
          .createScope(name: _code, resourceId: widget.resourceId);
      _container.invalidate(staffResourceScopesProvider(widget.resourceId));
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      route.navigator?.pop<bool>(true);
    } catch (error) {
      if (!mounted) return;
      final refused = staffErrorText(l10n, error);
      setState(() {
        _saving = false;
        _refused = refused;
      });
      _errors.fail(context, {_Field.name: refused});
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error(l10n);
    final code = _code;
    return PopScope<Object?>(
      canPop: _saving || _name.text.trim().isEmpty,
      onPopInvokedWithResult: _onPopInvoked,
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: UmoButton(
          label: l10n.staffPermTypesAdd,
          loading: _saving,
          onPressed: _save,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            KeyedSubtree(
              key: _errors.fieldKey(_Field.name),
              child: BigInputField(
                style: FieldStyle.solid,
                label: l10n.staffPermTypesName,
                placeholder: l10n.staffPermTypesName,
                controller: _name,
                focusNode: _focus,
                textCapitalization: TextCapitalization.sentences,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                hasError: _errors.tried && error != null,
                readOnly: _saving,
                onSubmitted: (_) => _save(),
              ),
            ),
            ?_errors.shown(_Field.name, error),
            if (code.isNotEmpty)
              Semantics(
                liveRegion: true,
                container: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l10n.staffPermTypesSavedAs(code),
                    style: UmoType.footnote,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
