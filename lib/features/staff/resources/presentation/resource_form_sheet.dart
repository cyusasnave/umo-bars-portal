import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/fields/text_area.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/resources/application/resources_providers.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/access_requests.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart'
    show StaffLookup;
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';

enum ResourceFormMode { create, child, update }

/// Name, alias, icon and description columns.
const _textMax = 255;

/// New resource, New child resource (under [parent]) or Update resource
/// ([node]) as a white sheet (Canvas 8 ResForm / ResChildForm). Resolves to
/// the saved resource as the tree will show it (an update keeps its place
/// and children), or null when closed without saving. The tree, the MENU
/// tree and the route scopes reload after a save; the caller shows the
/// toast. Typed changes ask before closing.
Future<ResourceNode?> showResourceFormSheet(
  BuildContext context, {
  required ResourceFormMode mode,
  ResourceNode? node,
  ResourceNode? parent,
}) {
  assert(mode != ResourceFormMode.update || node != null);
  assert(mode != ResourceFormMode.child || parent != null);
  final l10n = context.l10n;
  return showUmoSheet<ResourceNode>(
    context,
    title: switch (mode) {
      ResourceFormMode.create => l10n.staffResourcesNew,
      ResourceFormMode.child => l10n.staffResourceFormChild,
      ResourceFormMode.update => l10n.staffResourceFormUpdate,
    },
    subtitle: mode == ResourceFormMode.child
        ? l10n.staffResourceUnder(parent!.name)
        : null,
    builder: (context, controller) => ResourceFormSheet(
      mode: mode,
      node: node,
      parent: parent,
      scrollController: controller,
    ),
  );
}

enum _Field { name, type, policy, alias, icon, ordering, description }

class ResourceFormSheet extends ConsumerStatefulWidget {
  const ResourceFormSheet({
    super.key,
    required this.mode,
    required this.scrollController,
    this.node,
    this.parent,
  });

  final ResourceFormMode mode;
  final ResourceNode? node;
  final ResourceNode? parent;
  final ScrollController scrollController;

  @override
  ConsumerState<ResourceFormSheet> createState() => _ResourceFormSheetState();
}

class _ResourceFormSheetState extends ConsumerState<ResourceFormSheet> {
  static const _textFields = [
    _Field.name,
    _Field.alias,
    _Field.icon,
    _Field.ordering,
    _Field.description,
  ];

  late final Map<_Field, String> _initial = _prefill();
  late final Map<_Field, TextEditingController> _text = {
    for (final f in _textFields) f: TextEditingController(text: _initial[f]),
  };
  final Map<_Field, FocusNode> _focus = {
    for (final f in _textFields) f: FocusNode(),
  };
  final _errors = FormErrors<_Field>(_Field.values);
  late final ProviderContainer _container;

  late String? _typeId = widget.node?.typeId;
  String? _policyId;

  /// The server's refusal of an alias (409), until Alias is edited.
  String? _aliasRefused;
  String? _notice;
  bool _saving = false;

  bool get _create => widget.mode != ResourceFormMode.update;

