import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/passcode/confirm_action.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/record_sheet.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/staff/apps/application/apps_providers.dart';
import 'package:umo_bars_portal/features/staff/apps/presentation/application_form_sheet.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_error_text.dart';
import 'package:url_launcher/url_launcher.dart';

enum _AppAction { versions, edit, delete }

typedef _Picked = ({_AppAction action, StaffApplication app});

sealed class _Step {
  const _Step(this.app);
  final StaffApplication app;
}

final class _Details extends _Step {
  const _Details(super.app);
}

final class _Edit extends _Step {
  const _Edit(super.app);
}

final class _Delete extends _Step {
  const _Delete(super.app);
}

/// How the application flow ended.
sealed class AppFlowEnd {
  const AppFlowEnd();
}

/// Versions was chosen: push the versions screen for [app].
final class AppFlowVersions extends AppFlowEnd {
  const AppFlowVersions(this.app);
  final StaffApplication app;
}

/// [app] is gone: deleted here ([deleted]) or already gone.
final class AppFlowRemoved extends AppFlowEnd {
  const AppFlowRemoved(this.app, {required this.deleted});
  final StaffApplication app;
  final bool deleted;
}

/// Application sheet → Update application or Delete application, one sheet
/// at a time. A save comes back to the sheet with the new values
/// ([onSaved] shows them in the list at once); Close on the form or Cancel
/// on the passcode brings the sheet back.
Future<AppFlowEnd?> runApplicationFlow(
  BuildContext context,
  WidgetRef ref,
  StaffApplication app, {
  ValueChanged<StaffApplication>? onSaved,
}) {
  final l10n = context.l10n;
  return runSheetFlow<_Step, AppFlowEnd>(
    context,
    initial: _Details(app),
    step: (step) async {
      if (!context.mounted) return const SheetStep.done();
      switch (step) {
        case _Details(:final app):
          final picked = await _showApplicationSheet(context, app);
          return switch (picked) {
            (action: _AppAction.versions, :final app) => SheetStep.done(
              AppFlowVersions(app),
            ),
            (action: _AppAction.edit, :final app) => SheetStep.next(_Edit(app)),
            (action: _AppAction.delete, :final app) => SheetStep.next(
              _Delete(app),
            ),
            null => const SheetStep.done(),
          };
        case _Edit(:final app):
          final saved = await showApplicationFormSheet(context, editing: app);
          if (saved == null) return SheetStep.next(_Details(app));
          onSaved?.call(saved);
          return SheetStep.next(_Details(saved));
        case _Delete(:final app):
          final run = await runWithPasscode<void>(
            context,
            ref,
            title: l10n.deleteNameTitle(app.name),
            message: l10n.staffPasscodeCantUndo,
            busyLabel: l10n.deleting,
            offlineMessage: l10n.staffOfflineNothingDeleted,
            goneMessage: l10n.staffAppGone,
            errorText: (e) => _deleteError(l10n, e),
            action: () => goneAs404(
              () => ref
                  .read(staffDeviceRepositoryProvider)
                  .deleteApplication(app.id),
            ),
          );
          return switch (run) {
            PasscodeRunDone() => SheetStep.done(
              AppFlowRemoved(app, deleted: true),
            ),
            PasscodeRunGone() => SheetStep.done(
              AppFlowRemoved(app, deleted: false),
            ),
            null => SheetStep.next(_Details(app)),
          };
      }
    },
  );
}

/// An application with any version, allowance or synced device can't be
/// deleted: the database refuses with a foreign-key 500.
String? _deleteError(AppLocalizations l10n, Object error) {
  final blocked = l10n.staffAppDeleteBlocked;
  final text = staffErrorText(l10n, error, foreignKey: blocked);
  final message = error is ApiException ? error.message?.toLowerCase() : null;
  if (error is ServerException &&
      message != null &&
      (message.contains('fk_') ||
          message.contains('violates') ||
          message.contains('constraint'))) {
    return blocked;
  }
  return text;
}

