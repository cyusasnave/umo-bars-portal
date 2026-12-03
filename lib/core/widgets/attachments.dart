import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/storage_requests.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/tokens.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/utils/text.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/controls/remove_button.dart';
import 'package:umo_bars_portal/core/widgets/form/form_section_header.dart';
import 'package:umo_bars_portal/core/widgets/hub.dart';
import 'package:umo_bars_portal/core/widgets/pdf_preview/pdf_download.dart';
import 'package:umo_bars_portal/core/widgets/rows.dart';
import 'package:umo_bars_portal/core/widgets/toast.dart';
import 'package:umo_bars_portal/core/widgets/umo_button.dart';
import 'package:url_launcher/url_launcher.dart';

const _tabular = [FontFeature.tabularFigures()];

/// Where a new attachment comes from: the Camera, Photos and Files chips.
enum AttachmentSource { camera, photos, files }

/// One attachment of a form: a file picked on this phone (with its [size],
/// uploaded on Save) or one already on the record ([url] only). A picked
/// file gets its [url] once uploaded, so a retry never uploads it twice.
@immutable
class AttachmentItem {
  const AttachmentItem._({
    required this.name,
    this.url,
    this.file,
    this.size,
    this.uploading = false,
    this.failed = false,
  });

  /// An attachment the record already has (`{id, url}` from the API): the
  /// name is the URL's last path segment.
  factory AttachmentItem.existing(String url) =>
      AttachmentItem._(name: fileNameFromUrl(url), url: url);

  /// A file picked on this phone, not uploaded yet.
  factory AttachmentItem.picked({
    required XFile file,
    required int size,
    String? name,
  }) => AttachmentItem._(
    name: (name ?? file.name).trim().isEmpty ? 'file' : (name ?? file.name),
    file: file,
    size: size,
  );

  final String name;

  /// The stored file's URL: set for existing and uploaded attachments.
  final String? url;
  final XFile? file;

  /// Bytes; known only for picked files (the API has no size).
  final int? size;
  final bool uploading;

  /// The last upload of this file failed.
  final bool failed;

  bool get uploaded => url != null;

  AttachmentItem _copy({String? url, bool? uploading, bool? failed}) =>
      AttachmentItem._(
        name: name,
        url: url ?? this.url,
        file: file,
        size: size,
        uploading: uploading ?? this.uploading,
        failed: failed ?? this.failed,
      );

  /// The glyph by extension: an image, a PDF, or any other document.
  IconData get icon => switch (fileExtension(name)) {
    'jpg' ||
    'jpeg' ||
    'png' ||
    'heic' ||
    'heif' ||
    'gif' ||
    'webp' ||
    'bmp' => Symbols.image_rounded,
    'pdf' => Symbols.picture_as_pdf_rounded,
    _ => Symbols.description_rounded,
  };
}

/// "412 KB", "1.4 MB" (decimal units, as the 2 MB limit counts them).
String formatFileSize(int bytes) {
  if (bytes < 1000) return '$bytes B';
  if (bytes < 1000000) return '${(bytes / 1000).round()} KB';
  return '${(bytes / 1000000).toStringAsFixed(1)} MB';
}

/// The uploaded URLs of [items], in order, for the request body
/// (`attachments: [{attachmentUrl}]`). Call it after [uploadAttachments]
/// succeeded.
List<String> attachmentUrls(List<AttachmentItem> items) => [
  for (final item in items) ?item.url,
];

final _imagePicker = ImagePicker();

/// Opens [source] and returns the files picked, as [AttachmentItem]s. A
/// file over 2 MB ([maxUploadBytes]) is left out with the error toast "File
/// size must be less than 2 MB."; the others are kept. Photos are scaled to
/// 2048 pt at 85% quality first, as the picker does for the business logo,
/// so a phone photo of an invoice fits. Cancelling, or a refused
/// permission, returns nothing. Photos and Files use the system pickers,
/// which need no permission. [aboveTabBar] places the toast as
/// [showUmoToast] does (false over a full-screen form with no sticky bar;
/// [AttachmentsField] passes true, as its forms have one).
Future<List<AttachmentItem>> pickAttachments(
  BuildContext context,
  AttachmentSource source, {
  bool aboveTabBar = false,
}) async {
  final tooBig = context.l10n.fileTooBig;
  final List<({XFile file, String name, int? size})> files;
  try {
    files = switch (source) {
      AttachmentSource.camera => [
        if (await _imagePicker.pickImage(
              source: ImageSource.camera,
              maxWidth: 2048,
              maxHeight: 2048,
              imageQuality: 85,
              requestFullMetadata: false,
            )
            case final file?)
          (file: file, name: file.name, size: null),
      ],
      AttachmentSource.photos => [
        for (final file in await _imagePicker.pickMultiImage(
          maxWidth: 2048,
          maxHeight: 2048,
          imageQuality: 85,
          requestFullMetadata: false,
        ))
          (file: file, name: file.name, size: null),
      ],
      AttachmentSource.files => [
        for (final file in await FilePicker.pickFiles())
          (file: file.xFile, name: file.name, size: file.lengthSync()),
      ],
    };
  } catch (_) {
    return const [];
  }

  final picked = <AttachmentItem>[];
  var refused = false;
  for (final entry in files) {
    final int size;
    try {
      size = entry.size ?? await entry.file.length();
    } catch (_) {
      continue;
    }
    if (size > maxUploadBytes) {
      refused = true;
      continue;
    }
    picked.add(
      AttachmentItem.picked(file: entry.file, size: size, name: entry.name),
    );
  }
  if (refused && context.mounted) {
    showUmoToast(context, tooBig, error: true, aboveTabBar: aboveTabBar);
  }
  return picked;
}

