import '../../domain/entities/partner.dart';

class PartnerModel extends Partner {
  const PartnerModel({
    required super.id,
    required super.name,
    super.email,
    super.phone,
    super.mobile,
    super.website,
    super.street,
    super.street2,
    super.city,
    super.zip,
    super.stateId,
    super.stateName,
    super.countryId,
    super.countryName,
    super.companyName,
    super.function,
    super.isCompany,
    super.isCustomer,
    super.isSupplier,
    super.active,
    super.createDate,
    super.writeDate,
  });

  factory PartnerModel.fromJson(Map<String, dynamic> json) {
    // Handle state_id which can be [id, name] or false
    int? stateId;
    String? stateName;
    if (json['state_id'] != null && json['state_id'] is List && json['state_id'].isNotEmpty) {
      stateId = json['state_id'][0] as int?;
      stateName = json['state_id'].length > 1 ? json['state_id'][1]?.toString() : null;
    }

    // Handle country_id which can be [id, name] or false
    int? countryId;
    String? countryName;
    if (json['country_id'] != null && json['country_id'] is List && json['country_id'].isNotEmpty) {
      countryId = json['country_id'][0] as int?;
      countryName = json['country_id'].length > 1 ? json['country_id'][1]?.toString() : null;
    }

    return PartnerModel(
      id: json['id'] as int? ?? 0,
      name: json['name']?.toString() ?? 'Unknown',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      mobile: json['mobile']?.toString(),
      website: json['website']?.toString(),
      street: json['street']?.toString(),
      street2: json['street2']?.toString(),
      city: json['city']?.toString(),
      zip: json['zip']?.toString(),
      stateId: stateId,
      stateName: stateName,
      countryId: countryId,
      countryName: countryName,
      companyName: json['company_name']?.toString() ?? 
                   (json['parent_id'] is List && json['parent_id'].length > 1 
                       ? json['parent_id'][1]?.toString() 
                       : null),
      function: json['function']?.toString(),
      isCompany: json['is_company'] == true,
      isCustomer: json['customer_rank'] != null && (json['customer_rank'] as int) > 0,
      isSupplier: json['supplier_rank'] != null && (json['supplier_rank'] as int) > 0,
      active: json['active'] != false,
      createDate: json['create_date']?.toString(),
      writeDate: json['write_date']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'mobile': mobile,
      'website': website,
      'street': street,
      'street2': street2,
      'city': city,
      'zip': zip,
      'state_id': stateId,
      'state_name': stateName,
      'country_id': countryId,
      'country_name': countryName,
      'company_name': companyName,
      'function': function,
      'is_company': isCompany,
      'customer_rank': isCustomer ? 1 : 0,
      'supplier_rank': isSupplier ? 1 : 0,
      'active': active,
      'create_date': createDate,
      'write_date': writeDate,
    };
  }

  factory PartnerModel.fromEntity(Partner partner) {
    return PartnerModel(
      id: partner.id,
      name: partner.name,
      email: partner.email,
      phone: partner.phone,
      mobile: partner.mobile,
      website: partner.website,
      street: partner.street,
      street2: partner.street2,
      city: partner.city,
      zip: partner.zip,
      stateId: partner.stateId,
      stateName: partner.stateName,
      countryId: partner.countryId,
      countryName: partner.countryName,
      companyName: partner.companyName,
      function: partner.function,
      isCompany: partner.isCompany,
      isCustomer: partner.isCustomer,
      isSupplier: partner.isSupplier,
      active: partner.active,
      createDate: partner.createDate,
      writeDate: partner.writeDate,
    );
  }

  PartnerModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? mobile,
    String? website,
    String? street,
    String? street2,
    String? city,
    String? zip,
    int? stateId,
    String? stateName,
    int? countryId,
    String? countryName,
    String? companyName,
    String? function,
    bool? isCompany,
    bool? isCustomer,
    bool? isSupplier,
    bool? active,
    String? createDate,
    String? writeDate,
  }) {
    return PartnerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      mobile: mobile ?? this.mobile,
      website: website ?? this.website,
      street: street ?? this.street,
      street2: street2 ?? this.street2,
      city: city ?? this.city,
      zip: zip ?? this.zip,
      stateId: stateId ?? this.stateId,
      stateName: stateName ?? this.stateName,
      countryId: countryId ?? this.countryId,
      countryName: countryName ?? this.countryName,
      companyName: companyName ?? this.companyName,
      function: function ?? this.function,
      isCompany: isCompany ?? this.isCompany,
      isCustomer: isCustomer ?? this.isCustomer,
      isSupplier: isSupplier ?? this.isSupplier,
      active: active ?? this.active,
      createDate: createDate ?? this.createDate,
      writeDate: writeDate ?? this.writeDate,
    );
  }

  @override
  String toString() {
    return 'PartnerModel(id: $id, name: $name, email: $email)';
  }

  /// Get formatted address
  String? get formattedAddress {
    final parts = <String>[];
    if (street != null && street!.isNotEmpty) parts.add(street!);
    if (street2 != null && street2!.isNotEmpty) parts.add(street2!);
    if (city != null && city!.isNotEmpty) {
      final cityPart = zip != null && zip!.isNotEmpty ? '$zip $city' : city;
      parts.add(cityPart!);
    }
    if (stateName != null && stateName!.isNotEmpty) parts.add(stateName!);
    if (countryName != null && countryName!.isNotEmpty) parts.add(countryName!);
    
    return parts.isNotEmpty ? parts.join(', ') : null;
  }

  /// Get primary phone number (mobile preferred)
  String? get primaryPhone {
    if (mobile != null && mobile!.isNotEmpty) return mobile;
    if (phone != null && phone!.isNotEmpty) return phone;
    return null;
  }

  /// Get display name with company
  String get displayName {
    if (companyName != null && companyName!.isNotEmpty) {
      return '$name ($companyName)';
    }
    return name;
  }
}
