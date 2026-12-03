import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/add_link.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/apps/application/apps_providers.dart';
import 'package:umo_bars_portal/features/staff/apps/presentation/app_row.dart';
import 'package:umo_bars_portal/features/staff/shared/application/staff_lookups.dart';
import 'package:umo_bars_portal/features/staff/shared/data/subscription_models.dart'
    show StaffLookup;
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';

/// The board's link rule: http or https, a host with a dot.
final _linkPattern = RegExp(r'^https?://[^\s.]+\.[^\s]+$');

const _kTextMax = 255;

/// New application (no [editing]) or Update application, as a white sheet
/// (Canvas 8 AppForm): Name, Code and one card per link (platform chips
/// from the lookup, each platform on one link only; the URL). Resolves to
/// the saved application, or null when closed without saving; on success
/// the toast shows here and the Apps list reloads. Typed changes ask before
/// closing.
Future<StaffApplication?> showApplicationFormSheet(
  BuildContext context, {
  StaffApplication? editing,
}) async {
  final l10n = context.l10n;
  final saved = await showUmoSheet<StaffApplication>(
    context,
    title: editing == null ? l10n.staffAppsNew : l10n.staffAppFormUpdate,
    builder: (context, controller) =>
        ApplicationFormSheet(editing: editing, scrollController: controller),
  );
  if (saved != null && context.mounted) {
    showUmoToast(
      context,
      editing == null ? l10n.staffAppCreatedToast : l10n.staffAppUpdatedToast,
    );
  }
  return saved;
}

class _Link {
  _Link(this.key, {this.platform = '', String url = ''})
    : url = TextEditingController(text: url),
      initialPlatform = platform,
      initialUrl = url;

  final int key;
  String platform;
  final String initialPlatform;
  final String initialUrl;
  final TextEditingController url;
  final FocusNode focus = FocusNode();
  bool leaving = false;

  String get platformField => 'platform:$key';
  String get urlField => 'url:$key';

  void dispose() {
    url.dispose();
    focus.dispose();
  }
}

class ApplicationFormSheet extends ConsumerStatefulWidget {
  const ApplicationFormSheet({
    super.key,
    this.editing,
    required this.scrollController,
  });

  final StaffApplication? editing;
  final ScrollController scrollController;

  @override
  ConsumerState<ApplicationFormSheet> createState() =>
      _ApplicationFormSheetState();
}

class _ApplicationFormSheetState extends ConsumerState<ApplicationFormSheet> {
  static const _name = 'name';
  static const _code = 'code';

  late final TextEditingController _nameText = TextEditingController(
    text: widget.editing?.name ?? '',
  );
  late final TextEditingController _codeText = TextEditingController(
    text: widget.editing?.code ?? '',
  );
  final _nameFocus = FocusNode();
  final _codeFocus = FocusNode();
  final _errors = FormErrors<String>(const [_name, _code]);
  late final List<_Link> _links;
  late final int _initialCount;
  int _nextKey = 0;
  bool _saving = false;

  // Read while mounted: a save that lands after the sheet closed still
  // reloads the list.
  late final ProviderContainer _container;

  bool get _isNew => widget.editing == null;

