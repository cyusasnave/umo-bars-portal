import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/l10n/locale_controller.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/welcome/language_sheet.dart'
    show LanguageOption;

/// Settings › Language: the Canvas 2 radio sheet (flags, separators, no
/// tint). Picking another language saves it and toasts "Umo now shows in
/// {language}" in the new language; picking the current one just closes.
/// Named apart from the Welcome sheet's `showLanguageSheet` (Canvas 1).
Future<void> showSettingsLanguageSheet(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final current = container.read(localeControllerProvider);
  final picked = await showUmoSheet<LanguageOption>(
    context,
    title: context.l10n.settingsLanguage,
    padding: UmoSheetBody.listPadding,
    child: const _LanguageList(),
  );
  if (picked == null || picked.locale.languageCode == current.languageCode) {
    return;
  }
  await container.read(localeControllerProvider.notifier).select(picked.locale);
  if (!context.mounted) return;
  showUmoToast(
    context,
    lookupAppLocalizations(picked.locale).languageToast(picked.name),
  );
}

class _LanguageList extends ConsumerStatefulWidget {
  const _LanguageList();

  @override
  ConsumerState<_LanguageList> createState() => _LanguageListState();
}

class _LanguageListState extends ConsumerState<_LanguageList> {
  String? _picked;

  void _pick(LanguageOption option) {
    if (_picked != null) return;
    setState(() => _picked = option.locale.languageCode);
    Navigator.of(context).pop(option);
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(localeControllerProvider).languageCode;
    final selected = _picked ?? current;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.radioGroup,
      label: context.l10n.settingsLanguage,
      child: DividedRows(
        children: [
          for (final option in LanguageOption.all)
            UmoChoiceRow(
              title: option.name,
              selected: option.locale.languageCode == selected,
              onTap: () => _pick(option),
              leading: _Flag(option.flagAsset),
            ),
        ],
      ),
    );
  }
}

/// 28 × 20 flag, radius 4, with a hairline ring. Decorative.
class _Flag extends StatelessWidget {
  const _Flag(this.asset);

  final String asset;

  static const _radius = BorderRadius.all(Radius.circular(4));

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: _radius,
          boxShadow: [BoxShadow(color: Color(0x1409090B), spreadRadius: 1)],
        ),
        child: ClipRRect(
          borderRadius: _radius,
          child: Image.asset(asset, width: 28, height: 20, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
