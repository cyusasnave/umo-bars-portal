import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/selection_card.dart';
import 'package:umo_bars_portal/core/widgets/fields/big_input_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/message_sheet.dart';
import 'package:umo_bars_portal/core/widgets/passcode/passcode_sheet.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/application/categories.dart';
import 'package:umo_bars_portal/features/inventory/product_setup/data/category_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/data/product_models.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';

/// The labels, icon and chip of a category type (Canvas 4 typeMap).
extension CategoryTypeLabels on CategoryType {
  String label(AppLocalizations l10n) => switch (this) {
    CategoryType.standard => l10n.categoryTypeStandard,
    CategoryType.service => l10n.categoryTypeService,
    CategoryType.otherIncome => l10n.categoryTypeOtherIncome,
  };

  String title(AppLocalizations l10n) => switch (this) {
    CategoryType.standard => l10n.productKindStock,
    CategoryType.service => l10n.productKindMadeToOrder,
    CategoryType.otherIncome => l10n.categoryTitleNotASale,
  };

  String description(AppLocalizations l10n) => switch (this) {
    CategoryType.standard => l10n.categoryHintStandard,
    CategoryType.service => l10n.categoryHintService,
    CategoryType.otherIncome => l10n.categoryHintOtherIncome,
  };

  IconData get icon => switch (this) {
    CategoryType.standard => Symbols.inventory_2_rounded,
    CategoryType.service => Symbols.restaurant_rounded,
    CategoryType.otherIncome => Symbols.payments_rounded,
  };

  ChipTone get chipTone => switch (this) {
    CategoryType.standard => ChipTone.info,
    CategoryType.service => ChipTone.successSoft,
    CategoryType.otherIncome => ChipTone.muted,
  };
}

/// What a finished category flow did, for the toast and the list.
enum CategoryChange { added, updated, deleted }

typedef CategoryFlowResult = ({CategoryChange change, String name});

typedef _Draft = ({String name, CategoryType type});

sealed class _Step {
  const _Step(this.draft);

  final _Draft draft;
}

final class _FormStep extends _Step {
  const _FormStep(super.draft);
}

final class _PasscodeStep extends _Step {
  const _PasscodeStep(super.draft);
}

final class _BlockedStep extends _Step {
  const _BlockedStep(super.draft, {this.count, this.message});

  final int? count;
  final String? message;
}

/// Closes the form sheet: saved, or on to the passcode.
sealed class _FormOutcome {
  const _FormOutcome();
}

final class _Saved extends _FormOutcome {
  const _Saved(this.name);

  final String name;
}

final class _AskDelete extends _FormOutcome {
  const _AskDelete(this.draft);

  final _Draft draft;
}

/// The passcode sheet's result: deleted, or handed off to "Can't delete".
sealed class _DeleteOutcome {
  const _DeleteOutcome();
}

final class _Deleted extends _DeleteOutcome {
  const _Deleted();
}

final class _Blocked extends _DeleteOutcome {
  const _Blocked(this.count, this.message);

  final int? count;
  final String? message;
}

/// Add category ([category] null) or Update category, then for Update the
/// passcode delete and, when the category still holds products, the
/// "Can't delete" sheet (one sheet at a time). [categories] is the loaded
/// list, for the duplicate-name check. [onSeeProducts] (null over the
/// product form) is the "Can't delete" sheet's "See products".
///
/// Saves and deletes refresh the categories ([categoriesChanged]); the
/// caller shows the toast from the result.
Future<CategoryFlowResult?> runCategoryFlow(
  BuildContext context, {
  required WidgetRef ref,
  required List<InventoryCategory> categories,
  required bool canSave,
  required bool canDelete,
  InventoryCategory? category,
  void Function(String categoryName)? onSeeProducts,
}) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final initial = (
    name: category?.name ?? '',
    type: category == null ? CategoryType.standard : categoryTypeOf(category),
  );
  return runSheetFlow<_Step, CategoryFlowResult>(
    context,
    initial: _FormStep(initial),
    step: (step) async {
      switch (step) {
        case _FormStep(:final draft):
          final outcome = await showWhileSameBusiness<_FormOutcome>(
            context,
            () => showUmoSheet<_FormOutcome>(
              context,
              title: category == null ? l10n.categoryAdd : l10n.categoryUpdate,
              builder: (context, controller) => _CategorySheet(
                scrollController: controller,
                container: container,
                category: category,
                categories: categories,
                draft: draft,
                canSave: canSave,
                canDelete: canDelete,
              ),
            ),
          );
          return switch (outcome) {
            _Saved(:final name) => SheetStep.done((
              change: category == null
                  ? CategoryChange.added
                  : CategoryChange.updated,
              name: name,
            )),
            _AskDelete(:final draft) => SheetStep.next(_PasscodeStep(draft)),
            null => const SheetStep.done(),
          };
        case _PasscodeStep(:final draft):
          if (!context.mounted) return const SheetStep.done();
          final outcome = await _confirmDelete(context, ref, category!);
          return switch (outcome) {
            _Deleted() => SheetStep.done((
              change: CategoryChange.deleted,
              name: category.name,
            )),
            _Blocked(:final count, :final message) => SheetStep.next(
              _BlockedStep(draft, count: count, message: message),
            ),
            // Cancel: back to the Update sheet with its draft.
            null => SheetStep.next(_FormStep(draft)),
          };
        case _BlockedStep(:final count, :final message):
          if (!context.mounted) return const SheetStep.done();
          final name = category!.name;
          final seeProducts = onSeeProducts;
          final pick = await showUmoMessageSheet<bool>(
            context,
            tone: MessageTone.blocked,
            title: l10n.categoryCantDeleteTitle(name),
            body: count != null
                ? l10n.categoryCantDeleteBody(name, count)
                : (message ?? l10n.formCouldntSave),
            primary: seeProducts == null
                ? (label: l10n.close, value: false)
                : (label: l10n.categorySeeProducts, value: true),
            secondary: seeProducts == null
                ? null
                : (label: l10n.close, value: false),
          );
          if (pick == true) seeProducts?.call(name);
          return const SheetStep.done();
      }
    },
  );
}

