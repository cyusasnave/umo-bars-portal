import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/l10n/locale_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// Language names are written in their own language, so they never change
/// with the app language.
class LanguageOption {
  const LanguageOption(this.locale, this.name, this.flagAsset);

  final Locale locale;
  final String name;
  final String flagAsset;

  static const all = [
    LanguageOption(Locale('en'), 'English', 'assets/flags/en.png'),
    LanguageOption(Locale('fr'), 'Français', 'assets/flags/fr.jpeg'),
    LanguageOption(Locale('rw'), 'Kinyarwanda', 'assets/flags/rw.png'),
  ];

  static LanguageOption of(Locale locale) => all.firstWhere(
    (o) => o.locale.languageCode == locale.languageCode,
    orElse: () => all.first,
  );
}

Future<void> showLanguageSheet(BuildContext context) =>
    showAuthSheet<void>(context, builder: (_) => const LanguageSheet());

/// Canvas 1 language sheet: picking a row applies it and closes in one step.
/// Swipe down, the close button or the scrim close it unchanged.
class LanguageSheet extends ConsumerStatefulWidget {
  const LanguageSheet({super.key});

  @override
  ConsumerState<LanguageSheet> createState() => _LanguageSheetState();
}

class _LanguageSheetState extends ConsumerState<LanguageSheet> {
  static const _dismissDistance = 96.0;
  static const _dismissVelocity = 700.0;

  double _drag = 0;
  bool _dragging = false;

  void _pick(LanguageOption option, Locale current) {
    final locales = ref.read(localeControllerProvider.notifier);
    Navigator.of(context).pop();
    if (option.locale.languageCode != current.languageCode) {
      unawaited(locales.select(option.locale));
    }
  }

  void _onDragUpdate(DragUpdateDetails details) => setState(() {
    _dragging = true;
    _drag = math.max(0, _drag + details.delta.dy);
  });

  void _onDragEnd(DragEndDetails details) {
    if (_drag > _dismissDistance ||
        (details.primaryVelocity ?? 0) > _dismissVelocity) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _dragging = false;
      _drag = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = ref.watch(localeControllerProvider);
    final media = MediaQuery.of(context);
    final bottom = media.padding.bottom > 0 ? media.padding.bottom : 34.0;
    final snapBack = _dragging || UmoMotion.reduced(context)
        ? Duration.zero
        : UmoMotion.close;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: _drag),
      duration: snapBack,
      curve: UmoMotion.ease,
      builder: (context, dy, child) =>
          Transform.translate(offset: Offset(0, dy), child: child),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: l10n.welcomeLanguageTitle,
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: media.size.height - media.padding.top - 12,
            ),
            padding: EdgeInsets.only(bottom: bottom),
            decoration: const BoxDecoration(
              color: AuthColors.onPrimary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: AuthColors.text),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Grabber(),
                  _Header(title: l10n.welcomeLanguageTitle),
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 4),
                          for (final option in LanguageOption.all)
                            _LanguageRow(
                              option: option,
                              selected:
                                  option.locale.languageCode ==
                                  current.languageCode,
                              onTap: () => _pick(option, current),
                            ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Center(
        child: Container(
          width: 36,
          height: 5,
          decoration: BoxDecoration(
            color: AuthColors.sheetGrabber,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 8),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: AuthType.button.copyWith(
                    fontSize: 20,
                    height: 25 / 20,
                  ),
                ),
              ),
            ),
            Pressable(
              onTap: () => Navigator.of(context).pop(),
              haptic: UmoHaptic.selection,
              semanticLabel: context.l10n.close,
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AuthColors.sheetClose,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Symbols.close_rounded,
                      size: 20,
                      opticalSize: 24,
                      color: AuthColors.text,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final LanguageOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: option.name,
      onTap: onTap,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        haptic: UmoHaptic.selection,
        button: false,
        scale: 1,
        color: selected ? AuthColors.selectedRow : AuthColors.onPrimary,
        pressedColor: selected ? AuthColors.avatarFill : AuthColors.sheetClose,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              spacing: 14,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: const [
                      BoxShadow(color: Color(0x140F172A), spreadRadius: 1),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.asset(
                      option.flagAsset,
                      width: 28,
                      height: 20,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      option.name,
                      // Keeps "Kinyarwanda" on one line at the largest sizes.
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 2),
                      style: AuthType.button.copyWith(
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                Opacity(
                  opacity: selected ? 1 : 0,
                  child: const Icon(
                    Symbols.check_rounded,
                    size: 24,
                    opticalSize: 24,
                    color: AuthColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
