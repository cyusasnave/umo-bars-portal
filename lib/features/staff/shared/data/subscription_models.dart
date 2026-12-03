import 'package:flutter/foundation.dart';
import 'package:umo_bars_portal/core/api/envelope.dart';
import 'package:umo_bars_portal/features/staff/shared/data/staff_json.dart';

/// One row of any staff lookup: subscription and access lookups send
/// `{id, name}` (currencies add `code` and `symbol`), device lookups send
/// `{value, label}`. Render [name]; send [id] (or [code] where a filter
/// takes the code). Values on the canvas are samples: never hard-code them.
@immutable
class StaffLookup {
  const StaffLookup({
    required this.id,
    required this.name,
    this.code,
    this.symbol,
  });

  factory StaffLookup.fromJson(JsonMap json) => StaffLookup(
    id: StaffJson.id(json['id'] ?? json['value']),
    name:
        StaffJson.text(json['name']) ??
        StaffJson.text(json['label']) ??
        StaffJson.text(json['code']) ??
        StaffJson.id(json['value']),
    code: StaffJson.text(json['code']),
    symbol: StaffJson.text(json['symbol']),
  );

  final String id;
  final String name;
  final String? code;
  final String? symbol;

  @override
  bool operator ==(Object other) =>
      other is StaffLookup &&
      other.id == id &&
      other.name == name &&
      other.code == code;

  @override
  int get hashCode => Object.hash(id, name, code);
}

/// A contact on a customer record (only in GET /subscription/customer/{id}).
@immutable
class CustomerContact {
  const CustomerContact({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.position,
    this.isPrimary = false,
  });

  factory CustomerContact.fromJson(JsonMap json) => CustomerContact(
    id: StaffJson.id(json['id']),
    name: StaffJson.text(json['name']) ?? '',
    email: StaffJson.text(json['email']),
    phone: StaffJson.text(json['phone']),
    position: StaffJson.text(json['position']),
    isPrimary: StaffJson.flag(json['isPrimary']),
  );

  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? position;
  final bool isPrimary;
}

enum PaymentMethodKind { mobileMoney, card, bankTransfer, other }

/// A saved payment method (only in GET /subscription/customer/{id}). The API
/// sends numbers unmasked: show only [maskedNumber], never the raw numbers,
/// and the gateway token is never read.
@immutable
class CustomerPaymentMethod {
  const CustomerPaymentMethod({
    required this.id,
    required this.typeName,
    this.nickname,
    this.isDefault = false,
    this.isActive = true,
    this.isVerified = false,
    this.cardBrand,
    this.cardLastFour,
    this.cardExpiryMonth,
    this.cardExpiryYear,
    this.bankName,
    this.bankAccountNumber,
    this.mobileMoneyProvider,
    this.mobileMoneyNumber,
  });

  factory CustomerPaymentMethod.fromJson(JsonMap json) => CustomerPaymentMethod(
    id: StaffJson.id(json['id']),
    typeName: StaffJson.nameOf(json['paymentMethodType']) ?? '',
    nickname: StaffJson.text(json['nickname']),
    isDefault: StaffJson.flag(json['isDefault']),
    isActive: StaffJson.flag(json['isActive'], fallback: true),
    isVerified: StaffJson.flag(json['isVerified']),
    cardBrand: StaffJson.text(json['cardBrand']),
    cardLastFour: StaffJson.text(json['cardLastFour']),
    cardExpiryMonth: StaffJson.integerOrNull(json['cardExpiryMonth']),
    cardExpiryYear: StaffJson.integerOrNull(json['cardExpiryYear']),
    bankName: StaffJson.text(json['bankName']),
    bankAccountNumber: StaffJson.text(json['bankAccountNumber']),
    mobileMoneyProvider: StaffJson.text(json['mobileMoneyProvider']),
    mobileMoneyNumber: StaffJson.text(json['mobileMoneyNumber']),
  );

  /// 'Mobile Money', 'Debit / Credit Card' or 'Bank Transfer'.
  final String typeName;
  final String id;
  final String? nickname;
  final bool isDefault;
  final bool isActive;
  final bool isVerified;
  final String? cardBrand;
  final String? cardLastFour;
  final int? cardExpiryMonth;
  final int? cardExpiryYear;
  final String? bankName;
  final String? bankAccountNumber;
  final String? mobileMoneyProvider;
  final String? mobileMoneyNumber;