/// What [uploadAttachments] ends with: every item as it now stands, and the
/// error that stopped it (null when everything is uploaded).
typedef AttachmentUpload = ({List<AttachmentItem> items, Object? error});

/// Uploads the picked files of [items] that have no URL yet, one at a time
/// (POST /storage/upload), before the record's own POST or PUT. The first
/// failure marks that file ([AttachmentItem.failed]) and stops: post
/// nothing then, keep the form, and say "A file couldn’t be uploaded.
/// Nothing was saved." Files already uploaded keep their URL, so Save again
/// uploads only the rest. Never retried automatically. [onChanged] gets the
/// list after each step (a spinner on the file being sent).
///
/// ```dart
/// final upload = await uploadAttachments(ref.read(apiClientProvider), files,
///     onChanged: (items) => state = state.copyWith(files: items));
/// if (upload.error != null) return; // toast attachUploadFailedNotice
/// body['attachments'] = [
///   for (final url in attachmentUrls(upload.items)) {'attachmentUrl': url},
/// ];
/// ```
Future<AttachmentUpload> uploadAttachments(
  ApiClient<ApiException> api,
  List<AttachmentItem> items, {
  CancelToken? cancelToken,
  ValueChanged<List<AttachmentItem>>? onChanged,
}) async {
  final current = [for (final item in items) item._copy(failed: false)];
  for (var i = 0; i < current.length; i++) {
    final item = current[i];
    final file = item.file;
    if (item.uploaded || file == null) continue;
    current[i] = item._copy(uploading: true);
    onChanged?.call(List.unmodifiable(current));
    try {
      final mime = file.mimeType ?? _mimeFromName(item.name);
      final url = await api.run(
        UploadFileRequest(
          file: MultipartFile.fromBytes(
            await file.readAsBytes(),
            filename: item.name,
            contentType: mime == null ? null : DioMediaType.parse(mime),
          ),
          cancelToken: cancelToken,
        ),
      );
      if (url.trim().isEmpty) throw const FormatException('No fileUrl');
      current[i] = item._copy(url: url, uploading: false);
    } catch (error) {
      current[i] = item._copy(uploading: false, failed: true);
      final result = List<AttachmentItem>.unmodifiable(current);
      onChanged?.call(result);
      return (items: result, error: error);
    }
  }
  final result = List<AttachmentItem>.unmodifiable(current);
  onChanged?.call(result);
  return (items: result, error: null);
}

String? _mimeFromName(String name) => switch (fileExtension(name)) {
  'jpg' || 'jpeg' => 'image/jpeg',
  'png' => 'image/png',
  'webp' => 'image/webp',
  'heic' => 'image/heic',
  'heif' => 'image/heif',
  'gif' => 'image/gif',
  'pdf' => 'application/pdf',
  'doc' => 'application/msword',
  'docx' =>
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xls' => 'application/vnd.ms-excel',
  'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'csv' => 'text/csv',
  'txt' => 'text/plain',
  _ => null,
};

/// Opens a stored attachment (details' "View") in the in-app browser, which
/// shows images and PDFs; "Couldn’t open this file." when it can't.
Future<void> openAttachment(
  BuildContext context,
  String url, {
  bool aboveTabBar = true,
}) async {
  final failed = context.l10n.attachmentOpenFailed;
  final uri = absoluteHttpUri(url);
  var opened = false;
  if (uri != null) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } catch (_) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }
  }
  if (!opened && context.mounted) {
    showUmoToast(context, failed, error: true, aboveTabBar: aboveTabBar);
  }
}

/// The card of attachments (Canvas 4 ".trow" rows, hairlines between): a
/// 36 pt tile with the file's glyph, the name (17/22, wraps, never cut) over
/// its size (13/18 tabular #52525B; only picked files have one) or, after a
/// failed upload, "Couldn’t upload this file." in red. The trailing control
/// is the red remove square with [onRemove] (forms), "View" with [onView]
/// (details), or a spinner while the file uploads. With no items it shows
/// [emptyText] ("No attachments.") as a row, or nothing without one.
class AttachmentList extends StatelessWidget {
  const AttachmentList({
    super.key,
    required this.items,
    this.onRemove,
    this.onView,
    this.emptyText,
    this.enabled = true,
  });

