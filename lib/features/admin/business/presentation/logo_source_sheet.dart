import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/storage_requests.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/attachments.dart'
    show AttachmentSource;
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_sheet.dart';
import 'package:umo_bars_portal/features/admin/business/application/business_form_controller.dart';

export 'package:umo_bars_portal/core/widgets/attachments.dart'
    show AttachmentSource;

const _logoExtensions = ['jpg', 'jpeg', 'png'];

/// Where the new logo comes from: a grey "Business logo" sheet of Camera,
/// Photos and Files rows. No Remove: the portal can't remove a logo.
/// Null when closed.
Future<AttachmentSource?> showLogoSourceSheet(BuildContext context) {
  final l10n = context.l10n;
  return showUmoSheet<AttachmentSource>(
    context,
    title: l10n.admLogoSheetTitle,
    grey: true,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
    child: Builder(
      builder: (context) {
        void pick(AttachmentSource source) => Navigator.of(context).pop(source);
        return UmoGroupedCard(
          children: [
            UmoListRow(
              leading: const RowIcon.tile(Symbols.photo_camera_rounded),
              title: l10n.attachCamera,
              onTap: () => pick(AttachmentSource.camera),
            ),
            UmoListRow(
              leading: const RowIcon.tile(Symbols.photo_library_rounded),
              title: l10n.attachPhotos,
              onTap: () => pick(AttachmentSource.photos),
            ),
            UmoListRow(
              leading: const RowIcon.tile(Symbols.folder_rounded),
              title: l10n.attachFiles,
              onTap: () => pick(AttachmentSource.files),
            ),
          ],
        );
      },
    ),
  );
}

final _imagePicker = ImagePicker();

/// Opens [source] for one image: Camera and Photos scale it to 1024 pt at
/// 85% (as Setup's logo); Files offers only jpg, jpeg and png. Over 2 MB
/// ([maxUploadBytes]) it shows "File size must be less than 2 MB." and
/// returns null, as cancelling or a refused permission does. The toast sits
/// over the form's sticky bar.
Future<PickedLogo?> pickLogoImage(
  BuildContext context,
  AttachmentSource source,
) async {
  final tooBig = context.l10n.fileTooBig;
  XFile? file;
  String? name;
  int? size;
  try {
    switch (source) {
      case AttachmentSource.camera || AttachmentSource.photos:
        file = await _imagePicker.pickImage(
          source: source == AttachmentSource.camera
              ? ImageSource.camera
              : ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
          requestFullMetadata: false,
        );
        name = file?.name;
      case AttachmentSource.files:
        final picked = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: _logoExtensions,
        );
        if (picked == null) return null;
        if (!_logoExtensions.contains(picked.extension?.toLowerCase())) {
          return null;
        }
        file = picked.xFile;
        name = picked.name;
        size = picked.lengthSync();
    }
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    size ??= bytes.length;
    if (size > maxUploadBytes || bytes.length > maxUploadBytes) {
      if (context.mounted) showUmoToast(context, tooBig, error: true);
      return null;
    }
    final fileName = (name ?? file.name).trim();
    return (
      file: file,
      name: fileName.isEmpty ? 'logo.jpg' : fileName,
      bytes: bytes,
    );
  } catch (_) {
    return null;
  }
}