  PaymentMethodKind get kind {
    final type = typeName.toLowerCase();
    if (type.contains('mobile')) return PaymentMethodKind.mobileMoney;
    if (type.contains('card')) return PaymentMethodKind.card;
    if (type.contains('bank')) return PaymentMethodKind.bankTransfer;
    return PaymentMethodKind.other;
  }

  /// The provider part of the title: 'MTN', 'Visa', the bank's name.
  String? get provider => switch (kind) {
    PaymentMethodKind.mobileMoney => mobileMoneyProvider,
    PaymentMethodKind.card => cardBrand,
    PaymentMethodKind.bankTransfer => bankName,
    PaymentMethodKind.other => nickname,
  };

  /// '078•••0120', '•••• 4242' or '•••• 4421'; null when there is no number.
  String? get maskedNumber {
    String? digits(String? raw) {
      final d = raw?.replaceAll(RegExp(r'\s'), '') ?? '';
      return d.isEmpty ? null : d;
    }

    switch (kind) {
      case PaymentMethodKind.mobileMoney:
        final n = digits(mobileMoneyNumber);
        if (n == null) return null;
        if (n.length <= 7) return '•••${_tail(n, 4)}';
        return '${n.substring(0, 3)}•••${_tail(n, 4)}';
      case PaymentMethodKind.card:
        final last = digits(cardLastFour);
        return last == null ? null : '•••• ${_tail(last, 4)}';
      case PaymentMethodKind.bankTransfer:
        final n = digits(bankAccountNumber);
        return n == null ? null : '•••• ${_tail(n, 4)}';
      case PaymentMethodKind.other:
        return null;
    }
  }

  /// '08/2028' for cards with an expiry.
  String? get expiry {
    final m = cardExpiryMonth;
    final y = cardExpiryYear;
    if (kind != PaymentMethodKind.card || m == null || y == null) return null;
    return '${m.toString().padLeft(2, '0')}/$y';
  }

  static String _tail(String s, int n) =>
      s.length <= n ? s : s.substring(s.length - n);
}

/// A customer record (GET /subscription/customer). Several records can
/// share one [accountId] (the owner's user id): see `groupCustomers`. The
/// list has no contacts or payment methods; GET /customer/{id} has them.
@immutable
class CustomerRecord {
  const CustomerRecord({
    required this.id,
    required this.customerCode,
    required this.accountId,
    required this.currency,
    required this.accountBalance,
    required this.accountStatus,
    this.creditLimit,
    this.notes,
    this.billingAddress,
    this.shippingAddress,
    this.createdOn,
    this.contacts = const [],
    this.paymentMethods = const [],
  });

  factory CustomerRecord.fromJson(JsonMap json) => CustomerRecord(
    id: StaffJson.id(json['id']),
    customerCode: StaffJson.text(json['customerCode']) ?? '',
    accountId: StaffJson.id(json['accountId']),
    currency: StaffJson.nameOf(json['currency']) ?? '',
    accountBalance: StaffJson.number(json['accountBalance']),
    accountStatus: StaffJson.nameOf(json['accountStatus']) ?? '',
    creditLimit: StaffJson.numberOrNull(json['creditLimit']),
    notes: StaffJson.text(json['notes']),
    billingAddress: StaffJson.text(json['billingAddress']),
    shippingAddress: StaffJson.text(json['shippingAddress']),
    createdOn: StaffJson.instant(json['createdOn']),
    contacts: StaffJson.list(json['contacts'], CustomerContact.fromJson),
    paymentMethods: StaffJson.list(
      json['paymentMethods'],
      CustomerPaymentMethod.fromJson,
    ),
  );

  final String id;
  final String customerCode;
  final String accountId;

  /// The currency code ('RWF').
  final String currency;
  final num accountBalance;

  /// The account status name ('ACTIVE', 'SUSPENDED'…).
  final String accountStatus;
  final num? creditLimit;
  final String? notes;
  final String? billingAddress;
  final String? shippingAddress;
  final DateTime? createdOn;
  final List<CustomerContact> contacts;
  final List<CustomerPaymentMethod> paymentMethods;

  bool get isActive => accountStatus.toUpperCase() == 'ACTIVE';
}

/// GET /subscription/subscription. No plan or cycle names: map [planId] and
/// [billingCycleId] through the staff maps.
@immutable
class StaffSubscription {
  const StaffSubscription({
    required this.id,
    required this.subscriptionNumber,
    required this.customerId,
    required this.planId,
    required this.statusName,
    required this.billingCycleId,
    required this.totalAmount,
    required this.currencyCode,
    required this.autoRenew,
    required this.quantity,
    this.startDate,
    this.endDate,
    this.nextBillingDate,
  });

