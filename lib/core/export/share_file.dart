import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:umo_bars_portal/core/export/export_table.dart';

/// Hands [file] to the system share sheet under its own name ("Paid
/// Orders.pdf"). On iPad the sheet is a popover pointing at [origin] (see
/// [shareOriginOf]); without one it would crash there.
Future<ShareResultStatus> shareFile(ExportFile file, {required Rect origin}) {
  return SharePlus.instance
      .share(
        ShareParams(
          files: [
            XFile.fromData(
              file.bytes,
              mimeType: file.mimeType,
              name: file.name,
            ),
          ],
          fileNameOverrides: [file.name],
          subject: file.title,
          sharePositionOrigin: origin,
        ),
      )
      .then((result) => result.status);
}

/// The global rect of [context]'s widget (the button that started the
/// export), or a small rect in the middle of the screen when it has none.
Rect shareOriginOf(BuildContext context) {
  final box = context.findRenderObject();
  if (box is RenderBox && box.attached && box.hasSize && !box.size.isEmpty) {
    return box.localToGlobal(Offset.zero) & box.size;
  }
  final screen = MediaQuery.maybeSizeOf(context) ?? const Size(1, 1);
  return Rect.fromCenter(
    center: screen.center(Offset.zero),
    width: 1,
    height: 1,
  );
}