  Map<_Field, String> _prefill() {
    final node = widget.node;
    final parent = widget.parent;
    switch (widget.mode) {
      case ResourceFormMode.create:
        return const {};
      case ResourceFormMode.child:
        return {
          _Field.alias: parent!.hasLink ? '${parent.alias.trim()}/' : '',
          _Field.ordering: '${parent.children.length + 1}',
        };
      case ResourceFormMode.update:
        return {
          _Field.name: node!.name,
          _Field.alias: node.alias,
          _Field.icon: node.iconUri ?? '',
          _Field.ordering: node.ordering == null ? '' : '${node.ordering}',
          _Field.description: node.description ?? '',
        };
    }
  }

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    for (final c in _text.values) {
      c.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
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

  String _value(_Field f) => _text[f]?.text ?? '';

  bool get _dirty =>
      _textFields.any((f) => _value(f) != (_initial[f] ?? '')) ||
      _typeId != widget.node?.typeId ||
      _policyId != null;

  Map<_Field, String> _validate(AppLocalizations l10n) => {
    if (_value(_Field.name).trim().isEmpty)
      _Field.name: l10n.staffResourceNameRequired,
    if (_typeId == null) _Field.type: l10n.staffResourceTypeRequired,
    if (_create && _policyId == null)
      _Field.policy: l10n.staffResourcePolicyTypeRequired,
    if (_value(_Field.alias).trim().isEmpty)
      _Field.alias: l10n.staffResourceAliasRequired
    else
      _Field.alias: ?_aliasRefused,
    if (int.tryParse(_value(_Field.ordering)) == null)
      _Field.ordering: l10n.staffResourceOrderingError,
  };

  ResourceInput _input() {
    final node = widget.node;
    return ResourceInput(
      name: _value(_Field.name).trim(),
      alias: _value(_Field.alias).trim(),
      ordering: int.parse(_value(_Field.ordering)),
      typeId: _typeId!,
      iconUri: _value(_Field.icon),
      description: _value(_Field.description),
      // A PUT replaces the whole record: the tree parent stays the parent.
      parentId: switch (widget.mode) {
        ResourceFormMode.create => null,
        ResourceFormMode.child => widget.parent!.id,
        ResourceFormMode.update => node!.parentId,
      },
      policyTypeId: _create ? _policyId : null,
    );
  }

  /// The resource as the tree shows it after the save.
  ResourceNode _shown(ResourceInput input, String? savedId) {
    final node = widget.node;
    final types = ref.read(staffResourceTypesProvider).value ?? const [];
    final policies = ref.read(staffPolicyTypesProvider).value ?? const [];
    String? nameOf(List<StaffLookup> list, String? id) =>
        list.where((l) => l.id == id).map((l) => l.name).firstOrNull;
    final description = input.description?.trim() ?? '';
    final icon = input.iconUri?.trim() ?? '';
    return ResourceNode(
      id: node?.id ?? savedId ?? '',
      name: input.name,
      alias: input.alias,
      ordering: input.ordering,
      typeId: input.typeId,
      typeName: nameOf(types, input.typeId) ?? node?.typeName,
      policyTypeId: node?.policyTypeId ?? input.policyTypeId,
      policyTypeName:
          node?.policyTypeName ?? nameOf(policies, input.policyTypeId),
      iconUri: icon.isEmpty ? null : icon,
      description: description.isEmpty ? null : description,
      createdOn: node?.createdOn,
      parentId: input.parentId,
      children: node?.children ?? const [],
    );
  }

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
    setState(() => _saving = true);
    try {
      final repository = ref.read(staffAccessRepositoryProvider);
      final saved = widget.mode == ResourceFormMode.update
          ? await repository.updateResource(widget.node!.id, input)
          : await repository.createResource(input);
      resourcesChanged(_container);
      final route = _openRoute;
      if (route == null) return;
      route.navigator?.pop<ResourceNode>(_shown(input, saved?.id));
    } catch (error) {
      if (!mounted || _openRoute == null) return;
      setState(() {
        _saving = false;
        if (error is ConflictException) {
          _aliasRefused = staffErrorText(l10n, error);
        } else {
          _notice = staffErrorText(l10n, error);
        }
      });
      final errors = _validate(l10n);
      if (errors.isNotEmpty) {
        _errors.fail(context, errors);
      } else {
        UmoHaptic.error.play();
      }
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

  void _edited(_Field f) {
    if (_notice == null && !(f == _Field.alias && _aliasRefused != null)) {
      return;
    }
    setState(() {
      _notice = null;
      if (f == _Field.alias) _aliasRefused = null;
    });
  }

  Widget _field(
    _Field f,
    Map<_Field, String> errors, {
    required String label,
    String? placeholder,
    TextCapitalization capitalization = TextCapitalization.none,
    bool plainText = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? formatters,
    int? maxLength = _textMax,
    _Field? next,
    bool withError = true,
  }) {
    final field = KeyedSubtree(
      key: _errors.fieldKey(f),
      child: BigInputField(
        style: FieldStyle.solid,
        label: label,
        controller: _text[f],
        focusNode: _focus[f],
        placeholder: placeholder,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        textCapitalization: capitalization,
        autocorrect: !plainText,
        enableSuggestions: !plainText,
        tabularFigures: keyboardType == TextInputType.number,
        maxLength: maxLength,
        inputFormatters: formatters,
        hasError: _errors.tried && errors[f] != null,
        readOnly: _saving,
        onChanged: (_) => _edited(f),
        onSubmitted: (_) =>
            next == null ? _focus[f]!.unfocus() : _focus[next]!.requestFocus(),
      ),
    );
    if (!withError) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [field, ?_errors.shown(f, errors[f])],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errors = _validate(l10n);
    final large = umoLargeText(context);

    final icon = _field(
      _Field.icon,
      errors,
      label: l10n.staffResourceIconOptional,
      placeholder: l10n.staffResourceIcon,
      plainText: true,
      next: _Field.ordering,
    );
    final ordering = _field(
      _Field.ordering,
      errors,
      label: l10n.staffResourceOrdering,
      placeholder: '0',
      keyboardType: TextInputType.number,
      formatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],
      maxLength: null,
      next: _Field.description,
      withError: false,
    );

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _field(
          _Field.name,
          errors,
          label: l10n.staffResourceName,
          placeholder: l10n.staffResourceName,
          capitalization: TextCapitalization.words,
          next: _Field.alias,
        ),
        _LookupChips(
          key: _errors.fieldKey(_Field.type),
          label: l10n.staffResourceType,
          provider: staffResourceTypesProvider,
          value: _typeId,
          enabled: !_saving,
          onChanged: (id) => setState(() => _typeId = id),
          error: _errors.shown(_Field.type, errors[_Field.type]),
        ),
        if (_create)
          _LookupChips(
            key: _errors.fieldKey(_Field.policy),
            label: l10n.staffResourcePolicyType,
            provider: staffPolicyTypesProvider,
            value: _policyId,
            enabled: !_saving,
            onChanged: (id) => setState(() => _policyId = id),
            error: _errors.shown(_Field.policy, errors[_Field.policy]),
          ),
        _field(
          _Field.alias,
          errors,
          label: l10n.staffResourceAlias,
          placeholder: '/inventory/products',
          plainText: true,
          keyboardType: TextInputType.url,
          next: _Field.icon,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            if (large) ...[
              icon,
              const SizedBox(height: 10),
              ordering,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Expanded(child: icon),
                  SizedBox(width: 112, child: ordering),
                ],
              ),
            ?_errors.shown(_Field.ordering, errors[_Field.ordering]),
          ],
        ),
        UmoTextArea(
          label: l10n.staffResourceDescriptionOptional,
          semanticLabel: l10n.staffResourceDescription,
          placeholder: l10n.staffResourceDescriptionPlaceholder,
          controller: _text[_Field.description]!,
          focusNode: _focus[_Field.description],
          maxLength: null,
          enabled: !_saving,
          onChanged: (_) => _edited(_Field.description),
        ),
        if (_notice case final notice?)
          InlineErrorReveal(
            key: ValueKey(notice),
            child: InlineNotice(body: notice),
          ),
      ],
    );

    final button = UmoButton(
      label: widget.mode == ResourceFormMode.update
          ? l10n.staffResourceFormUpdate
          : l10n.staffResourceFormAdd,
      loading: _saving,
      onPressed: _save,
    );

    return PopScope<Object?>(
      canPop: _saving || !_dirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: button,
        child: fields,
      ),
    );
  }
}

