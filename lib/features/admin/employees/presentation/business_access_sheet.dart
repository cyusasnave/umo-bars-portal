import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/controls/access_card.dart';
import 'package:umo_bars_portal/core/widgets/form/inline_error.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/sheet_guards.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/shared/application/admin_providers.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';
import 'package:umo_bars_portal/features/admin/shared/domain/admin_errors.dart';

/// Manage business access (Canvas 7 EmpManage): a white sheet listing the
/// viewer's businesses, each an [AccessCard]. Businesses the employee
/// already has are fixed "Has access" (access is add-only); ticking another
/// one reads "Will get access". Save changes sends only the new picks
/// (POST /administration/business/user/{id}) and is off until there is
/// one.
///
/// On a save the sheet closes, the toast "Business assignments updated
/// successfully." shows over [context], and it resolves to true; closing
/// it otherwise drops the picks and resolves to null. A business switch
/// closes it unsaved.
Future<bool?> showBusinessAccessSheet(
  BuildContext context,
  WidgetRef ref, {
  required String employeeId,
  required String employeeName,
}) async {
  final l10n = context.l10n;
  final saved = await showWhileSameBusiness<bool>(
    context,
    () => showUmoSheet<bool>(
      context,
      title: l10n.empManageAccess,
      builder: (context, controller) => _BusinessAccessSheet(
        employeeId: employeeId,
        employeeName: employeeName,
        scrollController: controller,
      ),
    ),
  );
  if (saved == true && context.mounted) {
    showUmoToast(context, l10n.empAccessSaved);
  }
  return saved;
}

class _BusinessAccessSheet extends ConsumerStatefulWidget {
  const _BusinessAccessSheet({
    required this.employeeId,
    required this.employeeName,
    required this.scrollController,
  });

  final String employeeId;
  final String employeeName;
  final ScrollController scrollController;

  @override
  ConsumerState<_BusinessAccessSheet> createState() =>
      _BusinessAccessSheetState();
}

class _BusinessAccessSheetState extends ConsumerState<_BusinessAccessSheet> {
  /// Newly ticked business ids; empty at each opening.
  final _picked = <String>{};
  bool _saving = false;
  String? _notice;

  List<String> _newIds(List<BusinessSummary> mine, Set<String> had) => [
    for (final business in mine)
      if (_picked.contains(business.id) && !had.contains(business.id))
        business.id,
  ];

  void _toggle(String id, bool on) {
    setState(() {
      on ? _picked.add(id) : _picked.remove(id);
      _notice = null;
    });
  }

  Future<void> _save(List<String> ids) async {
    if (_saving || ids.isEmpty) return;
    final l10n = context.l10n;
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() {
      _saving = true;
      _notice = null;
    });
    try {
      await container
          .read(adminRepositoryProvider)
          .assignBusinesses(widget.employeeId, ids);
    } catch (error) {
      if (!mounted) return;
      unawaited(UmoHaptic.error.play());
      setState(() {
        _saving = false;
        _notice = isOfflineError(error)
            ? l10n.formOfflineNotSaved
            : adminErrorText(l10n, error, fallback: l10n.empAccessSaveFailed);
      });
      return;
    }
    container.invalidate(employeeBusinessesProvider(widget.employeeId));
    unawaited(UmoHaptic.success.play());
    if (mounted) Navigator.of(context).pop(true);
  }

  void _retry(AsyncValue<Object?> mine, AsyncValue<Object?> theirs) {
    if (mine.hasError) ref.invalidate(myBusinessesProvider);
    if (theirs.hasError) {
      ref.invalidate(employeeBusinessesProvider(widget.employeeId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = ref.watch(myBusinessesProvider);
    final theirs = ref.watch(employeeBusinessesProvider(widget.employeeId));
    final myList = mine.value;
    final had = theirs.value?.map((b) => b.id).toSet();
    final failed = [
      mine,
      theirs,
    ].where((v) => !v.hasValue && v.hasError && !v.isLoading).firstOrNull;

    final Widget content;
    if (failed != null) {
      content = InlineRetry(
        message: isOfflineError(failed.error)
            ? l10n.noConnectionTitle
            : l10n.empAccessLoadError,
        retryLabel: l10n.tryAgain,
        onRetry: () => _retry(mine, theirs),
      );
    } else if (myList == null || had == null) {
      content = Semantics(
        label: l10n.empAccessLoadingA11y,
        child: const ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Skeleton(height: 66, radius: 16),
              Skeleton(height: 66, radius: 16),
              Skeleton(height: 66, radius: 16),
            ],
          ),
        ),
      );
    } else if (myList.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.only(top: 12),
        child: StateCard(
          bare: true,
          variant: StateCardVariant.list,
          icon: Symbols.domain_rounded,
          title: l10n.empAccessNoneTitle,
          body: l10n.empAccessNoneBody,
        ),
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (final business in myList)
            AccessCard(
              key: ValueKey(business.id),
              title: business.name,
              subtitle: had.contains(business.id)
                  ? l10n.empHasAccess
                  : _picked.contains(business.id)
                  ? l10n.empWillGetAccess
                  : l10n.empTapToGive,
              checked: _picked.contains(business.id),
              fixed: had.contains(business.id),
              enabled: !_saving,
              onChanged: (on) => _toggle(business.id, on),
            ),
        ],
      );
    }

    final ids = myList == null || had == null
        ? const <String>[]
        : _newIds(myList, had);
    final notice = _notice;
    final footer = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (notice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InlineErrorReveal(
              key: ValueKey(notice),
              child: Semantics(
                liveRegion: true,
                child: InlineNotice(body: notice),
              ),
            ),
          ),
        UmoButton(
          label: l10n.empAccessSave,
          loading: _saving,
          loadingLabel: l10n.saving,
          onPressed: ids.isEmpty ? null : () => _save(ids),
        ),
      ],
    );

    return PopScope<Object?>(
      canPop: !_saving,
      child: UmoSheetBody(
        controller: widget.scrollController,
        footer: footer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(widget.employeeName, style: UmoType.meta),
            ),
            content,
          ],
        ),
      ),
    );
  }
}
