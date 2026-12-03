import 'package:flutter/material.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/initials.dart';

enum AvatarTone {
  /// Server rows: #F4F4F5 circle, #3F3F46 13/16 700 (+0.02 em) at 36 pt.
  neutral,

  /// Settings profile: #DBEAFE circle, #1D4ED8 20 pt 700 at 56 pt.
  profile,

  /// The active business: navy #1E2A6E rounded square with gold initials
  /// (36 pt r10 in Settings, 40 pt r11 in the switch sheet).
  business,

  /// Other businesses in the switch sheet: #E4E4E7 with #52525B.
  businessIdle,

  /// Client rows: #DBEAFE circle, #1D4ED8 15 pt 700 at 40 pt.
  client,

  /// Employee rows (Canvas 7 ".av"): #EFF6FF circle, #1D4ED8 15 pt 600 at
  /// 40 pt, first and last name initials.
  employee,
}

/// Initials in a circle or a business tile. Decorative: the name next to it
/// is what screen readers read.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.initials,
    this.size = 36,
    this.tone = AvatarTone.neutral,
  });

  /// People get first + last name initials, businesses the first two words,
  /// clients [clientInitials].
  InitialsAvatar.forName(
    String? name, {
    super.key,
    this.size = 36,
    this.tone = AvatarTone.neutral,
  }) : initials = tone == AvatarTone.client
           ? clientInitials(name)
           : initialsOf(
               name,
               lastWord:
                   tone == AvatarTone.neutral ||
                   tone == AvatarTone.profile ||
                   tone == AvatarTone.employee,
             );

  final String initials;
  final double size;
  final AvatarTone tone;

  @override
  Widget build(BuildContext context) {
    final business =
        tone == AvatarTone.business || tone == AvatarTone.businessIdle;
    final (Color bg, Color fg) = switch (tone) {
      AvatarTone.neutral => (UmoColors.tile, UmoColors.tileIcon),
      AvatarTone.profile ||
      AvatarTone.client => (UmoColors.profileAvatar, UmoColors.profileInitials),
      AvatarTone.business => (
        UmoColors.businessTile,
        UmoColors.businessInitials,
      ),
      AvatarTone.businessIdle => (UmoColors.hairline, UmoColors.textSecondary),
      AvatarTone.employee => (
        UmoColors.primarySubtle,
        UmoColors.profileInitials,
      ),
    };
    final fontSize = switch (tone) {
      AvatarTone.neutral => 13 * size / 36,
      AvatarTone.profile => 20 * size / 56,
      AvatarTone.client || AvatarTone.employee => 15 * size / 40,
      _ => size >= 40 ? 14.0 : 13.0,
    };
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          shape: business ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: business
              ? BorderRadius.circular(
                  size >= 40
                      ? UmoRadius.businessTileLarge
                      : UmoRadius.businessTile,
                )
              : null,
        ),
        child: Text(
          initials,
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          style: UmoType.avatarInitials.copyWith(
            fontSize: fontSize,
            height: 1,
            color: fg,
            // Inter ships 400–700; the boards' 800 renders as 700.
            fontWeight: tone == AvatarTone.employee
                ? FontWeight.w600
                : FontWeight.w700,
            letterSpacing: tone == AvatarTone.neutral ? 0.02 * fontSize : 0,
          ),
        ),
      ),
    );
  }
}