/// A form section of lookup chips (".lbl" 13/18 600 #52525B, 8 pt, the
/// sideways `.qchips` row in sheet colours, one radio group), with
/// placeholders while the lookup loads and an inline retry when it failed.
class _LookupChips extends ConsumerWidget {
  const _LookupChips({
    super.key,
    required this.label,
    required this.provider,
    required this.value,
    required this.onChanged,
    required this.enabled,
    this.error,
  });

  final String label;
  final FutureProvider<List<StaffLookup>> provider;
  final String? value;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final Widget? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lookup = ref.watch(provider);
    final Widget chips;
    if (lookup.value case final options?) {
      chips = ChipScroller<String>(
        tone: OptionChipTone.sheet,
        semanticLabel: label,
        options: [
          for (final o in options)
            (value: o.id, label: lookupLabel(o.name, o.id), icon: null),
        ],
        value: value,
        onChanged: enabled ? onChanged : null,
      );
    } else if (lookup.hasError && !lookup.isLoading) {
      chips = InlineNotice(
        body: l10n.filterOptionsLoadFailed,
        actionLabel: l10n.tryAgain,
        onAction: () => ref.invalidate(provider),
      );
    } else {
      chips = const OptionChipPlaceholders(widths: [72, 64, 96]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ExcludeSemantics(
            child: Text(label, style: UmoType.sectionHeader),
          ),
        ),
        const SizedBox(height: 8),
        chips,
        if (error case final line?) ...[const SizedBox(height: 6), line],
      ],
    );
  }
}
