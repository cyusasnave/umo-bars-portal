import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/settings/presentation/business_sheet.dart';

/// The active business under the greeting, in blue: storefront, name, and a
/// chevron that opens the Switch business sheet when the user has several
/// businesses (one business: plain text, no chevron).
///
/// Drawn 40 pt tall as on the board; the 8 pt below it is part of the tap
/// area, so the next block sits 8 pt closer than the board's 16.
class BusinessSwitcher extends ConsumerWidget {
  const BusinessSwitcher({super.key});

  static const hitExtension = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(
      sessionControllerProvider.select(
        (s) => (
          name: s.config?.activeBusiness?.name.trim() ?? '',
          several: s.config?.assignedToMultipleBusinesses ?? false,
        ),
      ),
    );
    if (business.name.isEmpty) {
      return const SizedBox(height: 40 + hitExtension);
    }
    final l10n = context.l10n;
    // Glyphs ride inline, so a long name wraps with them at the largest
    // text sizes instead of leaving them at the edges.
    final drawn = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Center(
          widthFactor: 1,
          child: Text.rich(
            TextSpan(
              children: [
                const WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: 6),
                    child: Icon(
                      Symbols.storefront_rounded,
                      size: 18,
                      color: UmoColors.primary,
                    ),
                  ),
                ),
                TextSpan(text: business.name),
                if (business.several)
                  const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(start: 2),
                      child: Icon(
                        Symbols.expand_more_rounded,
                        size: 20,
                        color: UmoColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            style: UmoType.switcher,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
    final box = Padding(
      padding: const EdgeInsets.only(bottom: hitExtension),
      child: drawn,
    );
    if (!business.several) {
      return Semantics(
        container: true,
        label: business.name,
        excludeSemantics: true,
        child: box,
      );
    }
    return Semantics(
      container: true,
      child: Pressable(
        onTap: () => showSwitchBusinessSheet(context),
        haptic: UmoHaptic.selection,
        semanticLabel: l10n.homeSwitchBusinessA11y(business.name),
        excludeSemantics: true,
        child: box,
      ),
    );
  }
}