  factory StaffSubscription.fromJson(JsonMap json) => StaffSubscription(
    id: StaffJson.id(json['id']),
    subscriptionNumber: StaffJson.text(json['subscriptionNumber']) ?? '',
    customerId: StaffJson.id(json['customerId']),
    planId: StaffJson.id(json['planId']),
    statusName:
        StaffJson.text(json['statusName']) ??
        StaffJson.nameOf(json['status']) ??
        '',
    billingCycleId: StaffJson.id(json['billingCycleId']),
    totalAmount: StaffJson.number(json['totalAmount']),
    currencyCode: StaffJson.text(json['currencyCode']) ?? '',
    autoRenew: StaffJson.flag(json['autoRenew']),
    quantity: StaffJson.integer(json['quantity']),
    startDate: StaffJson.localDate(json['startDate']),
    endDate: StaffJson.localDate(json['endDate']),
    nextBillingDate: StaffJson.localDate(json['nextBillingDate']),
  );

  final String id;
  final String subscriptionNumber;
  final String customerId;
  final String planId;
  final String statusName;
  final String billingCycleId;
  final num totalAmount;
  final String currencyCode;
  final bool autoRenew;

  /// Businesses covered.
  final int quantity;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? nextBillingDate;
}

/// GET /subscription/invoice.
@immutable
class StaffInvoice {
  const StaffInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.customerId,
    required this.statusName,
    required this.totalAmount,
    required this.amountDue,
    required this.currencyCode,
    this.subscriptionId,
    this.invoiceDate,
    this.dueDate,
    this.amountPaid = 0,
  });

  factory StaffInvoice.fromJson(JsonMap json) => StaffInvoice(
    id: StaffJson.id(json['id']),
    invoiceNumber: StaffJson.text(json['invoiceNumber']) ?? '',
    customerId: StaffJson.id(json['customerId']),
    statusName:
        StaffJson.text(json['statusName']) ??
        StaffJson.nameOf(json['status']) ??
        '',
    totalAmount: StaffJson.number(json['totalAmount']),
    amountDue: StaffJson.number(json['amountDue']),
    amountPaid: StaffJson.number(json['amountPaid']),
    currencyCode: StaffJson.text(json['currencyCode']) ?? '',
    subscriptionId: StaffJson.text(json['subscriptionId']),
    invoiceDate: StaffJson.localDate(json['invoiceDate']),
    dueDate: StaffJson.localDate(json['dueDate']),
  );

  final String id;
  final String invoiceNumber;
  final String customerId;
  final String statusName;
  final num totalAmount;
  final num amountDue;
  final num amountPaid;
  final String currencyCode;
  final String? subscriptionId;
  final DateTime? invoiceDate;
  final DateTime? dueDate;
}

/// GET /subscription/payment. The currency comes as an id: map it to a code
/// with the currency lookup, fall back to [currencyName], never guess.
@immutable
class StaffPayment {
  const StaffPayment({
    required this.id,
    required this.paymentNumber,
    required this.customerId,
    required this.amount,
    required this.statusName,
    this.paymentDate,
    this.currencyId,
    this.currencyName,
    this.paymentMethodId,
    this.invoiceId,
    this.failedReason,
    this.notes,
  });

  factory StaffPayment.fromJson(JsonMap json) => StaffPayment(
    id: StaffJson.id(json['id']),
    paymentNumber: StaffJson.text(json['paymentNumber']) ?? '',
    customerId: StaffJson.id(json['customerId']),
    amount: StaffJson.number(json['amount']),
    statusName:
        StaffJson.text(json['paymentStatusName']) ??
        StaffJson.nameOf(json['paymentStatus']) ??
        '',
    paymentDate: StaffJson.instant(json['paymentDate']),
    currencyId: StaffJson.text(json['currencyId']),
    currencyName: StaffJson.text(json['currencyName']),
    paymentMethodId: StaffJson.text(json['paymentMethodId']),
    invoiceId: StaffJson.text(json['invoiceId']),
    failedReason: StaffJson.text(json['failedReason']),
    notes: StaffJson.text(json['notes']),
  );

  final String id;
  final String paymentNumber;
  final String customerId;
  final num amount;
  final String statusName;
  final DateTime? paymentDate;
  final String? currencyId;
  final String? currencyName;
  final String? paymentMethodId;
  final String? invoiceId;
  final String? failedReason;
  final String? notes;

  /// The code from [codes] (the currency lookup by id), else the name the
  /// payment carries; null when neither is known (show the amount alone).
  String? currencyIn(Map<String, String> codes) =>
      codes[currencyId] ?? currencyName;
}

