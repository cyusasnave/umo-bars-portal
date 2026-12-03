import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';

/// The business's first letter, upper-cased; 'B' when the name is empty
/// (the portal's fallback).
String businessInitial(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? 'B' : trimmed.characters.first.toUpperCase();
}

/// The business logo tile: [size] square (64 on the profile, radius 18;
/// 96 on the form, radius 24), #EFF6FF with the name's initial in #1D4ED8
/// (28 or 40 pt, 700), or the picked image ([bytes]) or the logo ([url]),
/// cover and clipped. The initial stays while the logo loads and when it
/// can't. Decorative: the name next to it says what it is.
class BusinessLogoTile extends StatelessWidget {
  const BusinessLogoTile({
    super.key,
    required this.name,
    this.url,
    this.bytes,
    this.size = 64,
  });

  final String name;
  final String? url;
  final Uint8List? bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final large = size >= 96;
    final initial = ColoredBox(
      color: UmoColors.primarySubtle,
      child: Center(
        child: MediaQuery.withNoTextScaling(
          child: Text(
            businessInitial(name),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: large ? 40 : 28,
              height: 1,
              fontWeight: FontWeight.w700,
              color: UmoColors.profileInitials,
            ),
          ),
        ),
      ),
    );
    final url = this.url?.trim();
    final Widget content;
    if (bytes != null) {
      content = Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true);
    } else if (url != null && url.isNotEmpty) {
      content = Image.network(
        url,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, sync) =>
            frame == null && !sync ? initial : child,
        errorBuilder: (_, _, _) => initial,
      );
    } else {
      content = initial;
    }
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(large ? 24 : 18),
        child: SizedBox.square(
          dimension: size,
          child: ColoredBox(color: UmoColors.primarySubtle, child: content),
        ),
      ),
    );
  }
}

/// The form's logo button (".logo"): the 96 pt tile with the form shadow
/// and the 34 pt blue camera badge at −6/−6 with a 3 pt page-colour ring.
/// While [uploading] the tile dims under a spinner and the badge hides.
/// Read as one button, [semanticLabel] ("Business logo. Change").
class BusinessLogoButton extends StatelessWidget {
  const BusinessLogoButton({
    super.key,
    required this.name,
    required this.semanticLabel,
    required this.onTap,
    this.url,
    this.bytes,
    this.uploading = false,
  });

  final String name;
  final String? url;
  final Uint8List? bytes;
  final String semanticLabel;

  /// Null while saving.
  final VoidCallback? onTap;
  final bool uploading;

  static const _shadow = [
    BoxShadow(color: Color(0x0A101828), spreadRadius: 1),
    BoxShadow(color: Color(0x12101828), offset: Offset(0, 8), blurRadius: 24),
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Pressable(
        onTap: onTap,
        haptic: UmoHaptic.selection,
        scale: 0.97,
        semanticLabel: semanticLabel,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: 96,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: _shadow,
                  ),
                  child: BusinessLogoTile(
                    name: name,
                    url: url,
                    bytes: bytes,
                    size: 96,
                  ),
                ),
              ),
              if (uploading)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: const ColoredBox(
                      color: Color(0x99FFFFFF),
                      child: Center(
                        child: UmoSpinner(size: 24, strokeWidth: 2.5),
                      ),
                    ),
                  ),
                )
              else
                Positioned(
                  right: -6,
                  bottom: -6,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: UmoColors.primary,
                      boxShadow: [
                        BoxShadow(color: UmoColors.page, spreadRadius: 3),
                      ],
                    ),
                    child: const Icon(
                      Symbols.photo_camera_rounded,
                      size: 18,
                      color: UmoColors.onPrimary,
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
