import 'package:umo_bars_portal/core/api/envelope.dart';

String _text(Object? value) => value == null ? '' : '$value';

String? _optionalText(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int _int(Object? value, [int fallback = 0]) => switch (value) {
  int v => v,
  num v => v.toInt(),
  String v => int.tryParse(v) ?? fallback,
  _ => fallback,
};

int? _optionalInt(Object? value) => value == null ? null : _int(value);

num _num(Object? value) => switch (value) {
  num v => v,
  String v => num.tryParse(v) ?? 0,
  _ => 0,
};

bool _bool(Object? value) => value == true || value == 'true';

/// Plans and balances send `currency` either as a code or as `{code, …}`.
String _currencyCode(Object? value) => switch (value) {
  Map map => _text(map['code'] ?? map['name']),
  _ => _optionalText(value) ?? 'RWF',
};

class TokenPair {
  const TokenPair({required this.accessToken, required this.refreshToken});

  factory TokenPair.fromJson(JsonMap json) => TokenPair(
    accessToken: _text(json['accessToken']),
    refreshToken: _text(json['refreshToken']),
  );

  final String accessToken;
  final String refreshToken;

  bool get isComplete => accessToken.isNotEmpty && refreshToken.isNotEmpty;
}

/// GET /auth/user/logged-in-user.
class LoggedInUser {
  const LoggedInUser({
    required this.id,
    required this.fullName,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.accountLocked,
  });

  factory LoggedInUser.fromJson(JsonMap json) => LoggedInUser(
    id: _text(json['id']),
    fullName: _text(json['fullName']),
    firstName: _text(json['firstName']),
    lastName: _text(json['lastName']),
    email: _optionalText(json['email']),
    accountLocked: _bool(json['accountLocked']),
  );

  final String id;
  final String fullName;
  final String firstName;
  final String lastName;
  final String? email;
  final bool accountLocked;

  String get displayName {
    final full = fullName.trim();
    if (full.isNotEmpty) return full;
    return '$firstName $lastName'.trim();
  }
}

/// One row of GET /administration/business/user.
class BusinessSummary {
  const BusinessSummary({required this.id, required this.name, this.logo});

  factory BusinessSummary.fromJson(JsonMap json) => BusinessSummary(
    id: _text(json['id']),
    name: _text(json['name']),
    logo: _optionalText(json['logo']),
  );

  final String id;
  final String name;
  final String? logo;
}

abstract final class OnboardingNames {
  static const process = 'CUSTOMER_ONBOARDING';
  static const businessStep = 'BUSINESS_DETAILS';
  static const subscriptionStep = 'SUBSCRIPTION_SELECTION';
}

/// One item of GET /process (the CUSTOMER_ONBOARDING entry is the one used).
class OnboardingProcess {
  const OnboardingProcess({
    required this.id,
    required this.name,
    required this.status,
    required this.steps,
  });

  factory OnboardingProcess.fromJson(JsonMap json) {
    final steps = json['steps'];
    return OnboardingProcess(
      id: _text(json['id']),
      name: _text(json['name']),
      status: _optionalText(json['status']),
      steps: steps is List
          ? steps
                .map((s) => ProcessStep.fromJson(asJsonMap(s)))
                .toList(growable: false)
          : const [],
    );
  }

  final String id;
  final String name;
  final String? status;
  final List<ProcessStep> steps;

  bool get isCompleted => status?.toLowerCase() == 'completed';

  ProcessStep? stepNamed(String name) {
    for (final step in steps) {
      if (step.name == name) return step;
    }
    return null;
  }

  ProcessStep? get businessStep => stepNamed(OnboardingNames.businessStep);

  ProcessStep? get subscriptionStep =>
      stepNamed(OnboardingNames.subscriptionStep);

  List<BusinessDraft> get savedBusinesses => businessStep?.businesses ?? const [];

  SubscriptionSelection? get savedSubscription =>
      subscriptionStep?.subscription;
}

class ProcessStep {
  const ProcessStep({
    required this.id,
    required this.name,
    required this.position,
    required this.payload,
  });

  factory ProcessStep.fromJson(JsonMap json) => ProcessStep(
    id: _text(json['id']),
    name: _text(json['name']),
    position: _optionalInt(json['position']),
    payload: json['payload'],
  );

  final String id;
  final String name;
  final int? position;

  /// BUSINESS_DETAILS holds a list of businesses; SUBSCRIPTION_SELECTION an object.
  final Object? payload;

  List<BusinessDraft> get businesses {
    final data = payload;
    if (data is! List) return const [];
    return data
        .map((item) => BusinessDraft.fromJson(asJsonMap(item)))
        .toList(growable: false);
  }

  SubscriptionSelection? get subscription {
    final data = payload;
    return data is Map ? SubscriptionSelection.fromJson(asJsonMap(data)) : null;
  }
}

/// The subscription step the server writes during onboarding/process.
class SubscriptionSelection {
  const SubscriptionSelection({
    required this.planId,
    required this.isFreeTrial,
    required this.invoiceNumber,
  });

  factory SubscriptionSelection.fromJson(JsonMap json) => SubscriptionSelection(
    planId: _optionalText(json['planId']),
    isFreeTrial: _bool(json['isFreeTrial']),
    invoiceNumber: _optionalText(json['invoiceNumber']),
  );

  final String? planId;
  final bool isFreeTrial;
  final String? invoiceNumber;
}

/// One business in the BUSINESS_DETAILS payload.
class BusinessDraft {
  const BusinessDraft({
    this.name = '',
    this.registrationNumber = '',
    this.address = '',
    this.contactEmail = '',
    this.contactPhone = '',
    this.logo,
    this.currencyId = '',
    this.momoCode = '',
    this.momoName = '',
    this.businessType = 'BAR',
  });

  factory BusinessDraft.fromJson(JsonMap json) => BusinessDraft(
    name: _text(json['name']),
    registrationNumber: _text(json['registrationNumber']),
    address: _text(json['address']),
    contactEmail: _text(json['contactEmail']),
    contactPhone: _text(json['contactPhone']),
    logo: _optionalText(json['logo']),
    currencyId: _text(json['currencyId']),
    momoCode: _text(json['momoCode']),
    momoName: _text(json['momoName']),
    businessType: _optionalText(json['businessType']) ?? 'BAR',
  );

  final String name;
  final String registrationNumber;
  final String address;
  final String contactEmail;

  /// Digits only, as the portal sends it.
  final String contactPhone;
  final String? logo;
  final String currencyId;
  final String momoCode;
  final String momoName;
  final String businessType;

  BusinessDraft copyWith({
    String? name,
    String? registrationNumber,
    String? address,
    String? contactEmail,
    String? contactPhone,
    String? Function()? logo,
    String? currencyId,
    String? momoCode,
    String? momoName,
  }) => BusinessDraft(
    name: name ?? this.name,
    registrationNumber: registrationNumber ?? this.registrationNumber,
    address: address ?? this.address,
    contactEmail: contactEmail ?? this.contactEmail,
    contactPhone: contactPhone ?? this.contactPhone,
    logo: logo != null ? logo() : this.logo,
    currencyId: currencyId ?? this.currencyId,
    momoCode: momoCode ?? this.momoCode,
    momoName: momoName ?? this.momoName,
    businessType: businessType,
  );

  JsonMap toJson() => {
    'name': name.trim(),
    'registrationNumber': registrationNumber.trim(),
    'address': address.trim(),
    'contactEmail': contactEmail.trim(),
    'contactPhone': contactPhone,
    'logo': logo,
    'currencyId': currencyId,
    'momoCode': momoCode.trim(),
    'momoName': momoName.trim(),
    'businessType': businessType,
  };
}

/// GET /core/lookup/currency.
class CurrencyOption {
  const CurrencyOption({required this.id, required this.name, required this.code});

  factory CurrencyOption.fromJson(JsonMap json) => CurrencyOption(
    id: _text(json['id']),
    name: _text(json['name']),
    code: _text(json['code']),
  );

  final String id;
  final String name;
  final String code;
}

/// GET /subscription/plan.
class Plan {
  const Plan({
    required this.id,
    required this.name,
    required this.description,
    required this.planType,
    required this.billingCycle,
    required this.basePrice,
    required this.currency,
    required this.ordering,
    required this.trialPeriodDays,
    required this.isHighlighted,
    required this.features,
    required this.pricingTiers,
  });

  factory Plan.fromJson(JsonMap json) {
    final features = json['features'];
    final tiers = json['pricingTiers'];
    return Plan(
      id: _text(json['id']),
      name: _text(json['name']),
      description: _optionalText(json['description']),
      planType: _optionalText(json['planType']),
      billingCycle: _optionalText(json['billingCycle']),
      basePrice: _num(json['basePrice']),
      currency: _currencyCode(json['currency']),
      ordering: _int(json['ordering']),
      trialPeriodDays: _int(json['trialPeriodDays']),
      isHighlighted: _bool(json['isHighlighted']),
      features: features is List
          ? (features
                    .map((f) => PlanFeature.fromJson(asJsonMap(f)))
                    .toList()
                  ..sort((a, b) => a.ordering.compareTo(b.ordering)))
          : const [],
      pricingTiers: tiers is List
          ? tiers
                .map((t) => PricingTier.fromJson(asJsonMap(t)))
                .toList(growable: false)
          : const [],
    );
  }

  final String id;
  final String name;
  final String? description;
  final String? planType;
  final String? billingCycle;
  final num basePrice;
  final String currency;
  final int ordering;
  final int trialPeriodDays;
  final bool isHighlighted;
  final List<PlanFeature> features;
  final List<PricingTier> pricingTiers;

  bool get hasTrial => trialPeriodDays > 0;

  PricingTier? tierFor(int quantity) {
    for (final tier in pricingTiers) {
      final max = tier.maxQuantity;
      if (tier.minQuantity <= quantity && (max == null || quantity <= max)) {
        return tier;
      }
    }
    return null;
  }

  /// Plans with a zero base price are "contact us" plans the portal hides;
  /// the rest are shown by `ordering`.
  static List<Plan> visible(Iterable<Plan> plans) =>
      plans.where((p) => p.basePrice != 0).toList()
        ..sort((a, b) => a.ordering.compareTo(b.ordering));
}

class PlanFeature {
  const PlanFeature({
    required this.id,
    required this.name,
    required this.typeName,
    required this.value,
    required this.ordering,
    required this.isHighlighted,
  });

  factory PlanFeature.fromJson(JsonMap json) => PlanFeature(
    id: _text(json['id']),
    name: _text(json['name']),
    typeName: _optionalText(json['typeName']),
    value: _optionalText(json['value']),
    ordering: _int(json['ordering']),
    isHighlighted: _bool(json['isHighlighted']),
  );

  final String id;
  final String name;
  final String? typeName;
  final String? value;
  final int ordering;
  final bool isHighlighted;
}

class PricingTier {
  const PricingTier({
    required this.id,
    required this.planId,
    required this.minQuantity,
    required this.maxQuantity,
    required this.unitPrice,
  });

  factory PricingTier.fromJson(JsonMap json) => PricingTier(
    id: _text(json['id']),
    planId: _text(json['planId']),
    minQuantity: _int(json['minQuantity']),
    maxQuantity: _optionalInt(json['maxQuantity']),
    unitPrice: _num(json['unitPrice']),
  );

  final String id;
  final String planId;
  final int minQuantity;

  /// Null means no upper bound.
  final int? maxQuantity;
  final num unitPrice;
}

/// GET /subscription/plan/{id}/balance?quantity=N.
class PlanBalance {
  const PlanBalance({
    required this.basePrice,
    required this.currency,
    required this.totalAmount,
  });

  factory PlanBalance.fromJson(JsonMap json) => PlanBalance(
    basePrice: _num(json['basePrice']),
    currency: _currencyCode(json['currency']),
    totalAmount: _num(json['totalAmount'] ?? json['total']),
  );

  final num basePrice;
  final String currency;
  final num totalAmount;
}

/// POST /administration/onboarding/process.
class InitiateResult {
  const InitiateResult({
    required this.invoiceNumber,
    required this.continueToPayment,
  });

  factory InitiateResult.fromJson(JsonMap json) => InitiateResult(
    invoiceNumber: _optionalText(json['invoiceNumber']),
    continueToPayment: _bool(json['continueToPayment']),
  );

  final String? invoiceNumber;
  final bool continueToPayment;
}
