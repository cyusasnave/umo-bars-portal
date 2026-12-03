import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/l10n/locale_controller.dart';
import 'package:umo_bars_portal/core/router/app_router.dart';
import 'package:umo_bars_portal/core/session/active_business.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/utils/app_version.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/scaffolds.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_alert.dart';
import 'package:umo_bars_portal/features/auth/presentation/welcome/language_sheet.dart'
    show LanguageOption;
import 'package:umo_bars_portal/features/settings/presentation/business_sheet.dart';
import 'package:umo_bars_portal/features/settings/presentation/change_passcode_sheet.dart';
import 'package:umo_bars_portal/features/settings/presentation/language_sheet.dart';
import 'package:umo_bars_portal/features/settings/presentation/settings_widgets.dart';

/// Settings (Routes.settings, on the root navigator over the tab bar), opened
/// from the business Home gear and the staff Home gear. Everything on it is
/// already in the session except the business count.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(sessionControllerProvider.select((s) => s.config));
    final staff = ref.watch(
      sessionControllerProvider.select((s) => s.stage == SessionStage.staff),
    );
    // Nothing in the staff shell uses the active business (critic 38).
    final business = staff ? null : config?.activeBusiness;
    final locale = ref.watch(localeControllerProvider);
    final version = ref.watch(appVersionProvider).value;

    return PushedScaffold(
      title: l10n.settings,
      tabBar: false,
      backLabel: l10n.settingsBackToHome,
      onBack: () => _back(context, staff: staff),
      children: [
        const SettingsProfileHeader(),
        if (business != null)
          SettingsGroup(
            title: l10n.settingsBusiness,
            children: [
              if (config!.assignedToMultipleBusinesses)
                _SwitchBusinessRow(name: business.name)
              else
                SettingsBusinessRow(
                  name: business.name,
                  meta: l10n.settingsYourBusiness,
                ),
            ],
          ),
        SettingsGroup(
          title: l10n.settings,
          children: [
            UmoListRow(
              leading: const RowIcon.plain(Symbols.language_rounded),
              title: l10n.settingsLanguage,
              value: LanguageOption.of(locale).name,
              chevron: true,
              onTap: () => showSettingsLanguageSheet(context),
            ),
            UmoListRow(
              leading: const RowIcon.plain(Symbols.info_rounded),
              title: l10n.settingsAppVersion,
              value: version,
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.settingsSecurity,
          children: [
            UmoListRow(
              leading: const RowIcon.plain(Symbols.password_rounded),
              title: l10n.settingsChangePassword,
              chevron: true,
              onTap: () => context.push(Routes.changePassword),
            ),
            UmoListRow(
              leading: const RowIcon.plain(Symbols.dialpad_rounded),
              title: l10n.settingsChangePasscode,
              chevron: true,
              onTap: () => _changePasscode(context),
            ),
            UmoListRow(
              leading: const RowIcon.plain(Symbols.lock_rounded),
              title: l10n.settingsLockNow,
              onTap: () =>
                  ref.read(sessionControllerProvider.notifier).lockNow(),
            ),
          ],
        ),
        SettingsSignOutButton(onTap: () => _signOut(context, ref)),
      ],
    );
  }

  /// Settings can also be the only page (a link straight to /settings).
  void _back(BuildContext context, {required bool staff}) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(staff ? Routes.staffHome : Routes.home);
    }
  }

  Future<void> _changePasscode(BuildContext context) async {
    final changed = await showChangePasscodeSheet(context);
    if (changed && context.mounted) {
      showUmoToast(context, context.l10n.changePasscodeToast);
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final session = ref.read(sessionControllerProvider.notifier);
    final confirmed = await showUmoAlert(
      context,
      title: l10n.signOutTitle,
      message: l10n.signOutBody,
      cancelLabel: l10n.cancel,
      actionLabel: l10n.authSignOut,
      destructive: true,
    );
    if (confirmed) await session.signOut();
  }
}

/// Several businesses: the row opens Switch business and shows the count once
/// the list has loaded (a skeleton until then, nothing if it failed; the
/// sheet then shows the error with Try again).
class _SwitchBusinessRow extends ConsumerWidget {
  const _SwitchBusinessRow({required this.name});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final businesses = ref.watch(myBusinessesProvider);
    final count = businesses.value?.length ?? 0;
    final failed = businesses.hasError && !businesses.isLoading;
    return SettingsBusinessRow(
      name: name,
      meta: count > 0 ? context.l10n.settingsActiveBusinesses(count) : null,
      loading: !businesses.hasValue && !failed,
      onTap: () => showSwitchBusinessSheet(context),
    );
  }
}
