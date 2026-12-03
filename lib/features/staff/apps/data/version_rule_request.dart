import 'package:umo_bars_portal/core/api/api.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/staff/shared/data/device_requests.dart';

/// GET version-policy/{id} or version-allowance/{id}: the sheet's refresh
/// and the edit form's prefill on a cold deep link. A deleted rule answers
/// 500 'Policy not found', not 404.
class VersionRuleRequest extends ApiRequest<VersionRule> {
  VersionRuleRequest(VersionKind kind, String id, {super.cancelToken})
    : super(
        path: DevicePaths.version(kind, id),
        method: HttpMethod.get,
        decoder: (body) => switch (kind) {
          VersionKind.policy => decodeObject(body, VersionPolicy.fromJson),
          VersionKind.allowance => decodeObject(
            body,
            VersionAllowance.fromJson,
          ),
        },
      );
}
