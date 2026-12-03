import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/staff/shared/data/staff_json.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/staff_dates.dart';
import 'package:umo_bars_portal/features/staff/shared/domain/version_kind.dart';

export 'package:umo_bars_portal/features/staff/shared/domain/version_kind.dart';

/// One link of an application: a platform value ('ANDROID') and its URL.
@immutable
class AppLink {
  const AppLink({this.id, required this.platform, required this.url});

  factory AppLink.fromJson(JsonMap json) => AppLink(
    id: StaffJson.text(json['id']),
    platform: StaffJson.text(json['platform']) ?? '',
    url: StaffJson.text(json['url']) ?? '',
  );

  final String? id;
  final String platform;
  final String url;

  /// Only http and https links get an Open button.
  bool get canOpen {
    final scheme = Uri.tryParse(url.trim())?.scheme.toLowerCase();
    return scheme == 'http' || scheme == 'https';
  }

  JsonMap toJson() => {'platform': platform, 'url': url};
}

/// GET /device/application (rows carry their links).
@immutable
class StaffApplication {
  const StaffApplication({
    required this.id,
    required this.name,
    required this.code,
    this.urls = const [],
  });

  factory StaffApplication.fromJson(JsonMap json) => StaffApplication(
    id: StaffJson.id(json['id']),
    name: StaffJson.text(json['name']) ?? '',
    code: StaffJson.text(json['code']) ?? '',
    urls: StaffJson.list(json['urls'], AppLink.fromJson),
  );

  final String id;
  final String name;
  final String code;
  final List<AppLink> urls;
}

/// The body of POST /device/application and PUT /device/application/{id}:
/// [urls] is the full list (PUT replaces every link).
@immutable
class ApplicationInput {
  const ApplicationInput({
    required this.name,
    required this.code,
    required this.urls,
  });

  final String name;
  final String code;
  final List<AppLink> urls;

  JsonMap toJson() => {
    'name': name.trim(),
    'code': code.trim(),
    'urls': [
      for (final u in urls) {'platform': u.platform, 'url': u.url.trim()},
    ],
  };
}

/// A version policy or allowance: the fields the two share.
abstract class VersionRule {
  const VersionRule();

  String get id;
  String get applicationId;

  /// Min acceptable version (policy) or version expression (allowance).
  String get version;
  DateTime? get effectiveFrom;

  /// Null: no end.
  DateTime? get effectiveTo;
  bool get isActive;
  bool get mandatory;

  /// Notes (policy) or reason (allowance).
  String? get note;
  VersionKind get kind;
}

bool _mandatory(JsonMap json) =>
    StaffJson.flag(json['mandatory'] ?? json['isMandatory']);

bool _active(JsonMap json) =>
    StaffJson.flag(json['isActive'] ?? json['active'], fallback: true);

/// GET /device/application/version-policy. Dates are the server's wall
/// clock: shown as they are, never converted.
@immutable
class VersionPolicy extends VersionRule {
  const VersionPolicy({
    required this.id,
    required this.applicationId,
    required this.minAcceptableVersion,
    this.effectiveFrom,
    this.effectiveTo,
    this.isActive = true,
    this.mandatory = false,
    this.notes,
  });

  factory VersionPolicy.fromJson(JsonMap json) => VersionPolicy(
    id: StaffJson.id(json['id']),
    applicationId: StaffJson.id(json['applicationId']),
    minAcceptableVersion: StaffJson.text(json['minAcceptableVersion']) ?? '',
    effectiveFrom: StaffJson.wallClock(json['effectiveFrom']),
    effectiveTo: StaffJson.wallClock(json['effectiveTo']),
    isActive: _active(json),
    mandatory: _mandatory(json),
    notes: StaffJson.text(json['notes']),
  );

  @override
  final String id;
  @override
  final String applicationId;
  final String minAcceptableVersion;
  @override
  final DateTime? effectiveFrom;
  @override
  final DateTime? effectiveTo;
  @override
  final bool isActive;
  @override
  final bool mandatory;
  final String? notes;

  @override
  String get version => minAcceptableVersion;
  @override
  String? get note => notes;
  @override
  VersionKind get kind => VersionKind.policy;
}

/// GET /device/application/version-allowance. [scopeId] is a device id
/// ([scope] DEVICE) or a user id (USER); names aren't returned.
@immutable
class VersionAllowance extends VersionRule {
  const VersionAllowance({
    required this.id,
    required this.applicationId,
    required this.versionExpression,
    required this.scope,
    required this.scopeId,
    this.effectiveFrom,
    this.effectiveTo,
    this.isActive = true,
    this.mandatory = false,
    this.reason,
  });

