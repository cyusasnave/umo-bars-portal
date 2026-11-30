import 'package:dio/dio.dart';
import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/core/api/list_query.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';

/// GET /process filtered by the user id in the `query` header.
class FindProcessesRequest extends ApiRequest<List<OnboardingProcess>> {
  FindProcessesRequest({required String userId, super.cancelToken})
    : super(
        path: '/process',
        method: HttpMethod.get,
        headers: ListQuery(
          size: 50,
          filters: [ListFilter('identifier', FilterOperator.equals, userId)],
        ).toHeaders(),
        decoder: (body) => decodeList(body, OnboardingProcess.fromJson),
      );
}

class CreateProcessWithStepRequest extends ApiRequest<String?> {
  CreateProcessWithStepRequest({
    required String userId,
    required List<BusinessDraft> businesses,
  }) : super(
         path: '/process/with-step',
         method: HttpMethod.post,
         body: {
           'process': {
             'identifier': userId,
             'name': OnboardingNames.process,
           },
           'step': {
             'position': 1,
             'name': OnboardingNames.businessStep,
             'payload': [for (final b in businesses) b.toJson()],
           },
         },
         decoder: decodeAck,
       );
}

class UpdateProcessStepRequest extends ApiRequest<String?> {
  UpdateProcessStepRequest({
    required String stepId,
    required String processId,
    required List<BusinessDraft> businesses,
  }) : super(
         path: '/process/step/$stepId',
         method: HttpMethod.put,
         body: {
           'processId': processId,
           'position': 1,
           'name': OnboardingNames.businessStep,
           'payload': [for (final b in businesses) b.toJson()],
         },
         decoder: decodeAck,
       );
}

class CurrenciesRequest extends ApiRequest<List<CurrencyOption>> {
  CurrenciesRequest({super.cancelToken})
    : super(
        path: '/core/lookup/currency',
        method: HttpMethod.get,
        decoder: (body) => decodeList(body, CurrencyOption.fromJson),
      );
}

class PlansRequest extends ApiRequest<List<Plan>> {
  PlansRequest({super.cancelToken})
    : super(
        path: '/subscription/plan',
        method: HttpMethod.get,
        headers: const ListQuery(size: 100, descending: false).toHeaders(),
        decoder: (body) => decodeList(body, Plan.fromJson),
      );
}

class PlanBalanceRequest extends ApiRequest<PlanBalance> {
  PlanBalanceRequest({
    required String planId,
    required int quantity,
    super.cancelToken,
  }) : super(
         path: '/subscription/plan/$planId/balance',
         method: HttpMethod.get,
         queryParameters: {'quantity': quantity},
         decoder: (body) => decodeObject(body, PlanBalance.fromJson),
       );
}

class InitiateOnboardingRequest extends ApiRequest<InitiateResult> {
  InitiateOnboardingRequest({
    required String processId,
    required String planId,
    required bool isFreeTrial,
    required int quantity,
  }) : super(
         path: '/administration/onboarding/process',
         method: HttpMethod.post,
         body: {
           'processId': processId,
           'stepName': OnboardingNames.subscriptionStep,
           'planId': planId,
           'isFreeTrial': isFreeTrial,
           'quantity': quantity,
         },
         decoder: (body) => decodeObject(body, InitiateResult.fromJson),
       );
}

class CompleteProcessRequest extends ApiRequest<String?> {
  CompleteProcessRequest({required String processId})
    : super(
        path: '/process/$processId/complete',
        method: HttpMethod.patch,
        body: const <String, dynamic>{},
        decoder: decodeAck,
      );
}

/// POST /storage/upload (multipart `file`) → `data.fileUrl`.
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