/// The grey Application sheet (Canvas 8 AppSheet): the name as its title,
/// Code, the LINKS card (left out when there are none), then Versions and
/// Edit application (UPDATE), and Delete application (DELETE) under the
/// body. Opens on [app] and refreshes from GET /device/application/{id}
/// without a spinner (a failure keeps [app]).
Future<_Picked?> _showApplicationSheet(
  BuildContext context,
  StaffApplication app,
) => showUmoSheet<_Picked>(
  context,
  grey: true,
  semanticLabel: app.name,
  builder: (context, controller) =>
      _ApplicationSheetBody(seed: app, controller: controller),
);

class _ApplicationSheetBody extends ConsumerWidget {
  const _ApplicationSheetBody({required this.seed, required this.controller});

  final StaffApplication seed;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detail = seed.id.isEmpty
        ? null
        : ref.watch(staffApplicationProvider(seed.id));
    final app = detail == null || detail.isLoading
        ? seed
        : detail.value ?? seed;
    final labels = ref.watch(staffPlatformLabelsProvider).value;
    final canEdit = ref.watch(allowsProvider(StaffGates.appUpdate)) == true;
    final canDelete = ref.watch(allowsProvider(StaffGates.appDelete)) == true;

    final body = RecordSheetLayout(
      children: [
        DetailCard(
          children: [KeyValueRow(label: l10n.staffAppCode, value: app.code)],
        ),
        if (app.urls.isNotEmpty) ...[
          UmoSectionHeader(
            l10n.staffAppLinks,
            caps: true,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          UmoGroupedCard(
            children: [
              for (final link in app.urls)
                _LinkRow(
                  app: app,
                  link: link,
                  platform: platformLabel(labels, link.platform),
                ),
            ],
          ),
        ],
        UmoGroupedCard(
          children: [
            RecordActionRow<_Picked>(
              icon: Symbols.tune_rounded,
              label: l10n.staffAppVersions,
              value: (action: _AppAction.versions, app: app),
            ),
            if (canEdit)
              RecordActionRow<_Picked>(
                icon: Symbols.edit_rounded,
                label: l10n.staffAppEdit,
                value: (action: _AppAction.edit, app: app),
              ),
          ],
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UmoSheetHeader(title: app.name),
        Flexible(
          child: UmoSheetBody(
            controller: controller,
            footer: canDelete
                ? RecordDeleteLink<_Picked>(
                    label: l10n.staffAppDelete,
                    value: (action: _AppAction.delete, app: app),
                  )
                : null,
            footerPadding: const EdgeInsets.fromLTRB(16, 0, 16, 34),
            child: body,
          ),
        ),
      ],
    );
  }
}

/// `.urlrow`: the platform over the full URL (13/18 #52525B, wrapping
/// anywhere), and "Open" for an http or https link.
class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.app,
    required this.link,
    required this.platform,
  });

  final StaffApplication app;
  final AppLink link;
  final String platform;

  static final _urlStyle = UmoType.hint.copyWith(fontSize: 13, height: 18 / 13);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Semantics(
                container: true,
                label: '$platform, ${link.url}',
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(platform, style: UmoType.body),
                    Text(
                      // Wraps anywhere, like the board's overflow-wrap.
                      link.url.split('').join('\u200b'),
                      style: _urlStyle,
                    ),
                  ],
                ),
              ),
            ),
            if (link.canOpen)
              _OpenButton(
                semanticLabel: l10n.staffAppOpenForA11y(app.name, platform),
                onTap: () => _open(link.url),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// `.ulink`: 36 pt drawn in a 48 pt target, radius 10, #EFF6FF / #1D4ED8,
/// "Open" 15/600 and open_in_new 18.
class _OpenButton extends StatelessWidget {
  const _OpenButton({required this.semanticLabel, required this.onTap});

  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.light,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: UmoColors.primarySubtle,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(
                  context.l10n.staffAppOpenLink,
                  style: UmoType.compactButton.copyWith(
                    color: UmoColors.primaryPressed,
                  ),
                ),
                const Icon(
                  Symbols.open_in_new_rounded,
                  size: 18,
                  color: UmoColors.primaryPressed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