  List<_Link> get _shown => [
    for (final l in _links)
      if (!l.leaving) l,
  ];

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    final urls = widget.editing?.urls ?? const <AppLink>[];
    _links = urls.isEmpty
        ? [_Link(_nextKey++)]
        : [
            for (final u in urls)
              _Link(_nextKey++, platform: u.platform, url: u.url),
          ];
    _initialCount = _links.length;
    for (final c in [_nameText, _codeText]) {
      c.addListener(_rebuild);
    }
    for (final l in _links) {
      l.url.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _nameText.dispose();
    _codeText.dispose();
    _nameFocus.dispose();
    _codeFocus.dispose();
    for (final l in _links) {
      l.dispose();
    }
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  bool get _dirty {
    final shown = _shown;
    if (_nameText.text != (widget.editing?.name ?? '') ||
        _codeText.text != (widget.editing?.code ?? '') ||
        shown.length != _initialCount) {
      return true;
    }
    return shown.any(
      (l) => l.platform != l.initialPlatform || l.url.text != l.initialUrl,
    );
  }

  Map<String, String> _validate(AppLocalizations l10n) {
    final errors = <String, String>{};
    if (_nameText.text.trim().isEmpty) {
      errors[_name] = l10n.staffAppNameRequired;
    }
    if (_codeText.text.trim().isEmpty) {
      errors[_code] = l10n.staffAppCodeRequired;
    }
    for (final link in _shown) {
      if (link.platform.isEmpty) {
        errors[link.platformField] = l10n.staffAppPlatformRequired;
      }
      final url = link.url.text.trim();
      if (url.isEmpty) {
        errors[link.urlField] = l10n.staffAppLinkRequired;
      } else if (!_linkPattern.hasMatch(url)) {
        errors[link.urlField] = l10n.staffAppLinkInvalid;
      }
    }
    return errors;
  }

  /// Each platform goes on one link only, so once every platform in the
  /// lookup has a link there is nothing left to add.
  bool get _allPlatformsUsed {
    final list = ref.read(staffPlatformsProvider).value;
    if (list == null || list.isEmpty) return false;
    final shown = _shown;
    return list.every((p) => shown.any((l) => l.platform == p.id));
  }

  void _addLink() {
    if (_allPlatformsUsed) return;
    final link = _Link(_nextKey++);
    link.url.addListener(_rebuild);
    setState(() => _links.add(link));
  }

  void _removeLink(_Link link) {
    FocusScope.of(context).unfocus();
    setState(() => link.leaving = true);
  }

  void _linkLeft(_Link link) {
    if (!mounted) return;
    setState(() => _links.remove(link));
    link.dispose();
  }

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
    final errors = _validate(l10n);
    setState(() => _errors.tried = true);
    if (errors.isNotEmpty) {
      _errors.fail(context, errors);
      return;
    }

    final input = ApplicationInput(
      name: _nameText.text.trim(),
      code: _codeText.text.trim(),
      urls: [
        for (final l in _shown)
          AppLink(platform: l.platform, url: l.url.text.trim()),
      ],
    );
    final editing = widget.editing;
    setState(() => _saving = true);
    try {
      final repository = ref.read(staffDeviceRepositoryProvider);
      final saved = editing == null
          ? await repository.createApplication(input)
          : await repository.updateApplication(editing.id, input);
      appsChanged(_container, AppsTopic.applications);
      final route = _openRoute;
      if (route == null) return;
      if (!route.isCurrent) {
        setState(() => _saving = false);
        return;
      }
      route.navigator?.pop<StaffApplication>(
        saved ??
            StaffApplication(
              id: editing?.id ?? '',
              name: input.name,
              code: input.code,
              urls: input.urls,
            ),
      );
    } catch (error) {
      // An answer lost on the way may hide a save that landed.
      appsChanged(_container, AppsTopic.applications);
      if (!mounted || _openRoute == null) return;
      setState(() => _saving = false);
      UmoHaptic.error.play();
      showUmoToast(context, staffErrorText(l10n, error), error: true);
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
    final errors = _validate(l10n);
    final platforms = ref.watch(staffPlatformsProvider);

    Widget block(String field, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        KeyedSubtree(key: _errors.fieldKey(field), child: child),
        ?_errors.shown(field, errors[field]),
      ],
    );

    final shown = _shown;
    final allPlatformsUsed = _allPlatformsUsed;
    final cards = <Widget>[];
    for (final link in _links) {
      final index = shown.indexOf(link);
      cards.add(
        LeavingRow(
          key: ValueKey(link.key),
          leaving: link.leaving,
          onLeft: () => _linkLeft(link),
          child: _LinkCard(
            index: link.leaving ? 0 : index,
            link: link,
            canRemove: shown.length > 1 && !_saving,
            used: {
              for (final other in shown)
                if (other != link && other.platform.isNotEmpty) other.platform,
            },
            platforms: platforms,
            onRetryPlatforms: () => ref.invalidate(staffPlatformsProvider),
            enabled: !_saving,
            errors: _errors,
            platformError: errors[link.platformField],
            urlError: errors[link.urlField],
            onPlatform: (value) => setState(() => link.platform = value),
            onRemove: () => _removeLink(link),
          ),
        ),
      );
    }

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        block(
          _name,
          BigInputField(
            style: FieldStyle.solid,
            label: l10n.staffAppName,
            controller: _nameText,
            focusNode: _nameFocus,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            maxLength: _kTextMax,
            hasError: _errors.tried && errors[_name] != null,
            readOnly: _saving,
            onSubmitted: (_) => _codeFocus.requestFocus(),
          ),
        ),
        block(
          _code,
          BigInputField(
            style: FieldStyle.solid,
            label: l10n.staffAppCode,
            controller: _codeText,
            focusNode: _codeFocus,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: _kTextMax,
            hasError: _errors.tried && errors[_code] != null,
            readOnly: _saving,
            onSubmitted: (_) {
              final first = shown.isEmpty ? null : shown.first;
              if (first != null && first.url.text.isEmpty) {
                first.focus.requestFocus();
              } else {
                _codeFocus.unfocus();
              }
            },
          ),
        ),
        Semantics(
          container: true,
          label: l10n.staffAppLinks,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UmoSectionHeader(
                l10n.staffAppLinks,
                caps: true,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              for (final card in cards)
                Padding(padding: const EdgeInsets.only(top: 10), child: card),
              if (!allPlatformsUsed) ...[
                const SizedBox(height: 10),
                AddLink(
                  label: l10n.staffAppAddLink,
                  onPressed: _saving ? null : _addLink,
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final button = UmoButton(
      label: _isNew ? l10n.staffAppFormAdd : l10n.staffAppFormUpdate,
      loading: _saving,
      onPressed: _save,
    );

    return PopScope<Object?>(
      canPop: _saving || !_dirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: button,
        child: AbsorbPointer(absorbing: _saving, child: fields),
      ),
    );
  }
}

/// One link (white card, 1 pt #E4E4E7 edge, padding 12 12 12 16): the
/// "Platform" label with Remove (2+ links), the platform chips, then "Link"
/// over the URL field.
class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.index,
    required this.link,
    required this.canRemove,
    required this.used,
    required this.platforms,
    required this.onRetryPlatforms,
    required this.enabled,
    required this.errors,
    required this.platformError,
    required this.urlError,
    required this.onPlatform,
    required this.onRemove,
  });

