import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/business_day/business_day_provider.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/dates.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/date_picker_sheet.dart';
import 'package:umo_bars_portal/core/widgets/fields/picker_field.dart';
import 'package:umo_bars_portal/core/widgets/form/form_errors.dart';
import 'package:umo_bars_portal/core/widgets/form/form_scaffold.dart';
import 'package:umo_bars_portal/core/widgets/form/line_list.dart';
import 'package:umo_bars_portal/core/widgets/info_card.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/features/inventory/movements/application/movement_forms.dart';
import 'package:umo_bars_portal/features/inventory/movements/data/movement_requests.dart';
import 'package:umo_bars_portal/features/inventory/shared/application/product_selection.dart';
import 'package:umo_bars_portal/features/inventory/shared/domain/movement_kind.dart';
import 'package:umo_bars_portal/features/inventory/shared/presentation/product_selection_picker.dart';

final _tabular = [const FontFeature.tabularFigures()];

/// An entry card (Canvas 4 StockCount / Removal): white, radius 20, padding
/// 12 12 14 16, its children 12 pt apart. [flagged] (the card a server
/// refusal names) swaps the shadow for the 1.5 pt #FCA5A5 ring in 150 ms.
class MovementEntryFrame extends StatelessWidget {
  const MovementEntryFrame({
    super.key,
    required this.children,
    this.flagged = false,
  });

  final List<Widget> children;
  final bool flagged;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(UmoRadius.card);
    return AnimatedContainer(
      duration: UmoMotion.reduced(context) ? Duration.zero : UmoMotion.select,
      curve: UmoMotion.ease,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
      decoration: BoxDecoration(
        color: UmoColors.surface,
        borderRadius: radius,
        boxShadow: flagged ? const [] : UmoShadow.card,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: flagged ? UmoColors.errorCardRing : const Color(0x00FCA5A5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: children,
      ),
    );
  }
}

/// The card's head: the name 17/22 600 (wraps) over the 14/19 tabular
/// [sub] line ("System quantity 9 pc", "In stock 86 pc"; red on a flagged
/// card), and the raised light-red remove square 2 pt higher.
class MovementEntryHead extends StatelessWidget {
  const MovementEntryHead({
    super.key,
    required this.name,
    required this.sub,
    required this.onRemove,
    this.subColor,
  });

  final String name;
  final String sub;
  final VoidCallback? onRemove;
  final Color? subColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(name, style: UmoType.bodySemibold),
              Text(
                sub,
                style: UmoType.hint.copyWith(
                  fontFeatures: _tabular,
                  color: subColor,
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -2),
          child: RemoveButton(
            semanticLabel: context.l10n.removeNameA11y(name),
            onTap: onRemove,
          ),
        ),
      ],
    );
  }
}

/// A 17/22 [title] over its 13/18 #52525B [note], with the [control]
/// (a stepper) at the right, 12 pt apart.
class MovementControlRow extends StatelessWidget {
  const MovementControlRow({
    super.key,
    required this.title,
    required this.note,
    required this.control,
  });

  final String title;
  final String note;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final titleNote = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        WholeWordsText(title, style: UmoType.body),
        Text(note, style: UmoType.hint.copyWith(fontSize: 13, height: 18 / 13)),
      ],
    );
    // Largest text sizes: the stepper drops under the words so they wrap
    // between words, never inside one.
    if (umoLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [titleNote, control],
      );
    }
    return Row(
      spacing: 12,
      children: [
        Expanded(child: titleNote),
        control,
      ],
    );
  }
}

