import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/controls/stepper.dart';
import 'package:umo_bars_portal/core/widgets/fields/keyboard_bar.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/open_bottle_counter.dart';
import 'package:umo_bars_portal/features/inventory/supplier_returns/application/return_window.dart';

/// The Return window sheet: "Return window days" with a day stepper (at
/// least 1, typed or stepped), the help line and "Update return window"
/// (UPDATE only; without it the value is read-only and there is no
/// footer). Resolves to the saved days, or null when closed. A business
/// switch closes it.
Future<int?> showReturnWindowSheet(BuildContext context) =>
    showWhileSameBusiness(
      context,
      () => showUmoSheet<int>(
        context,
        title: context.l10n.returnWindowTitle,
        builder: (context, controller) =>
            _ReturnWindowBody(controller: controller),
      ),
    );

class _ReturnWindowBody extends ConsumerStatefulWidget {
  const _ReturnWindowBody({required this.controller});

  final ScrollController controller;

  @override
  ConsumerState<_ReturnWindowBody> createState() => _ReturnWindowBodyState();
}

class _ReturnWindowBodyState extends ConsumerState<_ReturnWindowBody> {
  // Around the stepper, so its number pad gets the Done bar while typed in.
  final _daysFocus = FocusNode(skipTraversal: true);
  int? _days;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _daysFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    // A number still being typed is committed (at least 1) on focus loss,
    // which the focus manager runs after this frame's microtasks.
    if (_daysFocus.hasFocus) {
      FocusManager.instance.primaryFocus?.unfocus();
      await Future<void>.delayed(Duration.zero);
      if (!mounted || _saving) return;
    }
    final days = _days ?? ref.read(returnWindowProvider).value;
    if (days == null) return;
    final l10n = context.l10n;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await ref.read(returnWindowProvider.notifier).save(days);
      if (mounted) Navigator.of(context).pop(saved);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = isOfflineError(error)
            ? l10n.formOfflineNotSaved
            : error is BadRequestException || error is ValidationException
            ? (error as ApiException).message
            : l10n.formCouldntSave;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final window = ref.watch(returnWindowProvider);
    final canUpdate =
        ref.watch(allowsProvider(InventoryGates.returnWindowUpdate)) == true;
    final loaded = window.value;
    final days = _days ?? loaded;

    Widget stepper;
    if (days == null) {
      stepper = Semantics(
        label: l10n.returnWindowDays,
        child: const Skeleton(
          width: 120,
          height: 40,
          radius: UmoRadius.control,
        ),
      );
    } else if (canUpdate) {
      stepper = Focus(
        focusNode: _daysFocus,
        canRequestFocus: false,
        includeSemantics: false,
        child: UmoStepper(
          value: days,
          min: 1,
          enabled: !_saving,
          valueLabel: l10n.returnWindowDays,
          decreaseLabel: l10n.returnWindowFewer,
          increaseLabel: l10n.returnWindowMore,
          onChanged: (value) => setState(() {
            _days = value;
            _error = null;
          }),
        ),
      );
    } else {
      stepper = Text(
        '$days',
        style: UmoType.bodySemibold.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    }

    // A 1 pt #E4E4E7 ring inside the card's edge, no shadow (board).
    final card = Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      decoration: BoxDecoration(
        color: UmoColors.surface,
        borderRadius: BorderRadius.circular(UmoRadius.card),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(UmoRadius.card),
        border: Border.all(color: UmoColors.hairline),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Text(l10n.returnWindowDays, style: UmoType.body),
                Text(l10n.returnWindowRule, style: UmoType.hint),
              ],
            ),
          ),
          stepper,
        ],
      ),
    );

    final failed = loaded == null && window.hasError && !window.isLoading;
    final error = _error;
    return KeyboardBarHost.sheet(
      bars: {_daysFocus: const KeyboardBar()},
      child: UmoSheetBody(
        controller: widget.controller,
        footer: canUpdate
            ? UmoButton(
                label: l10n.returnWindowSave,
                loading: _saving,
                onPressed: days == null ? null : _save,
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                card,
                if (failed)
                  InlineRetry(
                    message: l10n.listRefreshFailedLead,
                    retryLabel: l10n.tryAgain,
                    onRetry: () => ref.invalidate(returnWindowProvider),
                  ),
                ?(error == null ? null : InlineError(error)),
              ],
            ),
            InventoryHelpLine(
              text: l10n.returnWindowHelp,
              icon: Symbols.info_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
