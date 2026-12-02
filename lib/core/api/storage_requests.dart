import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';

/// The largest file the portal accepts for an upload (react-dropzone
/// `maxSize`): 2,000,000 bytes.
const maxUploadBytes = 2000000;

/// POST /storage/upload (multipart `file`) → `data.fileUrl`. Not idempotent:
/// run it with `ApiRun.run`, never retried automatically.
class UploadFileRequest extends MultipartRequest<String> {
  UploadFileRequest({
    required this.file,
    super.cancelToken,
    super.onSendProgress,
  }) : super(
         path: '/storage/upload',
         method: HttpMethod.post,
         decoder: (body) =>
             decodeObject(body, (json) => json['fileUrl']?.toString() ?? ''),
       );

  final MultipartFile file;

  @override
  Future<FormData> buildFormData() async => FormData.fromMap({'file': file});
}