/// "Delete {name}?" on the passcode keypad; DELETE runs in the same sheet
/// under "Deleting". A 409 hands off to the "Can't delete" sheet with the
/// server's count (critic 54).
Future<_DeleteOutcome?> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  InventoryCategory category,
) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final repository = container.read(categoryRepositoryProvider);
  return showWhileSameBusiness<_DeleteOutcome>(
    context,
    () => showPasscodeSheet<_DeleteOutcome>(
      context,
      title: l10n.deleteNameTitle(category.name),
      subtitle: l10n.categoryDeleteBody,
      onSubmit: (passcode) => verifyPasscodeThen<_DeleteOutcome>(
        ref,
        passcode,
        busyLabel: l10n.deleting,
        () async {
          try {
            await repository.delete(category.id);
            categoriesChanged(container);
            return const PasscodeCheck.accepted(_Deleted());
          } catch (error) {
            if (isOfflineError(error)) {
              return PasscodeCheck.offline(l10n.categoryDeleteOffline);
            }
            final message = error is ApiException ? error.message : null;
            if (error is ConflictException) {
              return PasscodeCheck.handOff(
                _Blocked(stillHoldsCount(message), message),
              );
            }
            if (error is NotFoundException) {
              // Deleted elsewhere: it is gone either way.
              categoriesChanged(container);
              return const PasscodeCheck.accepted(_Deleted());
            }
            return PasscodeCheck.failed(
              error is ServerException ? null : message,
            );
          }
        },
      ),
    ),
  );
}

class _CategorySheet extends ConsumerStatefulWidget {
  const _CategorySheet({
    required this.scrollController,
    required this.container,
    required this.category,
    required this.categories,
    required this.draft,
    required this.canSave,
    required this.canDelete,
  });

  final ScrollController scrollController;
  final ProviderContainer container;
  final InventoryCategory? category;
  final List<InventoryCategory> categories;
  final _Draft draft;
  final bool canSave;
  final bool canDelete;