/// A plan feature as GET /subscription/plan returns it.
@immutable
class StaffPlanFeature {
  const StaffPlanFeature({
    required this.id,
    required this.name,
    required this.value,
    required this.ordering,
    this.typeId,
    this.typeName,
    this.isHighlighted = false,
  });

  factory StaffPlanFeature.fromJson(JsonMap json) => StaffPlanFeature(
    id: StaffJson.id(json['id']),
    name: StaffJson.text(json['name']) ?? '',
    value: StaffJson.text(json['value']) ?? '',
    ordering: StaffJson.integer(json['ordering']),
    typeId: StaffJson.text(json['typeId']),
    typeName: StaffJson.text(json['typeName']),
    isHighlighted: StaffJson.flag(json['isHighlighted']),
  );

  final String id;
  final String name;
  final String value;
  final int ordering;
  final String? typeId;
  final String? typeName;
  final bool isHighlighted;
}

@immutable
class StaffPlanTier {
  const StaffPlanTier({
    required this.id,
    required this.minQuantity,
    required this.unitPrice,
    this.maxQuantity,
    this.description,
  });

  factory StaffPlanTier.fromJson(JsonMap json) => StaffPlanTier(
    id: StaffJson.id(json['id']),
    minQuantity: StaffJson.integer(json['minQuantity']),
    maxQuantity: StaffJson.integerOrNull(json['maxQuantity']),
    unitPrice: StaffJson.number(json['unitPrice']),
    description: StaffJson.text(json['description']),
  );

  final String id;
  final int minQuantity;

  /// Null: no limit.
  final int? maxQuantity;
  final num unitPrice;
  final String? description;
}

@immutable
class StaffPlanAddOn {
  const StaffPlanAddOn({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.isRecurring = true,
    this.isActive = true,
  });

  factory StaffPlanAddOn.fromJson(JsonMap json) => StaffPlanAddOn(
    id: StaffJson.id(json['id']),
    name: StaffJson.text(json['name']) ?? '',
    price: StaffJson.number(json['price']),
    description: StaffJson.text(json['description']),
    isRecurring: StaffJson.flag(json['isRecurring'], fallback: true),
    isActive: StaffJson.flag(json['isActive'], fallback: true),
  );

  final String id;
  final String name;
  final num price;
  final String? description;
  final bool isRecurring;
  final bool isActive;
}

/// A plan from GET /subscription/plan (list rows) or /plan/{id} (details).
/// Lookup fields are NAMES (and the currency a code): the edit form matches
/// them to lookup ids. Separate from onboarding's `Plan`.
@immutable
class StaffPlan {
  const StaffPlan({
    required this.id,
    required this.name,
    required this.basePrice,
    required this.currency,
    this.planCode,
    this.description,
    this.planType,
    this.billingCycle,
    this.setupFee = 0,
    this.trialPeriodDays = 0,
    this.maxUsers,
    this.maxStorageGb,
    this.status,
    this.isPublic = true,
    this.ordering = 0,
    this.isHighlighted = false,
    this.termsAndConditions,
    this.features = const [],
    this.pricingTiers = const [],
    this.addOns = const [],
  });

  factory StaffPlan.fromJson(JsonMap json) => StaffPlan(
    id: StaffJson.id(json['id']),
    name: StaffJson.text(json['name']) ?? '',
    planCode: StaffJson.text(json['planCode']),
    description: StaffJson.text(json['description']),
    planType: StaffJson.nameOf(json['planType']),
    billingCycle: StaffJson.nameOf(json['billingCycle']),
    basePrice: StaffJson.number(json['basePrice']),
    setupFee: StaffJson.number(json['setupFee']),
    currency: StaffJson.nameOf(json['currency']) ?? 'RWF',
    trialPeriodDays: StaffJson.integer(json['trialPeriodDays']),
    maxUsers: StaffJson.integerOrNull(json['maxUsers']),
    maxStorageGb: StaffJson.numberOrNull(json['maxStorageGb']),
    status: StaffJson.nameOf(json['status']),
    isPublic: StaffJson.flag(json['isPublic'], fallback: true),
    ordering: StaffJson.integer(json['ordering']),
    isHighlighted: StaffJson.flag(json['isHighlighted']),
    termsAndConditions: StaffJson.text(json['termsAndConditions']),
    features: StaffJson.list(json['features'], StaffPlanFeature.fromJson),
    pricingTiers: StaffJson.list(json['pricingTiers'], StaffPlanTier.fromJson),
    addOns: StaffJson.list(json['addOns'], StaffPlanAddOn.fromJson),
  );

