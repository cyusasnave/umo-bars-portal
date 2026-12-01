import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/permissions/gates.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/detail_rows.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/clients/application/clients.dart';
import 'package:umo_bars_portal/features/clients/data/client_models.dart';
import 'package:umo_bars_portal/features/clients/domain/client_rules.dart';
import 'package:umo_bars_portal/features/clients/presentation/client_form_sheet.dart';
import 'package:umo_bars_portal/features/clients/presentation/delete_client.dart';

/// What the Client sheet closed with; null when it was dismissed.
enum ClientSheetAction { edit, delete }

/// How a client flow left the list: the client was deleted (or found gone)
/// and its row should leave. Adds and edits are applied by the flow itself.
typedef ClientRemoved = ({Client client, bool deleted});

sealed class _Step {
  const _Step();
}

final class _New extends _Step {
  const _New();
}

final class _Details extends _Step {
  const _Details(this.client);
  final Client client;
}

final class _Edit extends _Step {
  const _Edit(this.client);
  final Client client;
}

final class _Delete extends _Step {
  const _Delete(this.client);
  final Client client;
}

/// The New client form from the "+" button: saved clients join the list in
/// their A–Z place and the toast says so.
Future<void> runNewClientFlow(BuildContext context, WidgetRef ref) =>
    _run(context, ref, const _New());

/// Client sheet → Edit client or Delete client, one sheet at a time. Save
/// on Edit comes back to the Client sheet with the new values; Close on
/// Edit goes back to the list (board). Cancel on the passcode brings the
/// Client sheet back. A business switch closes whatever is open. Resolves
/// to the client whose row should leave the list, if any.
Future<ClientRemoved?> runClientFlow(
  BuildContext context,
  WidgetRef ref,
  Client client,
) => _run(context, ref, _Details(client));

Future<ClientRemoved?> _run(BuildContext context, WidgetRef ref, _Step first) {
  final clients = ref.read(clientsProvider.notifier);
  final businessId = ref.read(activeBusinessIdProvider);
  final l10n = context.l10n;

  void saved(ClientSaved result, String Function(String name) toast) {
    if (result.client case final client?) clients.upsert(client);
    clients.refetchQuietly();
    showUmoToast(context, toast(result.name));
  }

  return runSheetFlow<_Step, ClientRemoved>(
    context,
    initial: first,
    step: (step) async {
      if (!context.mounted ||
          ref.read(activeBusinessIdProvider) != businessId) {
        return const SheetStep.done();
      }
      switch (step) {
        case _New():
          final result = await _whileSameBusiness(
            context,
            () => showClientFormSheet(context),
          );
          if (result != null) saved(result, l10n.clientAddedToast);
          return const SheetStep.done();
        case _Details(:final client):
          final action = await _whileSameBusiness(
            context,
            () => showClientSheet(context, client),
          );
          return switch (action) {
            ClientSheetAction.edit => SheetStep.next(_Edit(client)),
            ClientSheetAction.delete => SheetStep.next(_Delete(client)),
            null => const SheetStep.done(),
          };
        case _Edit(:final client):
          final result = await _whileSameBusiness(
            context,
            () => showClientFormSheet(context, client: client),
          );
          if (result == null) return const SheetStep.done();
          saved(result, l10n.clientSavedToast);
          return SheetStep.next(_Details(result.client ?? client));
        case _Delete(:final client):
          final result = await _whileSameBusiness(
            context,
            () => confirmDeleteClient(context, ref, client),
          );
          return switch (result) {
            ClientDeleteResult.deleted => SheetStep.done((
              client: client,
              deleted: true,
            )),
            ClientDeleteResult.gone => SheetStep.done((
              client: client,
              deleted: false,
            )),
            null => SheetStep.next(_Details(client)),
          };
      }
    },
  );
}

/// Shows one sheet of a flow and closes it (and anything over it, such as
/// the discard prompt) if the active business changes while it is up: its
/// client belongs to the old business, so a save or delete would be
/// refused.
Future<T?> _whileSameBusiness<T>(
  BuildContext context,
  Future<T?> Function() open,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context, rootNavigator: true);
  final shown = open();
  // The sheet route was pushed synchronously; it is the top route now.
  Route<dynamic>? sheet;
  navigator.popUntil((route) {
    sheet = route;
    return true;
  });
  final watch = container.listen<String?>(activeBusinessIdProvider, (
    previous,
    next,
  ) {
    if (previous == next) return;
    scheduleMicrotask(() {
      final route = sheet;
      if (route == null || !route.isActive || !navigator.mounted) return;
      navigator.popUntil((r) => identical(r, route));
      if (route.isCurrent) navigator.pop();
    });
  });
  try {
    return await shown;
  } finally {
    watch.close();
  }
}

/// The grey Client sheet: the name as its title, Phone, TIN, Email and
/// Address ("Not added" when empty), then Edit client (UPDATE) and Delete
/// client (DELETE). Neither shows for a system-generated client. Read-only:
/// the data comes from the list row.
Future<ClientSheetAction?> showClientSheet(
  BuildContext context,
  Client client,
) => showUmoSheet<ClientSheetAction>(
  context,
  title: client.name,
  grey: true,
  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
  child: ClientDetails(client: client),
);

class ClientDetails extends ConsumerWidget {
  const ClientDetails({super.key, required this.client});

  final Client client;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final own = !client.systemGenerated;
    final canEdit =
        own && ref.watch(allowsProvider(OrdersGates.clientUpdate)) == true;
    final canDelete =
        own && ref.watch(allowsProvider(OrdersGates.clientDelete)) == true;

    KeyValueRow row(String label, String? value) => KeyValueRow(
      label: label,
      value: value ?? l10n.clientNotAdded,
      valueColor: value == null ? UmoColors.textTertiary : null,
    );

    final phone = client.phone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            DetailCard(
              children: [
                row(
                  l10n.clientPhone,
                  phone == null ? null : displayClientPhone(phone),
                ),
                row(l10n.clientTin, client.tin),
                row(l10n.clientEmail, client.email),
                row(l10n.clientAddress, client.address),
              ],
            ),
            if (canEdit)
              UmoButton(
                kind: UmoButtonKind.secondary,
                icon: Symbols.edit_rounded,
                label: l10n.clientEdit,
                onPressed: () {
                  UmoHaptic.light.play();
                  Navigator.of(context).pop(ClientSheetAction.edit);
                },
              ),
          ],
        ),
        if (canDelete)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: UmoDestructiveLink(
                icon: Symbols.delete_rounded,
                label: l10n.clientDelete,
                onPressed: () =>
                    Navigator.of(context).pop(ClientSheetAction.delete),
              ),
            ),
          ),
      ],
    );
  }
}