  @override
  ConsumerState<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<_CategorySheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.name,
  );
  late CategoryType _type = widget.draft.type;

  bool _tried = false;
  bool _saving = false;
  bool _serverNameTaken = false;
  String? _typeError;
  ({String? lead, String body})? _notice;

  bool get _isNew => widget.category == null;

  /// With DELETE but not UPDATE an Update sheet only offers Delete.
  bool get _editable => _isNew || widget.canSave;

  CategoryType? get _savedType =>
      widget.category == null ? null : categoryTypeOf(widget.category!);

  @override
  void initState() {
    super.initState();
    _name.addListener(_nameEdited);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _nameEdited() {
    if (!mounted) return;
    setState(() {
      _serverNameTaken = false;
      _notice = null;
    });
  }

  bool get _dirty =>
      _name.text != (widget.category?.name ?? '') ||
      _type != (_savedType ?? CategoryType.standard);

  bool _locked(CategoryType t) {
    final saved = _savedType;
    if (saved == null) return false;
    if (saved == CategoryType.otherIncome) return t != CategoryType.otherIncome;
    return t == CategoryType.otherIncome;
  }

  String? _nameError(AppLocalizations l10n) {
    final name = _name.text.trim();
    if (name.isEmpty) return l10n.categoryNameRequired;
    if (_serverNameTaken ||
        categoryNameTaken(
          widget.categories,
          name,
          exceptId: widget.category?.id,
        )) {
      return l10n.categoryNameTaken;
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_editable) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    setState(() {
      _tried = true;
      _notice = null;
      _typeError = null;
    });
    if (_nameError(l10n) != null) {
      unawaited(UmoHaptic.error.play());
      return;
    }
    final name = _name.text.trim();
    final category = widget.category;
    final container = widget.container;
    setState(() => _saving = true);
    try {
      final repository = container.read(categoryRepositoryProvider);
      if (category == null) {
        await repository.create(name, _type);
      } else {
        await repository.update(category.id, name, _type);
      }
      categoriesChanged(container);
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route != null && route.isCurrent) {
        Navigator.of(context).pop<_FormOutcome>(_Saved(name));
      }
    } catch (error) {
      final failure = categorySaveFailureOf(error);
      // A lost answer may still have saved it.
      if (failure is CategoryUnknownOutcome) categoriesChanged(container);
      if (!mounted) return;
      unawaited(UmoHaptic.error.play());
      setState(() {
        _saving = false;
        switch (failure) {
          case CategoryNameTaken():
            _serverNameTaken = true;
          case CategoryTypeRefused(:final message):
            _typeError = message;
          case CategoryOffline():
            _notice = (
              lead: l10n.setupSaveFailedLead,
              body: l10n.setupSaveFailedBody,
            );
          case CategoryUnknownOutcome():
            _notice = (lead: null, body: l10n.formUnknownOutcome);
          case CategoryRefused(:final message):
            _notice = (
              lead: null,
              body: message == null
                  ? l10n.formCouldntSave
                  : l10n.formNothingSaved(message),
            );
        }
      });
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

  void _askDelete() {
    if (_saving) return;
    Navigator.of(context)
        .pop<_FormOutcome>(_AskDelete((name: _name.text, type: _type)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nameError = _tried ? _nameError(l10n) : null;
    final saved = _savedType;
    final lockText = switch (saved) {
      null => null,
      CategoryType.otherIncome => l10n.categoryOtherIncomeLocked,
      _ => l10n.categoryProductLocked,
    };

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            BigInputField(
              style: FieldStyle.solid,
              label: l10n.categoryName,
              controller: _name,
              placeholder: l10n.categoryNamePlaceholder,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              autofocus: _isNew,
              enabled: _editable,
              readOnly: _saving,
              maxLength: 255,
              hasError: nameError != null,
              onSubmitted: (_) => unawaited(_save()),
            ),
            if (nameError != null) InlineError(nameError),
          ],
        ),
        Semantics(
          container: true,
          explicitChildNodes: true,
          label: l10n.categoryType,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              FormSectionHeader(
                title: l10n.categoryType,
                subtitle: l10n.categoryTypeHint,
              ),
              SelectionCardGroup(
                semanticLabel: l10n.categoryType,
                children: [
                  for (final t in CategoryType.values)
                    SelectionCard(
                      icon: t.icon,
                      title: l10n.categoryTypeLine(
                        t.label(l10n),
                        t.title(l10n),
                      ),
                      subtitle: t.description(l10n),
                      selected: _type == t,
                      enabled: _editable && !_locked(t),
                      onTap: () => setState(() {
                        _type = t;
                        _typeError = null;
                        _notice = null;
                      }),
                    ),
                ],
              ),
              if (lockText != null)
                InventoryHelpLine(text: lockText, icon: Symbols.lock_rounded),
              if (_typeError case final message?) InlineError(message),
            ],
          ),
        ),
        if (_notice case final notice?)
          InlineErrorReveal(
            key: ValueKey(notice),
            child: InlineNotice(lead: notice.lead, body: notice.body),
          ),
      ],
    );

    final footer = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        if (_editable)
          UmoButton(
            label: _isNew ? l10n.categoryAdd : l10n.saveChanges,
            loading: _saving,
            onPressed: _save,
          ),
        if (!_isNew && widget.canDelete)
          UmoDestructiveLink(
            label: l10n.categoryDelete,
            icon: Symbols.delete_rounded,
            onPressed: _askDelete,
          ),
      ],
    );

    return PopScope<Object?>(
      canPop: _saving || !_dirty,
      onPopInvokedWithResult: _onPopInvoked,
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: footer,
        child: body,
      ),
    );
  }
}
