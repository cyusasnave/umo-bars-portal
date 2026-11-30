import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/api_providers.dart';
import 'package:umo_bars_portal/core/api/api_run.dart';
import 'package:umo_bars_portal/core/exception/api_exception.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/data/onboarding_requests.dart';

part 'onboarding_repository.g.dart';

@Riverpod(keepAlive: true)
OnboardingRepository onboardingRepository(Ref ref) =>
    OnboardingRepository(ref.watch(apiClientProvider));

/// Business setup calls. Failures are thrown as [AuthFailure]
/// ([NetworkFailure] or [OtherFailure] with the server message).
class OnboardingRepository {
  const OnboardingRepository(this._api);

  final ApiClient<ApiException> _api;

  Future<T> _call<T>(ApiRequest<T> request) async {
    try {
      return await _api.run(request);
    } catch (error) {
      throw classifyAuthError(error);
    }
  }

  /// The CUSTOMER_ONBOARDING process for [userId], or null when none exists.
  Future<OnboardingProcess?> findOnboardingProcess(String userId) async {
    if (userId.isEmpty) return null;
    final processes = await _call(FindProcessesRequest(userId: userId));
    for (final process in processes) {
      if (process.name == OnboardingNames.process) return process;
    }
    return null;
  }

  /// Creates the process with its BUSINESS_DETAILS step the first time, or
  /// replaces that step's payload, then returns the process as saved.
  Future<OnboardingProcess?> saveBusinessStep({
    required String userId,
    required List<BusinessDraft> businesses,
    OnboardingProcess? existing,
  }) async {
    final step = existing?.businessStep;
    if (existing != null && step != null && step.id.isNotEmpty) {
      await _call(
        UpdateProcessStepRequest(
          stepId: step.id,
          processId: existing.id,
          businesses: businesses,
        ),
      );
    } else {
      await _call(
        CreateProcessWithStepRequest(userId: userId, businesses: businesses),
      );
    }
    return findOnboardingProcess(userId);
  }

  Future<List<CurrencyOption>> currencies() => _call(CurrenciesRequest());

  /// Visible plans only: zero-priced plans hidden, sorted by `ordering`.
  Future<List<Plan>> plans() async => Plan.visible(await _call(PlansRequest()));

  Future<PlanBalance> planBalance(String planId, int quantity) =>
      _call(PlanBalanceRequest(planId: planId, quantity: quantity));

  Future<InitiateResult> initiate({
    required String processId,
    required String planId,
    required bool isFreeTrial,
    required int quantity,
  }) => _call(
    InitiateOnboardingRequest(
      processId: processId,
      planId: planId,
      isFreeTrial: isFreeTrial,
      quantity: quantity,
    ),
  );

  Future<void> completeProcess(String processId) =>
      _call(CompleteProcessRequest(processId: processId));

  /// Uploads a picked logo and returns its `fileUrl`. Pick it with
  /// `maxWidth: 1024, imageQuality: 85` first.
  Future<String> uploadLogo(
    XFile file, {
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    final mime = file.mimeType ?? _mimeFromName(file.name);
    final multipart = MultipartFile.fromBytes(
      await file.readAsBytes(),
      filename: file.name,
      contentType: mime == null ? null : DioMediaType.parse(mime),
    );
    final url = await _call(
      UploadFileRequest(
        file: multipart,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      ),
    );
    if (url.isEmpty) throw const OtherFailure();
    return url;
  }

  static String? _mimeFromName(String name) {
    final ext = name.split('.').last.toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      _ => null,
    };
  }
}
