import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/widgets/pressable.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_fields.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_style.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/big_input_field.dart';

/// Step 1 of 5: logo, business name and TIN for one business.
List<Widget> setupBusinessStep(
  BuildContext context, {
  required SetupState state,
  required SetupController ctrl,
  required SetupFields fields,
}) {
  final l10n = context.l10n;
  final draft = state.draft;
  final tinOwner = state.tinOwner;
  final title = state.count == 0
      ? l10n.setupBusinessTitleFirst
      : state.isNew
      ? l10n.setupAddAnotherBusiness
      : l10n.setupBusinessTitleEdit;

  return [
    AuthIntro(title: title),
    _LogoRow(
      entry: draft,
      initials: setupInitials(draft.data.name),
      onTap: () {
        FocusScope.of(context).unfocus();
        _openLogoSheet(
          context,
          ctrl,
          hasLogo: draft.hasLogo || draft.uploadFailed,
          canRetry: draft.uploadFailed,
        );
      },
    ),
    BigInputField(
      label: l10n.setupBusinessNameLabel,
      controller: fields.name,
      focusNode: fields.nameFocus,
      icon: Symbols.storefront_rounded,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.organizationName],
      onChanged: (v) => ctrl.updateDraft((d) => d.copyWith(name: v)),
      onSubmitted: (_) => fields.tinFocus.requestFocus(),
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        BigInputField(
          label: l10n.setupTinLabel,
          controller: fields.tin,
          focusNode: fields.tinFocus,
          icon: Symbols.badge_rounded,
          // Registration numbers may hold letters, so not a number pad.
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          tabularFigures: true,
          maxLength: 30,
          hasError: tinOwner != null,
          onChanged: (v) =>
              ctrl.updateDraft((d) => d.copyWith(registrationNumber: v)),
        ),
        SetupHelp(
          tinOwner == null
              ? l10n.setupTinHelp
              : l10n.setupTinDuplicate(tinOwner.data.name.trim()),
          error: tinOwner != null,
        ),
      ],
    ),
    if (!state.isNew && state.count > 1)
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Pressable(
          onTap: ctrl.removeBusiness,
          haptic: UmoHaptic.warning,
          semanticLabel: l10n.setupRemoveBusiness,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  const Icon(
                    Symbols.delete_rounded,
                    size: 22,
                    color: AuthColors.danger,
                  ),
                  Flexible(
                    child: ExcludeSemantics(
                      child: Text(
                        l10n.setupRemoveBusiness,
                        style: setupText(
                          17,
                          22,
                          weight: FontWeight.w600,
                          color: AuthColors.danger,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
  ];
}

class _LogoRow extends StatelessWidget {
  const _LogoRow({
    required this.entry,
    required this.initials,
    required this.onTap,
  });

  final SetupEntry entry;
  final String initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final added = entry.hasLogo;
    final (String title, String subtitle, bool subtitleError) = entry.uploading
        ? (l10n.setupLogoTitleEmpty, l10n.setupLogoUploading, false)
        : entry.uploadFailed
        ? (l10n.setupLogoTitleEmpty, l10n.setupLogoFailed, true)
        : added
        ? (l10n.setupLogoTitleAdded, l10n.setupLogoSubtitleAdded, false)
        : (l10n.setupLogoTitleEmpty, l10n.setupLogoSubtitleEmpty, false);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        spacing: 16,
        children: [
          Semantics(
            button: true,
            enabled: !entry.uploading,
            label: added || entry.uploadFailed
                ? l10n.setupLogoA11yChange
                : l10n.setupLogoA11yAdd,
            onTap: entry.uploading ? null : onTap,
            excludeSemantics: true,
            child: Pressable(
              onTap: entry.uploading ? null : onTap,
              haptic: UmoHaptic.light,
              button: false,
              child: SetupLogoTile(entry: entry, initials: initials),
            ),
          ),
          Expanded(
            child: Semantics(
              liveRegion: entry.uploading || subtitleError,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    title,
                    style: setupText(17, 22, weight: FontWeight.w600),
                  ),
                  Text(
                    subtitle,
                    style: setupText(
                      15,
                      20,
                      color: subtitleError
                          ? AuthColors.danger
                          : AuthColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The 96 pt logo tile: dashed and white until a logo is added, with live
/// initials and the camera (or pencil) badge.
class SetupLogoTile extends StatelessWidget {
  const SetupLogoTile({super.key, required this.entry, required this.initials});

  final SetupEntry entry;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final preview = entry.preview;
    final url = entry.data.logo;
    final showImage = entry.uploading || entry.uploadFailed || entry.hasLogo;
    final standIn = _Initials(
      initials,
      fill: SetupColors.logoFill,
      ink: AuthColors.brandGold,
    );

    Widget tile;
    if (showImage && (preview != null || url != null)) {
      tile = ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: SizedBox.square(
          dimension: 96,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (preview != null)
                Image.memory(preview, fit: BoxFit.cover, gaplessPlayback: true)
              else
                Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => standIn,
                ),
              if (entry.uploading)
                const ColoredBox(
                  color: Color(0x80FFFFFF),
                  child: Center(child: AuthSpinner(size: 24, strokeWidth: 2.5)),
                ),
            ],
          ),
        ),
      );
    } else {
      tile = CustomPaint(
        foregroundPainter: const _DashedRRect(),
        child: _Initials(
          initials,
          fill: Colors.white,
          ink: AuthColors.textSecondary,
        ),
      );
    }

    final badge = entry.uploading
        ? null
        : Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: entry.uploadFailed
                  ? AuthColors.danger
                  : AuthColors.primary,
              boxShadow: const [
                BoxShadow(color: Colors.white, spreadRadius: 3),
                BoxShadow(
                  color: Color(0x2E0F172A),
                  offset: Offset(0, 2),
                  blurRadius: 6,
                ),
              ],
            ),
            child: Icon(
              entry.uploadFailed
                  ? Symbols.refresh_rounded
                  : entry.hasLogo
                  ? Symbols.edit_rounded
                  : Symbols.photo_camera_rounded,
              size: 20,
              color: Colors.white,
            ),
          );

    return SizedBox.square(
      dimension: 96,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: tile),
          if (badge != null) Positioned(right: -8, bottom: -8, child: badge),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials(this.text, {required this.fill, required this.ink});

  final String text;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(28),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          style: setupText(
            30,
            34,
            weight: FontWeight.w800,
            color: ink,
            em: -0.02,
          ),
        ),
      ),
    );
  }
}