  final String id;
  final String name;
  final String? planCode;
  final String? description;
  final String? planType;
  final String? billingCycle;
  final num basePrice;
  final num setupFee;

  /// The currency code.
  final String currency;
  final int trialPeriodDays;
  final int? maxUsers;
  final num? maxStorageGb;
  final String? status;
  final bool isPublic;
  final int ordering;
  final bool isHighlighted;
  final String? termsAndConditions;
  final List<StaffPlanFeature> features;
  final List<StaffPlanTier> pricingTiers;
  final List<StaffPlanAddOn> addOns;
}

/// A feature row of [PlanInput]: [id] for an existing row (critic 9), null
/// for a new one.
@immutable
class PlanFeatureInput {
  const PlanFeatureInput({
    this.id,
    required this.name,
    required this.typeId,
    required this.value,
    required this.ordering,
    this.isHighlighted = false,
  });

  final String? id;
  final String name;
  final String typeId;
  final String value;
  final int ordering;
  final bool isHighlighted;

  JsonMap toJson() => {
    if (id != null && id!.isNotEmpty) 'id': id,
    'name': name,
    'typeId': typeId,
    'value': value,
    'ordering': ordering,
    'isHighlighted': isHighlighted,
  };
}

@immutable
class PlanTierInput {
  const PlanTierInput({
    this.id,
    required this.minQuantity,
    this.maxQuantity,
    required this.unitPrice,
    this.description = '',
  });

  final String? id;
  final int minQuantity;

  /// Null: no limit (sent as null).
  final int? maxQuantity;
  final num unitPrice;
  final String description;

  JsonMap toJson() => {
    if (id != null && id!.isNotEmpty) 'id': id,
    'minQuantity': minQuantity,
    'maxQuantity': maxQuantity,
    'unitPrice': unitPrice,
    'description': description,
  };
}

@immutable
class PlanAddOnInput {
  const PlanAddOnInput({
    this.id,
    required this.name,
    required this.price,
    this.description = '',
    this.isRecurring = true,
    this.isActive = true,
  });

  final String? id;
  final String name;
  final num price;
  final String description;
  final bool isRecurring;
  final bool isActive;

  JsonMap toJson() => {
    if (id != null && id!.isNotEmpty) 'id': id,
    'name': name,
    'description': description,
    'price': price,
    'isRecurring': isRecurring,
    'isActive': isActive,
  };
}

/// The body of POST /subscription/plan/with-details and PUT
/// /subscription/plan/{id}/with-details (portal AddOrUpdatePlanForm, with
/// child ids kept on update). Empty setup fee, trial and ordering are sent
/// as 0; empty max users / storage and status are left out.
@immutable
class PlanInput {
  const PlanInput({
    required this.name,
    required this.description,
    required this.planTypeId,
    required this.billingCycleId,
    required this.currencyId,
    required this.basePrice,
    this.setupFee = 0,
    this.trialPeriodDays = 0,
    this.maxUsers,
    this.maxStorageGb,
    this.statusId,
    this.isPublic = true,
    this.ordering = 0,
    this.termsAndConditions = '',
    this.features = const [],
    this.pricingTiers = const [],
    this.addOns = const [],
  });

  final String name;
  final String description;
  final String planTypeId;
  final String billingCycleId;
  final String currencyId;
  final num basePrice;
  final num setupFee;
  final int trialPeriodDays;
  final int? maxUsers;
  final num? maxStorageGb;
  final String? statusId;
  final bool isPublic;
  final int ordering;
  final String termsAndConditions;
  final List<PlanFeatureInput> features;
  final List<PlanTierInput> pricingTiers;
  final List<PlanAddOnInput> addOns;

  JsonMap toJson() => {
    'name': name,
    'description': description,
    'planTypeId': planTypeId,
    'billingCycleId': billingCycleId,
    'basePrice': basePrice,
    'setupFee': setupFee,
    'currencyId': currencyId,
    'trialPeriodDays': trialPeriodDays,
    if (maxUsers != null) 'maxUsers': maxUsers,
    if (maxStorageGb != null) 'maxStorageGb': maxStorageGb,
    if (statusId != null && statusId!.isNotEmpty) 'statusId': statusId,
    'isPublic': isPublic,
    'ordering': ordering,
    'termsAndConditions': termsAndConditions,
    'features': [for (final f in features) f.toJson()],
    'pricingTiers': [for (final t in pricingTiers) t.toJson()],
    'addOns': [for (final a in addOns) a.toJson()],
  };
}
