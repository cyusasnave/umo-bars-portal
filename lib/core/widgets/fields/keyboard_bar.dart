import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';

/// The 44 pt bar over the iOS number and phone pads, which have no return
/// key: previous/next arrows when the field has neighbours (an arrow with no
/// field that way is greyed out), and Done on the right. Show it with
/// [KeyboardBarHost].
class KeyboardBar extends StatelessWidget {
  const KeyboardBar({super.key, this.onPrevious, this.onNext, this.onDone});

  static const height = 44.0;
  static const _fill = Color(0xFFF1F5F9);
  static const _disabled = Color(0xFF94A3B8);

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Closes the keyboard when null.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final arrows = onPrevious != null || onNext != null;
    // It sits above the Scaffold, so it brings its own Material.
    return Material(
      color: _fill,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 2,
          child: Row(
            children: [
              if (arrows) ...[
                _Arrow(
                  icon: Symbols.keyboard_arrow_up_rounded,
                  label: l10n.authPreviousField,
                  onTap: onPrevious,
                ),
                const SizedBox(width: 4),
                _Arrow(
                  icon: Symbols.keyboard_arrow_down_rounded,
                  label: l10n.authNextField,
                  onTap: onNext,
                ),
              ],
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Pressable(
                    onTap:
                        onDone ??
                        () => FocusManager.instance.primaryFocus?.unfocus(),
                    haptic: UmoHaptic.selection,
                    semanticLabel: l10n.authKeyboardDone,
                    child: SizedBox(
                      height: height,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Center(
                          widthFactor: 1,
                          child: ExcludeSemantics(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                l10n.authKeyboardDone,
                                style: AuthType.button.copyWith(
                                  color: AuthColors.link,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      haptic: UmoHaptic.selection,
      semanticLabel: label,
      child: SizedBox(
        width: 44,
        height: KeyboardBar.height,
        child: Icon(
          icon,
          size: 24,
          color: onTap == null
              ? KeyboardBar._disabled
              : AuthColors.textSecondary,
        ),
      ),
    );
  }
}

/// Shows a [KeyboardBar] on top of the iOS keyboard while one of the fields
/// in [bars] has focus, and adds [KeyboardBar.height] to
/// `MediaQuery.viewInsets.bottom` for [child], so an `AuthScaffold` dock or
/// any scroll padding that reads the keyboard inset clears the bar by itself.
/// Elsewhere (Android, keyboard down, other fields) it shows nothing and
/// changes nothing. The tree keeps one shape, so the page keeps its state and
/// focus as the bar comes and goes.
///
/// ```dart
/// KeyboardBarHost(
///   bars: {_phoneFocus: KeyboardBar(onNext: _passwordFocus.requestFocus)},
///   child: AuthScaffold(...),
/// )
/// ```
class KeyboardBarHost extends StatefulWidget {
  const KeyboardBarHost({super.key, required this.bars, required this.child})
    : inSheet = false;

  /// For a sheet that hugs its content: the sheet route has already lifted
  /// the sheet above the keyboard, so the bar sits at the sheet's bottom and
  /// [child] keeps its own size, padded by the bar's height while it shows.
  const KeyboardBarHost.sheet({
    super.key,
    required this.bars,
    required this.child,
  }) : inSheet = true;

  final bool inSheet;

  /// The bar for each number or phone field, keyed by the field's focus node.
  final Map<FocusNode, KeyboardBar> bars;
  final Widget child;

  /// What the nearest host adds to the keyboard inset below it right now:
  /// [KeyboardBar.height] while its bar shows, otherwise 0.
  static double heightOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarScope>()?.height ?? 0;

  @override
  State<KeyboardBarHost> createState() => _KeyboardBarHostState();
}

class _KeyboardBarHostState extends State<KeyboardBarHost> {
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_focusChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_focusChanged);
    super.dispose();
  }

  void _focusChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    KeyboardBar? bar;
    if (defaultTargetPlatform == TargetPlatform.iOS && keyboard > 0) {
      for (final MapEntry(key: node, value: candidate) in widget.bars.entries) {
        if (node.hasFocus) {
          bar = candidate;
          break;
        }
      }
    }
    final extra = bar == null ? 0.0 : KeyboardBar.height;

    if (widget.inSheet) {
      return Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: extra),
            child: _BarScope(height: extra, child: widget.child),
          ),
          if (bar != null) Positioned(left: 0, right: 0, bottom: 0, child: bar),
        ],
      );
    }

    return Stack(
      children: [
        Positioned.fill(
          child: MediaQuery(
            data: media.copyWith(
              viewInsets: media.viewInsets.copyWith(bottom: keyboard + extra),
            ),
            child: _BarScope(height: extra, child: widget.child),
          ),
        ),
        if (bar != null)
          Positioned(left: 0, right: 0, bottom: keyboard, child: bar),
      ],
    );
  }
}

class _BarScope extends InheritedWidget {
  const _BarScope({required this.height, required super.child});

  final double height;

  @override
  bool updateShouldNotify(_BarScope oldWidget) => oldWidget.height != height;
}