  final List<AttachmentItem> items;
  final ValueChanged<int>? onRemove;
  final ValueChanged<int>? onView;
  final String? emptyText;

  /// False while saving: no remove.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      final empty = emptyText;
      if (empty == null) return const SizedBox.shrink();
      return UmoCard(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                empty,
                style: UmoType.body.copyWith(
                  fontSize: 15,
                  height: 22 / 15,
                  color: UmoColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return UmoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: UmoColors.hairline),
            _AttachmentRow(
              item: items[i],
              onRemove: onRemove == null || !enabled
                  ? null
                  : () => onRemove!(i),
              onView: onView == null ? null : () => onView!(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _AttachmentRow extends StatelessWidget {
  const _AttachmentRow({required this.item, this.onRemove, this.onView});

  final AttachmentItem item;
  final VoidCallback? onRemove;
  final VoidCallback? onView;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = item.size;
    final String? detail = item.failed
        ? l10n.attachUploadFailed
        : size == null
        ? null
        : formatFileSize(size);
    final Widget? trailing = item.uploading
        ? const SizedBox.square(
            dimension: 40,
            child: Center(child: UmoSpinner(size: 20)),
          )
        : onRemove != null
        ? RemoveButton(
            semanticLabel: l10n.removeNameA11y(item.name),
            icon: Symbols.close_rounded,
            onTap: onRemove,
          )
        : onView != null
        ? UmoTextButton(
            label: l10n.attachmentView,
            semanticLabel: '${l10n.attachmentView}, ${item.name}',
            fontSize: 15,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            onPressed: onView,
          )
        : null;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        child: Row(
          spacing: 12,
          children: [
            RowIcon.tile(item.icon),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(item.name, style: UmoType.body),
                    if (detail != null)
                      Text(
                        detail,
                        style: UmoType.footnote.copyWith(
                          color: item.failed
                              ? UmoColors.danger
                              : UmoColors.textSecondary,
                          fontFeatures: _tabular,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// The wrapping Camera, Photos and Files chips (Canvas 4 ".opt" on the
/// page, 8 apart). Each is a button.
class AttachmentSourceChips extends StatelessWidget {
  const AttachmentSourceChips({
    super.key,
    required this.onPick,
    this.enabled = true,
  });

  final ValueChanged<AttachmentSource> onPick;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    VoidCallback? pick(AttachmentSource source) =>
        enabled ? () => onPick(source) : null;
    return OptionChipWrap(
      children: [
        OptionChip.action(
          label: l10n.attachCamera,
          icon: Symbols.photo_camera_rounded,
          onTap: pick(AttachmentSource.camera),
        ),
        OptionChip.action(
          label: l10n.attachPhotos,
          icon: Symbols.photo_library_rounded,
          onTap: pick(AttachmentSource.photos),
        ),
        OptionChip.action(
          label: l10n.attachFiles,
          icon: Symbols.folder_rounded,
          onTap: pick(AttachmentSource.files),
        ),
      ],
    );
  }
}

/// The form's whole Attachments block (Canvas 4 purchase form): the
/// "Attachments · optional" header with [hint] under it ("Invoices or
/// delivery notes. Up to 2 MB each."; none when null, as on Canvas 5's
/// voucher form), the card of [items] when there are any, then
/// the source chips, 10 pt apart. A pick runs [pickAttachments] and hands
/// the accepted files to [onAdd]; the parent appends them to its own list.
class AttachmentsField extends StatelessWidget {
  const AttachmentsField({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onRemove,
    this.hint,
    this.enabled = true,
  });

  final List<AttachmentItem> items;
  final ValueChanged<List<AttachmentItem>> onAdd;
  final ValueChanged<int> onRemove;
  final String? hint;

  /// False while saving: no picking or removing.
  final bool enabled;

  Future<void> _pick(BuildContext context, AttachmentSource source) async {
    final picked = await pickAttachments(context, source, aboveTabBar: true);
    if (picked.isNotEmpty && context.mounted) onAdd(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.purchaseAttachments,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormSectionHeader(
            title: l10n.purchaseAttachments,
            optional: true,
            subtitle: hint,
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 10),
            AttachmentList(items: items, onRemove: onRemove, enabled: enabled),
          ],
          // The chips' 48 pt targets reach 4 pt above the drawn 40 pt chip.
          const SizedBox(height: 10 - OptionChip.hitSlop),
          AttachmentSourceChips(
            enabled: enabled,
            onPick: (source) => _pick(context, source),
          ),
        ],
      ),
    );
  }
}
