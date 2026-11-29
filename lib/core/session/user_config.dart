// Ported from umo-pos-bars-app/lib/models/user_config.dart (String ids, as the API sends them).
class UserConfig {
  final bool canCreateConfigurations;
  final bool hasActiveBusiness;
  final Business? activeBusiness;
  final bool assignedToMultipleBusinesses;
  final bool assignedToBusiness;
  final bool superAdministrator;
  final bool supportStaff;
  final bool cashier;
  final bool businessOwner;

  UserConfig({
    required this.canCreateConfigurations,
    required this.hasActiveBusiness,
    this.activeBusiness,
    required this.assignedToMultipleBusinesses,
    required this.assignedToBusiness,
    required this.superAdministrator,
    required this.supportStaff,
    required this.cashier,
    required this.businessOwner,
  });

  UserConfig withActiveBusiness(Business business) {
    return UserConfig(
      canCreateConfigurations: canCreateConfigurations,
      hasActiveBusiness: true,
      activeBusiness: business,
      assignedToMultipleBusinesses: assignedToMultipleBusinesses,
      assignedToBusiness: assignedToBusiness,
      superAdministrator: superAdministrator,
      supportStaff: supportStaff,
      cashier: cashier,
      businessOwner: businessOwner,
    );
  }

  factory UserConfig.fromJson(Map<String, dynamic> json) {
    return UserConfig(
      canCreateConfigurations: json['canCreateConfigurations'] ?? false,
      hasActiveBusiness: json['hasActiveBusiness'] ?? false,
      activeBusiness: json['activeBusiness'] != null
          ? Business.fromJson(json['activeBusiness'])
          : null,
      assignedToMultipleBusinesses:
          json['assignedToMultipleBusinesses'] ?? false,
      assignedToBusiness: json['assignedToBusiness'] ?? false,
      superAdministrator: json['superAdministrator'] ?? false,
      supportStaff: json['supportStaff'] ?? false,
      cashier: json['cashier'] ?? false,
      businessOwner: json['businessOwner'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'canCreateConfigurations': canCreateConfigurations,
      'hasActiveBusiness': hasActiveBusiness,
      'activeBusiness': activeBusiness?.toJson(),
      'assignedToMultipleBusinesses': assignedToMultipleBusinesses,
      'assignedToBusiness': assignedToBusiness,
      'superAdministrator': superAdministrator,
      'supportStaff': supportStaff,
      'cashier': cashier,
      'businessOwner': businessOwner,
    };
  }
}

class Business {
  final String id;
  final String? createdBy;
  final String createdOn;
  final String name;
  final String businessType;
  final String registrationNumber;
  final String address;
  final String contactEmail;
  final String contactPhone;
  final String? logo;
  final String? momoCode;
  final String? momoName;
  final Currency currency;
  final bool deleted;
  final String? cutoffTime;
  final String? creditCategoryId;
  final String? creditCategoryName;

  Business({
    required this.id,
    required this.createdBy,
    required this.createdOn,
    required this.name,
    required this.businessType,
    required this.registrationNumber,
    required this.address,
    required this.contactEmail,
    required this.contactPhone,
    this.logo,
    this.momoCode,
    this.momoName,
    required this.currency,
    required this.deleted,
    this.cutoffTime,
    this.creditCategoryId,
    this.creditCategoryName,
  });

  factory Business.fromJson(Map<String, dynamic> json) {
    return Business(
      id: json['id']?.toString() ?? '',
      createdBy: json['createdBy']?.toString(),
      createdOn: json['createdOn'] ?? '',
      name: json['name'] ?? '',
      businessType: json['businessType'] ?? '',
      registrationNumber: json['registrationNumber'] ?? '',
      address: json['address'] ?? '',
      contactEmail: json['contactEmail'] ?? '',
      contactPhone: json['contactPhone'] ?? '',
      logo: json['logo'],
      momoCode: json['momoCode'] ?? '',
      momoName: json['momoName'] ?? '',
      currency: Currency.fromJson(json['currency'] ?? {}),
      deleted: json['deleted'] ?? false,
      cutoffTime: json['cutoffTime'] as String?,
      creditCategoryId: json['creditCategoryId']?.toString(),
      creditCategoryName: json['creditCategoryName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdBy': createdBy,
      'createdOn': createdOn,
      'name': name,
      'businessType': businessType,
      'registrationNumber': registrationNumber,
      'address': address,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'logo': logo,
      'momoCode': momoCode,
      'momoName': momoName,
      'currency': currency.toJson(),
      'deleted': deleted,
      'cutoffTime': cutoffTime,
      'creditCategoryId': creditCategoryId,
      'creditCategoryName': creditCategoryName,
    };
  }
}

class Currency {
  final String id;
  final String code;
  final String name;
  final bool isDefault;

  Currency({
    required this.id,
    required this.code,
    required this.name,
    required this.isDefault,
  });

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      id: json['id']?.toString() ?? '',
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      isDefault: json['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'code': code, 'name': name, 'isDefault': isDefault};
  }
}