  factory VersionAllowance.fromJson(JsonMap json) => VersionAllowance(
    id: StaffJson.id(json['id']),
    applicationId: StaffJson.id(json['applicationId']),
    versionExpression:
        StaffJson.text(json['versionExpression']) ??
        StaffJson.text(json['versionExpr']) ??
        '',
    scope: StaffJson.text(json['scope']) ?? '',
    scopeId: StaffJson.id(json['scopeId']),
    effectiveFrom: StaffJson.wallClock(json['effectiveFrom']),
    effectiveTo: StaffJson.wallClock(json['effectiveTo']),
    isActive: _active(json),
    mandatory: _mandatory(json),
    reason: StaffJson.text(json['reason']),
  );

  @override
  final String id;
  @override
  final String applicationId;
  final String versionExpression;

  /// [VersionScope.device] or [VersionScope.user].
  final String scope;
  final String scopeId;
  @override
  final DateTime? effectiveFrom;
  @override
  final DateTime? effectiveTo;
  @override
  final bool isActive;
  @override
  final bool mandatory;
  final String? reason;

  @override
  String get version => versionExpression;
  @override
  String? get note => reason;
  @override
  VersionKind get kind => VersionKind.allowance;
}

/// The two allowance scope values (the only literals the app compares).
abstract final class VersionScope {
  static const device = 'DEVICE';
  static const user = 'USER';
}

/// The body of POST / PUT version-policy. PUT replaces the whole record:
/// an omitted [effectiveTo] or [notes] clears it.
@immutable
class VersionPolicyInput {
  const VersionPolicyInput({
    required this.applicationId,
    required this.minAcceptableVersion,
    required this.effectiveFrom,
    this.effectiveTo,
    this.mandatory = false,
    this.notes,
  });

  final String applicationId;
  final String minAcceptableVersion;
  final DateTime effectiveFrom;
  final DateTime? effectiveTo;
  final bool mandatory;
  final String? notes;

  JsonMap toJson() => {
    'applicationId': applicationId,
    'minAcceptableVersion': minAcceptableVersion.trim(),
    'effectiveFrom': formatApiDateTime(effectiveFrom),
    if (effectiveTo != null) 'effectiveTo': formatApiDateTime(effectiveTo!),
    'mandatory': mandatory,
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
  };
}

/// The body of POST / PUT version-allowance (full replace, as policies).
@immutable
class VersionAllowanceInput {
  const VersionAllowanceInput({
    required this.applicationId,
    required this.versionExpression,
    required this.scope,
    required this.scopeId,
    required this.effectiveFrom,
    this.effectiveTo,
    this.mandatory = false,
    this.reason,
  });

  final String applicationId;
  final String versionExpression;
  final String scope;
  final String scopeId;
  final DateTime effectiveFrom;
  final DateTime? effectiveTo;
  final bool mandatory;
  final String? reason;

  JsonMap toJson() => {
    'applicationId': applicationId,
    'versionExpression': versionExpression.trim(),
    'scope': scope,
    'scopeId': scopeId,
    'effectiveFrom': formatApiDateTime(effectiveFrom),
    if (effectiveTo != null) 'effectiveTo': formatApiDateTime(effectiveTo!),
    'mandatory': mandatory,
    if (reason != null && reason!.trim().isNotEmpty) 'reason': reason!.trim(),
  };
}

/// GET /device/device: no business or device code. Label = name, else the
/// fingerprint, else the id (portal).
@immutable
class StaffDevice {
  const StaffDevice({
    required this.id,
    required this.fingerprint,
    this.name,
    this.platform,
    this.osVersion,
    this.registeredAt,
  });

  factory StaffDevice.fromJson(JsonMap json) => StaffDevice(
    id: StaffJson.id(json['id']),
    fingerprint: StaffJson.text(json['fingerprint']) ?? '',
    name: StaffJson.text(json['name']),
    platform: StaffJson.text(json['platform']),
    osVersion: StaffJson.text(json['osVersion']),
    registeredAt: StaffJson.wallClock(json['registeredAt']),
  );

  final String id;
  final String fingerprint;
  final String? name;

  /// The platform value ('ANDROID'): show the platform lookup's label.
  final String? platform;
  final String? osVersion;
  final DateTime? registeredAt;

  String get label => name ?? (fingerprint.isNotEmpty ? fingerprint : id);
}
