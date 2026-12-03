import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/storage_requests.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/core/session/user_config.dart';

export 'package:umo_bars_portal/core/session/user_config.dart'
    show Business, Currency;

/// GET /administration/business/active: the session's active business, or
/// null when the answer carries none.
class ActiveBusinessRequest extends ApiRequest<Business?> {
  ActiveBusinessRequest({super.cancelToken})
    : super(
        path: '/administration/business/active',
        method: HttpMethod.get,
        decoder: (body) {
          final data = envelopeData(body);
          if (data is! Map) return null;
          final business = Business.fromJson(asJsonMap(data));
          return business.id.isEmpty ? null : business;
        },
      );
}

/// The body of PUT /administration/business/{id}. The server replaces every
/// field with what it gets (a missing logo, Momo field, type or credit
/// category is saved as null), so every key is always sent, built from the
/// loaded business plus the edits.
@immutable
class BusinessUpdate {
  const BusinessUpdate({
    required this.name,
    required this.registrationNumber,
    required this.address,
    required this.contactEmail,
    required this.contactPhone,
    required this.logo,
    required this.momoCode,
    required this.momoName,
    required this.currencyId,
    required this.cutoffTime,
    required this.creditCategoryId,
  });

  final String name;
  final String registrationNumber;
  final String address;
  final String contactEmail;

  /// As typed, trimmed (the portal's update doesn't strip it).
  final String contactPhone;

  /// The uploaded file's URL, else the current one ('' when there is none,
  /// as the portal sends).
  final String logo;
  final String momoCode;
  final String momoName;
  final String currencyId;

  /// Exactly 'HH:mm'; 'HH:mm:ss' is a 400.
  final String cutoffTime;

  /// Null is None: bills are split by their items.
  final String? creditCategoryId;

  JsonMap toJson() => {
    'name': name,
    'registrationNumber': registrationNumber,
    'address': address,
    'contactEmail': contactEmail,
    'contactPhone': contactPhone,
    'logo': logo,
    'momoCode': momoCode,
    'momoName': momoName,
    'currencyId': currencyId,
    'businessType': 'BAR',
    'cutoffTime': cutoffTime,
    'creditCategoryId': creditCategoryId,
  };
}

/// PUT /administration/business/{id} with the whole record. Its answer is
/// not trusted (the credit category's name may be stale): read GET /active
/// again after a 2xx.
class UpdateBusinessRequest extends ApiRequest<String?> {
  UpdateBusinessRequest(String id, BusinessUpdate update)
    : super(
        path: '/administration/business/${Uri.encodeComponent(id)}',
        method: HttpMethod.put,
        body: update.toJson(),
        decoder: decodeAck,
      );
}

final businessRepositoryProvider = Provider<BusinessRepository>(
  (ref) => BusinessRepository(ref.watch(apiClientProvider)),
);

/// The business profile's calls; each throws [ApiException]. Only the read
/// retries after a connection error; the upload and the PUT never retry on
/// their own.
class BusinessRepository {
  const BusinessRepository(this._api);

  final ApiClient<ApiException> _api;

  /// Null when there is no active business (the server's 404 "No active
  /// business found", or an empty answer).
  Future<Business?> active({CancelToken? cancelToken}) async {
    try {
      return await _api.runRetrying(
        () => ActiveBusinessRequest(cancelToken: cancelToken),
      );
    } on NotFoundException {
      return null;
    }
  }

  Future<void> update(String id, BusinessUpdate update) =>
      _api.run(UpdateBusinessRequest(id, update));

  /// POST /storage/upload of a picked logo; returns its URL.
  Future<String> uploadLogo(
    XFile file, {
    required String name,
    ProgressCallback? onSendProgress,
  }) async {
    final mime = file.mimeType ?? _mimeFromName(name);
    final url = await _api.run(
      UploadFileRequest(
        file: MultipartFile.fromBytes(
          await file.readAsBytes(),
          filename: name,
          contentType: mime == null ? null : DioMediaType.parse(mime),
        ),
        onSendProgress: onSendProgress,
      ),
    );
    if (url.trim().isEmpty) throw const FormatException('No fileUrl');
    return url.trim();
  }

  static String? _mimeFromName(String name) =>
      switch (name.split('.').last.toLowerCase()) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'heic' => 'image/heic',
        'webp' => 'image/webp',
        _ => null,
      };
}