/// CSS `2px dashed #8190A5` on a 28 pt rounded square.
class _DashedRRect extends CustomPainter {
  const _DashedRRect();

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(1),
      const Radius.circular(27),
    );
    final paint = Paint()
      ..color = SetupColors.ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      const dash = 6.0;
      const gap = 4.0;
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + dash, metric.length)),
          paint,
        );
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRect oldDelegate) => false;
}

enum _LogoChoice { retry, camera, photos, remove }

Future<void> _openLogoSheet(
  BuildContext context,
  SetupController ctrl, {
  required bool hasLogo,
  required bool canRetry,
}) async {
  final choice = await showAuthSheet<_LogoChoice>(
    context,
    barrierLabel: context.l10n.cancel,
    builder: (context) => _LogoSheet(hasLogo: hasLogo, canRetry: canRetry),
  );
  switch (choice) {
    case _LogoChoice.retry:
      await ctrl.retryLogo();
    case _LogoChoice.camera:
      await ctrl.pickLogo(ImageSource.camera);
    case _LogoChoice.photos:
      await ctrl.pickLogo(ImageSource.gallery);
    case _LogoChoice.remove:
      ctrl.removeLogo();
    case null:
      break;
  }
}

/// The action sheet: where the logo comes from, or remove it. After a
/// failed upload it also offers to send the same photo again.
class _LogoSheet extends StatelessWidget {
  const _LogoSheet({required this.hasLogo, required this.canRetry});

  final bool hasLogo;
  final bool canRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    void pick(_LogoChoice choice) => Navigator.of(context).pop(choice);

    Widget row(
      String label,
      VoidCallback onTap, {
      Color color = AuthColors.link,
    }) => _SheetRow(label: label, color: color, onTap: onTap);
    const divider = ColoredBox(
      color: SetupColors.hairline,
      child: SizedBox(height: 1, width: double.infinity),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        8,
        media.padding.top,
        8,
        math.max(media.padding.bottom - 4, 8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          // The largest text sizes can outgrow the screen; Cancel stays put.
          Flexible(
            child: SingleChildScrollView(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ColoredBox(
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Text(
                          l10n.setupLogoSheetHeader,
                          textAlign: TextAlign.center,
                          style: AuthType.help,
                        ),
                      ),
                      divider,
                      if (canRetry) ...[
                        row(l10n.tryAgain, () => pick(_LogoChoice.retry)),
                        divider,
                      ],
                      row(
                        l10n.setupLogoTakePhoto,
                        () => pick(_LogoChoice.camera),
                      ),
                      divider,
                      row(
                        l10n.setupLogoChoosePhoto,
                        () => pick(_LogoChoice.photos),
                      ),
                      if (hasLogo) ...[
                        divider,
                        row(
                          l10n.setupLogoRemove,
                          () => pick(_LogoChoice.remove),
                          color: SetupColors.removeRed,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColoredBox(
              color: Colors.white,
              child: _SheetRow(
                label: l10n.cancel,
                color: AuthColors.link,
                weight: FontWeight.w600,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.label,
    required this.color,
    required this.onTap,
    this.weight = FontWeight.w400,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 1,
      color: Colors.white,
      pressedColor: SetupColors.pressed,
      haptic: UmoHaptic.selection,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ExcludeSemantics(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: setupText(17, 22, weight: weight, color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