  final int index;
  final _Link link;
  final bool canRemove;
  final Set<String> used;
  final AsyncValue<List<StaffLookup>> platforms;
  final VoidCallback onRetryPlatforms;
  final bool enabled;
  final FormErrors<String> errors;
  final String? platformError;
  final String? urlError;
  final ValueChanged<String> onPlatform;
  final VoidCallback onRemove;

  static final _label = UmoType.sectionHeader.copyWith(
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: UmoColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final n = index + 1;

    final Widget chips;
    if (platforms.hasValue) {
      final options = <ChipOption<String>>[
        for (final p in platforms.value!)
          if (!used.contains(p.id)) (value: p.id, label: p.name, icon: null),
      ];
      // A stored platform the lookup doesn't know still shows, chosen.
      if (link.platform.isNotEmpty &&
          !options.any((o) => o.value == link.platform)) {
        options.add((value: link.platform, label: link.platform, icon: null));
      }
      chips = ChipScroller<String>(
        options: options,
        value: link.platform.isEmpty ? null : link.platform,
        onChanged: enabled ? onPlatform : null,
        semanticLabel: l10n.staffAppPlatformForLinkA11y(n),
        tone: OptionChipTone.sheet,
        bleed: ChipScroller.cardBleed,
      );
    } else if (platforms.hasError) {
      chips = Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: InlineRetry(
          message: l10n.staffAppPlatformsError,
          retryLabel: l10n.tryAgain,
          onRetry: onRetryPlatforms,
        ),
      );
    } else {
      chips = const ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2),
          child: Row(
            spacing: 8,
            children: [
              Skeleton(width: 84, height: 40, radius: 20),
              Skeleton(width: 64, height: 40, radius: 20),
              Skeleton(width: 72, height: 40, radius: 20),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: UmoColors.surface,
        borderRadius: BorderRadius.circular(UmoRadius.card),
        border: Border.all(color: UmoColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Text(l10n.staffAppPlatform, style: _label),
                ),
              ),
              if (canRemove)
                RemoveButton(
                  semanticLabel: l10n.staffAppRemoveLinkA11y(n),
                  onTap: onRemove,
                ),
            ],
          ),
          const SizedBox(height: 6),
          KeyedSubtree(key: errors.fieldKey(link.platformField), child: chips),
          if (errors.shown(link.platformField, platformError) case final line?)
            Padding(padding: const EdgeInsets.only(top: 6), child: line),
          const SizedBox(height: 10),
          KeyedSubtree(
            key: errors.fieldKey(link.urlField),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                ExcludeSemantics(child: Text(l10n.staffAppLink, style: _label)),
                _UrlField(
                  controller: link.url,
                  focusNode: link.focus,
                  semanticLabel: l10n.staffAppLinkFieldA11y(n),
                  placeholder: l10n.staffAppLinkPlaceholder,
                  hasError: errors.tried && urlError != null,
                  enabled: enabled,
                ),
              ],
            ),
          ),
          if (errors.shown(link.urlField, urlError) case final line?)
            Padding(padding: const EdgeInsets.only(top: 6), child: line),
        ],
      ),
    );
  }
}

/// `.tfield` for a URL: 44 pt, radius 12, #F4F4F5 (white with a 2 pt blue
/// ring while focused, red on error), 17 pt text, the URL keyboard with no
/// capitals or corrections, Done.
class _UrlField extends StatefulWidget {
  const _UrlField({
    required this.controller,
    required this.focusNode,
    required this.semanticLabel,
    required this.placeholder,
    required this.hasError,
    required this.enabled,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String semanticLabel;
  final String placeholder;
  final bool hasError;
  final bool enabled;

  @override
  State<_UrlField> createState() => _UrlFieldState();
}

class _UrlFieldState extends State<_UrlField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final focused = widget.focusNode.hasFocus;
    final ring = widget.hasError
        ? UmoColors.danger
        : focused
        ? UmoColors.primary
        : const Color(0x00000000);
    final shape = BorderRadius.circular(UmoRadius.control);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: widget.focusNode.requestFocus,
      child: AnimatedContainer(
        duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.select,
        curve: UmoMotion.ease,
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: focused ? UmoColors.surface : UmoColors.tile,
          borderRadius: shape,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: shape,
          border: Border.all(color: ring, width: 2),
        ),
        child: Semantics(
          label: widget.semanticLabel,
          textField: true,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            keyboardType: TextInputType.url,
            textCapitalization: TextCapitalization.none,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            inputFormatters: [LengthLimitingTextInputFormatter(_kTextMax)],
            style: UmoType.body,
            cursorColor: UmoColors.primary,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
              hintText: widget.placeholder,
              hintStyle: UmoType.body.copyWith(color: UmoColors.textTertiary),
            ),
          ),
        ),
      ),
    );
  }
}