/// The ".tlink" "+ Add entry" (15/20 600 blue, add 20), its left edge on
/// the content edge.
class AddEntryLink extends StatelessWidget {
  const AddEntryLink({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return UmoTextButton(
      label: context.l10n.movAddEntry,
      icon: Symbols.add_rounded,
      fontSize: 15,
      padding: const EdgeInsetsDirectional.only(end: 8),
      onPressed: onPressed,
    );
  }
}

/// "Total entries: 2", 15/20 #52525B tabular.
class TotalEntries extends StatelessWidget {
  const TotalEntries({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Text(
    context.l10n.movTotalEntries(count),
    style: UmoType.meta.copyWith(fontFeatures: _tabular),
  );
}

/// What New stock adjustment and the three removal forms share: the date
/// card (business date T, no future), the entries with Canvas 9's list
/// motion, "Add entry" through the product selection picker (each product
/// once), the server's refusal card under the date, validation on Save,
/// and the bulk POST (never retried) with the unknown-outcome copy. A save
/// lands on the kind's list (the form slides down to its opener) with the
/// kind's toast; the list, Products and Home's bell refresh.
abstract class MovementFormState<W extends ConsumerStatefulWidget, E>
    extends ConsumerState<W> {
  MovementKind get kind;
  ProductPickerPurpose get purpose;

  String idOf(E entry);
  String keyOf(E entry);
  E startEntry(SelectedProduct pick);
  Map<String, Object?> payload(E entry, DateTime date);

  /// The cards' own errors once Save was tried (count reasons), keyed by
  /// the field ids the cards put under [errors].
  Map<String, String> entryErrors() => const {};

  /// After the field errors pass: false stops the save (count open
  /// bottles); it says why itself.
  bool checkBeforeSave() => true;

  /// The cards the refusal names (removals: "Insufficient stock for …").
  Set<String> flaggedFor(String? insufficientFor) => const {};

  Widget buildCard(BuildContext context, E entry, int index);

  /// Under the cards: "Add entry" and "Total entries".
  Widget buildFooter(BuildContext context);

  String cta(int count);

  List<E> entries = const [];
  bool saving = false;
  String? serverError;
  Set<String> flagged = const {};
  final errors = FormErrors<String>(const []);
  final scroll = ScrollController();
  Period? _date;
  bool _picking = false;

  static const entriesField = 'entries';

  @override
  void initState() {
    super.initState();
    // Read once per opening (with the system quantities), dropped on close.
    ref.listenManual(productSelectionProvider, (_, _) {});
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  /// The picked day, else the business date T.
  Period? dateFor(DateTime? today) =>
      _date ?? (today == null ? null : Period.today(today));

  /// Any change to an entry or the date clears the refusal card and ring.
  void _clearRefusal() {
    serverError = null;
    flagged = const {};
  }

  void updateEntry(E next) => setState(() {
    _clearRefusal();
    entries = [for (final e in entries) idOf(e) == idOf(next) ? next : e];
  });

  void removeEntry(E entry) => setState(() {
    _clearRefusal();
    entries = [
      for (final e in entries)
        if (idOf(e) != idOf(entry)) e,
    ];
  });

  Future<void> addEntry() async {
    if (_picking || saving) return;
    _picking = true;
    try {
      final pick = await showProductSelectionPicker(
        context,
        purpose: purpose,
        exclude: {for (final e in entries) keyOf(e)},
      );
      if (pick == null || !mounted) return;
      if (entries.any((e) => keyOf(e) == pick.key)) return;
      setState(() {
        _clearRefusal();
        entries = [...entries, startEntry(pick)];
      });
      _revealEnd();
    } finally {
      _picking = false;
    }
  }

  /// Brings the new card (the last one) into view once it has opened.
  void _revealEnd() {
    final reduced = UmoMotion.reduced(context);
    unawaited(
      Future<void>.delayed(reduced ? Duration.zero : UmoMotion.expand, () {
        if (!mounted || !scroll.hasClients) return;
        final end = scroll.position.maxScrollExtent;
        if (reduced) {
          scroll.jumpTo(end);
        } else {
          unawaited(
            scroll.animateTo(
              end,
              duration: UmoMotion.push,
              curve: UmoMotion.ease,
            ),
          );
        }
      }),
    );
  }

  Future<void> pickDate() async {
    final today = ref.read(businessDateProvider);
    if (today == null || saving) return;
    final current = dateFor(today);
    final picked = await showDatePickerSheet(
      context,
      current: current,
      today: today,
      mode: UmoDatePickerMode.single,
      title: context.l10n.movFormDate,
      presets: PeriodPreset.oneDate,
    );
    if (!mounted || picked == null || picked == current) return;
    setState(() {
      _clearRefusal();
      _date = picked;
    });
  }

  Map<String, String> _errors() {
    final l10n = context.l10n;
    return {
      if (entries.isEmpty) entriesField: l10n.atLeastOneItem,
      ...entryErrors(),
    };
  }

  Future<void> save() async {
    if (saving) return;
    FocusScope.of(context).unfocus();
    setState(() => errors.tried = true);
    final failed = _errors();
    if (failed.isNotEmpty) return errors.fail(context, failed);
    if (!checkBeforeSave()) return;
    final day = dateFor(ref.read(businessDateProvider))?.from;
    if (day == null) return;

    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final body = [for (final e in entries) payload(e, day)];
    setState(() {
      saving = true;
      _clearRefusal();
    });
    final result = await saveMovements(
      container.read(movementRepositoryProvider),
      kind,
      body,
    );

    if (result is MovementSaved) {
      movementsChanged(container, kind);
      final toastContext = mounted
          ? context
          : _rootOverlayEntryContext(rootNavigator);
      if (toastContext != null && toastContext.mounted) {
        showUmoToast(toastContext, kind.savedToast(l10n));
      }
      // Navigator.pop skips the discard prompt.
      if (mounted) Navigator.of(context).pop();
      return;
    }
    if (result is MovementUnknown) movementsChanged(container, kind);
    if (!mounted) return;
    unawaited(UmoHaptic.error.play());
    setState(() {
      saving = false;
      serverError = switch (result) {
        MovementRefused(:final message) => l10n.formNothingSaved(
          _sentence(message),
        ),
        MovementOffline() => l10n.formOfflineNotSaved,
        MovementUnknown() => l10n.formUnknownOutcome,
        _ => l10n.formCouldntSave,
      };
      flagged = result is MovementRefused
          ? flaggedFor(result.insufficientFor)
          : const {};
    });
    if (scroll.hasClients) {
      final reduced = UmoMotion.reduced(context);
      if (reduced) {
        scroll.jumpTo(0);
      } else {
        unawaited(
          scroll.animateTo(0, duration: UmoMotion.push, curve: UmoMotion.ease),
        );
      }
    }
  }

  /// "Back to {opener}" when the opener names itself through the route's
  /// `extra` (the hub: Inventory), else back to the kind's list.
  String _backLabel(AppLocalizations l10n) {
    Object? extra;
    try {
      extra = GoRouterState.of(context).extra;
    } catch (_) {}
    if (extra is String && extra.trim().isNotEmpty) return l10n.backTo(extra);
    return kind.formBack(l10n);
  }

  /// A context inside one of the root overlay's entries, as [showUmoToast]
  /// needs once the form has closed (a business switch popped it): the
  /// Navigator's own context sits above its Overlay.
  static BuildContext? _rootOverlayEntryContext(NavigatorState navigator) {
    final overlay = navigator.mounted ? navigator.overlay : null;
    if (overlay == null || !overlay.mounted) return null;
    BuildContext? inside;
    void visit(Element element) {
      if (inside != null) return;
      if (Overlay.maybeOf(element) != null) {
        inside = element;
      } else {
        element.visitChildElements(visit);
      }
    }

    overlay.context.visitChildElements(visit);
    return inside;
  }

  /// The server words its refusals without a full stop ("… Requested: 9");
  /// the card adds one before " Nothing was saved.".
  static String _sentence(String message) =>
      RegExp(r'[.!?]$').hasMatch(message) ? message : '$message.';

  /// "At least one item is required." under the footer, once Save was
  /// tried with no entries.
  Widget? entriesError() => errors.shown(
    entriesField,
    entries.isEmpty ? _errors()[entriesField] : null,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(businessDateProvider);
    final date = dateFor(today);
    final dates = UmoDateFormat(
      l10n,
      currentYear: today?.year ?? DateTime.now().year,
    );
    final error = serverError;
    return FullScreenFormScaffold(
      title: kind.formTitle(l10n),
      subtitle: kind.formSubtitle(l10n),
      backLabel: _backLabel(l10n),
      spacing: 18,
      controller: scroll,
      dirty: entries.isNotEmpty,
      saving: saving,
      bottomBar: UmoButton(
        label: cta(entries.length),
        loading: saving,
        onPressed: () => unawaited(save()),
      ),
      children: [
        PickerField(
          icon: Symbols.calendar_today_rounded,
          label: l10n.movFormDate,
          value: date?.label(dates),
          onTap: saving || today == null ? null : () => unawaited(pickDate()),
        ),
        FormReveal(
          visible: error != null,
          child: InfoCard(
            key: ValueKey(error),
            icon: Symbols.error_rounded,
            text: error ?? '',
            tone: InfoCardTone.error,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LineList<E>(
              items: entries,
              keyOf: idOf,
              gap: 18,
              itemBuilder: buildCard,
            ),
            // The tlink's 48 pt box starts 2 pt above its drawing.
            AnimatedContainer(
              duration: UmoMotion.reduced(context)
                  ? Duration.zero
                  : UmoMotion.close,
              curve: UmoMotion.ease,
              height: entries.isEmpty ? 0 : 16,
            ),
            KeyedSubtree(
              key: errors.fieldKey(entriesField),
              child: buildFooter(context),
            ),
            ?entriesError(),
          ],
        ),
      ],
    );
  }
}
